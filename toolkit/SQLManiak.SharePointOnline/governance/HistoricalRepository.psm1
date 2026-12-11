#Requires -Version 7.4
Set-StrictMode -Version Latest
Import-Module (Join-Path $PSScriptRoot 'OperationalAudit.psm1')
# Dedicated local synthetic lab only. No driver installation, secret storage or automatic retries.
function Assert-SMGRConnection($Connection){
 if($null -eq $Connection -or $Connection.GetType().FullName -cne 'Microsoft.Data.SqlClient.SqlConnection' -or $Connection.State -ne [System.Data.ConnectionState]::Open -or $Connection.Database -cne 'SQLManiakSPOHistoryLab' -or $Connection.DataSource -cne 'tcp:127.0.0.1,15439'){throw 'LAB_CONNECTION_REQUIRED'}
}
function New-SMGRepositoryConnection {
 [CmdletBinding()]
 param([Parameter(Mandatory)][pscredential]$Credential)
 if(-not ('Microsoft.Data.SqlClient.SqlConnection' -as [type])){throw 'SQLCLIENT_NOT_LOADED'}
 $builder=[Microsoft.Data.SqlClient.SqlConnectionStringBuilder]::new()
 $builder.DataSource='tcp:127.0.0.1,15439'
 $builder.InitialCatalog='SQLManiakSPOHistoryLab'
 $builder.Encrypt=$true
 $builder.TrustServerCertificate=$true
 $builder.ConnectTimeout=10
 $builder.Pooling=$false
 $builder.ApplicationName='SQLManiak.SPO.History.Lab'
 $builder.PersistSecurityInfo=$false
 $builder.ConnectRetryCount=0
 $password=$Credential.Password.Copy()
 $password.MakeReadOnly()
 $connection=[Microsoft.Data.SqlClient.SqlConnection]::new($builder.ConnectionString,[Microsoft.Data.SqlClient.SqlCredential]::new($Credential.UserName,$password))
 try{
  $connection.Open()
  $result=Test-SMGRepositoryConnection -Connection $connection
  if(-not $result.Valid){throw 'LAB_CONTRACT_MISMATCH'}
  return ,$connection
 }catch{$connection.Dispose();throw}
}
function Invoke-SMGRCommand($Connection,[string]$Text,[System.Data.CommandType]$Kind,[object[]]$Parameters){
 Assert-SMGRConnection $Connection
 $cmd=$Connection.CreateCommand()
 $cmd.CommandText=$Text
 $cmd.CommandType=$Kind
 $cmd.CommandTimeout=30
 $reader=$null
 try{
  foreach($spec in $Parameters){
   $parameter=$cmd.Parameters.Add($spec.Name,[System.Data.SqlDbType]$spec.Type)
   if($spec.ContainsKey('Size')){$parameter.Size=$spec.Size}
   if($spec.ContainsKey('Scale')){$parameter.Scale=$spec.Scale}
   $parameter.Value=if($null -eq $spec.Value){[DBNull]::Value}else{$spec.Value}
  }
  $reader=$cmd.ExecuteReader()
  do{
   while($reader.Read()){
    $row=[ordered]@{}
    for($i=0;$i -lt $reader.FieldCount;$i++){$row[$reader.GetName($i)]=if($reader.IsDBNull($i)){$null}else{$reader.GetValue($i)}}
    [pscustomobject]$row
   }
  }while($reader.NextResult())
 }finally{
  if($null -ne $reader){$reader.Dispose()}
  $cmd.Dispose()
 }
}
function New-SMGRParameter([string]$Name,[string]$Type,$Value,[int]$Size=0){
 $p=@{Name=$Name;Type=$Type;Value=$Value}
 if($Size -ne 0){$p.Size=$Size}
 if($Type -eq 'DateTime2'){$p.Scale=0}
 $p
}
function Invoke-SMGRProcedure($Connection,[string]$Name,[object[]]$Parameters){
 Invoke-SMGRCommand $Connection $Name ([System.Data.CommandType]::StoredProcedure) $Parameters
}
function Get-SMGRIdParameters([guid]$TenantId,[guid]$RunId){
 if($TenantId -eq [guid]::Empty -or $RunId -eq [guid]::Empty){throw 'INVALID_ID'}
 New-SMGRParameter '@TenantId' UniqueIdentifier $TenantId
 New-SMGRParameter '@RunId' UniqueIdentifier $RunId
}
function Convert-SMGRUtc([string]$Value){
 $date=[datetimeoffset]::MinValue
 if(-not [datetimeoffset]::TryParseExact($Value,"yyyy-MM-dd'T'HH:mm:ss'Z'",[cultureinfo]::InvariantCulture,([Globalization.DateTimeStyles]::AssumeUniversal -bor [Globalization.DateTimeStyles]::AdjustToUniversal),[ref]$date)){throw 'INVALID_UTC'}
 $date.UtcDateTime
}
function Convert-SMGRHash([string]$Hash){
 if($Hash -cnotmatch '\A[0-9A-F]{64}\z'){throw 'INVALID_HASH'}
 return ,([Convert]::FromHexString($Hash))
}
function Test-SMGRepositoryConnection {
 [CmdletBinding()]
 param([Parameter(Mandatory)]$Connection)
 $query=@'
SELECT DB_NAME() DatabaseName,TRY_CONVERT(int,SERVERPROPERTY('ProductMajorVersion')) MajorVersion,
 (SELECT compatibility_level FROM sys.databases WHERE database_id=DB_ID()) CompatibilityLevel,
 CASE WHEN OBJECT_ID('ops.TransitionLease','P') IS NOT NULL AND OBJECT_ID('dhc.StoreReport','P') IS NOT NULL
 AND OBJECT_ID('ops.AppendAuditEvent','P') IS NOT NULL AND OBJECT_ID('ops.GetAuditChain','P') IS NOT NULL
 AND OBJECT_ID('ops.VerifyAuditChain','P') IS NOT NULL AND OBJECT_ID('dhc.StatusHistory','V') IS NOT NULL THEN 1 ELSE 0 END ContractPresent;
'@
 $row=Invoke-SMGRCommand $Connection $query ([System.Data.CommandType]::Text) @()
 [pscustomobject]@{Valid=($row.DatabaseName -ceq 'SQLManiakSPOHistoryLab' -and $row.MajorVersion -eq 16 -and $row.CompatibilityLevel -eq 160 -and $row.ContractPresent -eq 1);DatabaseName=$row.DatabaseName;MajorVersion=$row.MajorVersion;CompatibilityLevel=$row.CompatibilityLevel;ContractPresent=[bool]$row.ContractPresent;RuntimeEnabled=$false;ExecutionAuthorized=$false}
}
function Invoke-SMGRepositoryLeaseTransition {
 [CmdletBinding()]
 param([Parameter(Mandatory)]$Connection,[Parameter(Mandatory)][guid]$TenantId,[Parameter(Mandatory)][ValidateRange(0,[long]::MaxValue)][long]$ExpectedRevision,[Parameter(Mandatory)][ValidateSet('Acquire','Renew','Release','Reconcile',IgnoreCase=$false)][string]$Action,[guid]$RunId,[Nullable[long]]$Fence,[string]$ScheduledUtc)
 if($TenantId -eq [guid]::Empty){throw 'INVALID_ID'}
 $p=@(New-SMGRParameter '@TenantId' UniqueIdentifier $TenantId;New-SMGRParameter '@ExpectedRevision' BigInt $ExpectedRevision;New-SMGRParameter '@Action' VarChar $Action 12)
 if($PSBoundParameters.ContainsKey('RunId')){$p+=New-SMGRParameter '@RunId' UniqueIdentifier $RunId}
 if($PSBoundParameters.ContainsKey('Fence')){$p+=New-SMGRParameter '@Fence' BigInt $Fence}
 if($PSBoundParameters.ContainsKey('ScheduledUtc')){$p+=New-SMGRParameter '@ScheduledUtc' DateTime2 (Convert-SMGRUtc $ScheduledUtc)}
 Invoke-SMGRProcedure $Connection 'ops.TransitionLease' $p
}
function Write-SMGRepositoryReport {
 [CmdletBinding()]
 param([Parameter(Mandatory)]$Connection,[Parameter(Mandatory)][guid]$TenantId,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][ValidateRange(1,[long]::MaxValue)][long]$Fence,[Parameter(Mandatory)][string]$ReportJson)
 if([Text.Encoding]::Unicode.GetByteCount($ReportJson) -gt 2097152){throw 'REPORT_TOO_LARGE'}
 $p=@(Get-SMGRIdParameters $TenantId $RunId)
 $p+=New-SMGRParameter '@Fence' BigInt $Fence
 $p+=New-SMGRParameter '@Report' NVarChar $ReportJson -1
 Invoke-SMGRProcedure $Connection 'dhc.StoreReport' $p
}
function Write-SMGRepositoryAuditEvent {
 [CmdletBinding()]
 param([Parameter(Mandatory)]$Connection,[Parameter(Mandatory)][guid]$TenantId,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][ValidateRange(1,[long]::MaxValue)][long]$Fence,[Parameter(Mandatory)][System.Collections.IDictionary]$Event)
 $required=@('SchemaVersion','Source','EventId','RunId','Sequence','CapturedUtc','EventType','Outcome','ReasonCode','PreviousHash','EventHash')
 if($Event.Count -ne $required.Count){throw 'INVALID_EVENT'}
 foreach($key in $required){if(@($Event.Keys) -cnotcontains $key){throw 'INVALID_EVENT'}}
 if($Event.SchemaVersion -ne 1 -or $Event.Source -cne 'Synthetic' -or $Event.RunId -cne $RunId.ToString('D') -or $Event.EventId -isnot [string] -or $Event.Sequence -isnot [int] -and $Event.Sequence -isnot [long] -or $Event.Sequence -lt 1 -or $Event.Sequence -gt 10000){throw 'INVALID_EVENT'}
 $id=[guid]::Empty
 if(-not [guid]::TryParseExact($Event.EventId,'D',[ref]$id) -or $id -eq [guid]::Empty -or $Event.EventId -cne $id.ToString('D')){throw 'INVALID_EVENT'}
 foreach($key in @('EventType','Outcome','ReasonCode')){if($Event[$key] -isnot [string] -or $Event[$key] -cnotmatch '\A[A-Za-z][A-Za-z0-9_]{0,79}\z'){throw 'INVALID_EVENT'}}
 $p=@(Get-SMGRIdParameters $TenantId $RunId)
 $p+=@(New-SMGRParameter '@Fence' BigInt $Fence;New-SMGRParameter '@Sequence' Int ([int]$Event.Sequence);New-SMGRParameter '@EventId' UniqueIdentifier $id;New-SMGRParameter '@CapturedUtc' DateTime2 (Convert-SMGRUtc $Event.CapturedUtc);New-SMGRParameter '@EventType' VarChar $Event.EventType -1;New-SMGRParameter '@Outcome' VarChar $Event.Outcome -1;New-SMGRParameter '@EventReason' VarChar $Event.ReasonCode -1;New-SMGRParameter '@PreviousHash' VarBinary (Convert-SMGRHash $Event.PreviousHash) -1;New-SMGRParameter '@EventHash' VarBinary (Convert-SMGRHash $Event.EventHash) -1)
 Invoke-SMGRProcedure $Connection 'ops.AppendAuditEvent' $p
}
function Get-SMGRepositoryAuditChain {
 [CmdletBinding()]
 param([Parameter(Mandatory)]$Connection,[Parameter(Mandatory)][guid]$TenantId,[Parameter(Mandatory)][guid]$RunId)
 $rows=@(Invoke-SMGRProcedure $Connection 'ops.GetAuditChain' @(Get-SMGRIdParameters $TenantId $RunId))
 foreach($row in $rows){
  $event=[ordered]@{}
  foreach($property in $row.PSObject.Properties){$event[$property.Name]=$property.Value}
  $event
 }
}
function Test-SMGRepositoryAuditChain {
 [CmdletBinding()]
 param([Parameter(Mandatory)]$Connection,[Parameter(Mandatory)][guid]$TenantId,[Parameter(Mandatory)][guid]$RunId,[int]$ExpectedCount,[string]$ExpectedHeadHash)
 if($PSBoundParameters.ContainsKey('ExpectedCount') -xor $PSBoundParameters.ContainsKey('ExpectedHeadHash')){throw 'INVALID_CHECKPOINT'}
 $p=@(Get-SMGRIdParameters $TenantId $RunId)
 if($PSBoundParameters.ContainsKey('ExpectedCount')){
  if($ExpectedCount -lt 0 -or $ExpectedCount -gt 10000){throw 'INVALID_CHECKPOINT'}
  $p+=@(New-SMGRParameter '@ExpectedCount' Int $ExpectedCount;New-SMGRParameter '@ExpectedHeadHash' VarBinary (Convert-SMGRHash $ExpectedHeadHash) -1)
 }
 Invoke-SMGRProcedure $Connection 'ops.VerifyAuditChain' $p
}
function Get-SMGRepositoryHistory {
 [CmdletBinding()]
 param([Parameter(Mandatory)]$Connection,[Parameter(Mandatory)][guid]$TenantId,[ValidateRange(1,10000)][int]$Limit=1000)
 if($TenantId -eq [guid]::Empty){throw 'INVALID_ID'}
 $p=@(New-SMGRParameter '@TenantId' UniqueIdentifier $TenantId;New-SMGRParameter '@Limit' Int $Limit)
 Invoke-SMGRCommand $Connection 'SELECT TOP (@Limit) TenantId,CheckId,RunId,AsOfUtc,Section,Status,ReasonCode,Completeness FROM dhc.StatusHistory WHERE TenantId=@TenantId ORDER BY AsOfUtc DESC,RunId,CheckId;' ([System.Data.CommandType]::Text) $p
}
Export-ModuleMember -Function New-SMGRepositoryConnection,Test-SMGRepositoryConnection,Invoke-SMGRepositoryLeaseTransition,Write-SMGRepositoryReport,Write-SMGRepositoryAuditEvent,Get-SMGRepositoryAuditChain,Test-SMGRepositoryAuditChain,Get-SMGRepositoryHistory
