#Requires -Version 7.4
[CmdletBinding()]
param([Parameter(Mandatory)][pscredential]$Credential)
$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
Import-Module (Join-Path $root 'governance/HistoricalRepository.psm1') -Force
Import-Module (Join-Path $root 'governance/OperationalAudit.psm1') -Force
$connection=New-SMGRepositoryConnection -Credential $Credential
try{
 $check=Test-SMGRepositoryConnection -Connection $connection
 if(-not $check.Valid){throw 'Connection contract failed.'}
 Write-Host 'PASS Phase05F.5 SqlClient connection and lab contract'
 $tenant=[guid]'5129db04-4feb-4d34-bb86-d4dba93fc1a0'
 $run=[guid]'300f74ca-4b83-41cb-826f-55911d3f7c25'
 $head='7D3DC7FC2071EB4CCB0DF5ABE9ACFB55BF5AFA51CF73AE9E2B91BBB500DC6B23'
 $events=@(Get-SMGRepositoryAuditChain -Connection $connection -TenantId $tenant -RunId $run)
 $verify=Test-SMGOperationalAuditChain -Events $events -ExpectedCount 10 -ExpectedHeadHash $head
 if(-not $verify.Valid -or -not $verify.Terminal){throw 'PowerShell readback validation failed.'}
 $sql=Test-SMGRepositoryAuditChain -Connection $connection -TenantId $tenant -RunId $run -ExpectedCount 10 -ExpectedHeadHash $head
 if(-not $sql.Valid -or $sql.HeadHash -cne $head){throw 'SQL readback validation failed.'}
 Write-Host 'PASS Phase05F.5 readback parity and external checkpoint'
 $history=@(Get-SMGRepositoryHistory -Connection $connection -TenantId ([guid]'11111111-1111-4111-8111-111111111111'))
 if($history.Count -ne 7){throw 'Original smoke history missing or unexpected count.'}
 $history | Format-Table CheckId,Status,AsOfUtc
 Write-Host 'PASS Phase05F.5 history readback: 7/7'
 $tenant=[guid]::NewGuid();$run=[guid]::NewGuid()
 # Administrator-only setup, strictly generated lab fixture; not adapter functionality.
 $cmd=$connection.CreateCommand()
 try{
  $cmd.CommandText=@'
SET XACT_ABORT ON; SET NOCOUNT ON;
DECLARE @slot datetime2(0)=DATEADD(second,-1,CONVERT(datetime2(0),SYSUTCDATETIME()));
BEGIN TRAN;
INSERT gov.Tenant VALUES(@tenant,'Lab');
INSERT gov.PolicyRevision VALUES(@tenant,1);
INSERT ops.Schedule VALUES(@tenant,1,@slot,60,5,120,240);
INSERT ops.Lease(TenantId) VALUES(@tenant);
COMMIT;
SELECT CONVERT(char(19),@slot,126)+'Z';
'@
  $null=$cmd.Parameters.Add('@tenant',[System.Data.SqlDbType]::UniqueIdentifier)
  $cmd.Parameters['@tenant'].Value=$tenant
  $slot=[string]$cmd.ExecuteScalar()
 }finally{$cmd.Dispose()}
 $lease=Invoke-SMGRepositoryLeaseTransition -Connection $connection -TenantId $tenant -ExpectedRevision 0 -Action Acquire -RunId $run -ScheduledUtc $slot
 if($lease.ReasonCode -cne 'LEASE_ACQUIRED' -or $lease.Fence -ne 1){throw 'Acquire failed.'}
 $event=New-SMGOperationalAuditEvent -Events @() -RunId $run -EventId ([guid]::NewGuid()) -CapturedUtc $slot -EventType Requested -Outcome Recorded -ReasonCode REQUEST_RECEIVED
 foreach($expected in @('STORED','ALREADY_STORED')){
  $result=Write-SMGRepositoryAuditEvent -Connection $connection -TenantId $tenant -RunId $run -Fence 1 -Event $event
  if($result.ReasonCode -cne $expected){throw 'Audit write/replay failed.'}
 }
 $read=@(Get-SMGRepositoryAuditChain -Connection $connection -TenantId $tenant -RunId $run)
 if(-not (Test-SMGOperationalAuditChain -Events $read -ExpectedCount 1 -ExpectedHeadHash $event.EventHash).Valid){throw 'New audit readback failed.'}
 $names=@('Inventory','Security','Storage','Metadata','Search','Audit','Drift')
 $sections=@();$checks=@()
 foreach($name in $names){
  $sections+=@([ordered]@{Name=$name;Execution='Completed';Completeness='Complete';CheckCount=1;StatusCounts=[ordered]@{PASS=1;WARN=0;FAIL=0;UNKNOWN=0;BLOCKED=0;'NOT RUN'=0}})
  $checks+=@([ordered]@{RunId=$run.ToString('D');Section=$name;CheckId="$name.Adapter";Status='PASS';ReasonCode='SYNTHETIC'})
 }
 $report=[ordered]@{SchemaVersion=1;RunId=$run.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;RuntimeEnabled=$false;AsOfUtc=$slot;Execution='Complete';Completeness='Complete';OverallStatus='PASS';StatusCounts=[ordered]@{PASS=7;WARN=0;FAIL=0;UNKNOWN=0;BLOCKED=0;'NOT RUN'=0};Sections=$sections;Checks=$checks}
 $json=ConvertTo-Json -InputObject $report -Depth 8 -Compress
 foreach($expected in @('STORED','ALREADY_STORED')){
  $result=Write-SMGRepositoryReport -Connection $connection -TenantId $tenant -RunId $run -Fence 1 -ReportJson $json
  if($result.ReasonCode -cne $expected){throw 'Report write/replay failed.'}
 }
 if(@(Get-SMGRepositoryHistory -Connection $connection -TenantId $tenant).Count -ne 7){throw 'New history mismatch.'}
 $lease=Invoke-SMGRepositoryLeaseTransition -Connection $connection -TenantId $tenant -ExpectedRevision 1 -Action Release -RunId $run -Fence 1
 if($lease.ReasonCode -cne 'LEASE_RELEASED'){throw 'Release failed.'}
 Write-Host "PASS Phase05F.5 adapter write/replay/read/release; tenant $tenant; run $run"
}finally{$connection.Dispose()}
Write-Host 'PASS Phase05F.5 repository adapter (synthetic SQL lab); live runtime NOT RUN.'
