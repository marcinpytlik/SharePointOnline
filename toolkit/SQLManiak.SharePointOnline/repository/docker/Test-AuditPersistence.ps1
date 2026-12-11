#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
Import-Module (Join-Path $root 'governance/OperationalAudit.psm1') -Force
$health=& docker inspect --format '{{.State.Health.Status}}' sqlmaniak-spo-history
if($LASTEXITCODE -ne 0 -or $health -ne 'healthy'){throw 'Lab container must be healthy.'}
$tenant=[guid]::NewGuid()
$run=[guid]::NewGuid()
$events=@()
$types=@('Requested','Identity','Secret','Admitted','Collecting','Analyzing','Reporting','Persisting','Evaluating','Completed')
$outcomes=@('Recorded','Accepted','Ready','Recorded','Recorded','Recorded','Recorded','Recorded','Recorded','Recorded')
$reasons=@('REQUEST_RECEIVED','IDENTITY_MATCH','SECRET_READY','SYNTHETIC_ADMISSION','COLLECTION_STARTED','ANALYSIS_STARTED','REPORT_STARTED','PERSISTENCE_STARTED','EVALUATION_STARTED','RUN_COMPLETED')
# Fixed synthetic timestamps; they are fixture claims, not evidence of actual runtime.
for($i=0;$i -lt $types.Count;$i++){
 $event=New-SMGOperationalAuditEvent -Events $events -RunId $run -EventId ([guid]::NewGuid()) -CapturedUtc ('2026-01-01T00:00:{0:00}Z' -f $i) -EventType $types[$i] -Outcome $outcomes[$i] -ReasonCode $reasons[$i]
 $events+=@($event)
}
$check=Test-SMGOperationalAuditChain -Events $events
if(-not $check.Valid -or -not $check.Terminal -or $check.Count -ne 10){throw 'PowerShell fixture invalid.'}
$hex=[Convert]::ToHexString([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $events -Depth 5 -Compress)))
if($hex -notmatch '\A[0-9A-F]+\z'){throw 'Invalid fixture encoding.'}
function Invoke-LabSql([string[]]$SqlArgs){
 $PSNativeCommandUseErrorActionPreference=$false
 $output=& docker exec sqlmaniak-spo-history sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b -d SQLManiakSPOHistoryLab -h -1 -W "$@"' sh @SqlArgs 2>&1
 $code=$LASTEXITCODE
 $output | ForEach-Object {$_.ToString()}
 if($code -ne 0){throw "SQL command failed: exit $code"}
}
Write-Host "Audit tenant: $tenant; run: $run"
Invoke-LabSql @('-i','/lab/sql/09-audit-procedures.sql') | Write-Host
$output=@(Invoke-LabSql @('-i','/lab/sql/10-audit-test.sql','-v',"TenantId=$tenant","RunId=$run","FixtureHex=$hex"))
$output | Write-Host
$actual=@($output | Where-Object {$_ -match '\AAUDIT_HASH\|'})
if($actual.Count -ne $events.Count){throw 'Missing SQL audit hashes.'}
for($i=0;$i -lt $events.Count;$i++){
 $expected='AUDIT_HASH|{0}|{1}' -f $events[$i].Sequence,$events[$i].EventHash
 if($actual[$i].Trim() -cne $expected){throw "Persisted hash mismatch at sequence $($i+1)."}
}
Write-Host 'PASS Phase05F.4 persisted SHA256 parity: 10/10'
Write-Host 'PASS Phase05F.4 audit persistence (synthetic SQL lab); live runtime NOT RUN.'
