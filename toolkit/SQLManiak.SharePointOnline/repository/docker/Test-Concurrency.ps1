#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$container='sqlmaniak-spo-history'
$health=& docker inspect --format '{{.State.Health.Status}}' $container
if($LASTEXITCODE -ne 0 -or $health -ne 'healthy'){throw 'Lab container must be healthy.'}
$tenant=[guid]::NewGuid().ToString('D')
$expiry=[guid]::NewGuid().ToString('D')
$a=[guid]::NewGuid().ToString('D')
$b=[guid]::NewGuid().ToString('D')
Write-Host "Race tenant: $tenant; expiry tenant: $expiry"
$runner={
 param([string[]]$SqlArgs)
 $ErrorActionPreference='Stop'
 $out=& docker exec sqlmaniak-spo-history sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b -d SQLManiakSPOHistoryLab -h -1 -W "$@"' sh @SqlArgs
 if($LASTEXITCODE -ne 0){throw "SQL command failed: $($out -join [Environment]::NewLine)"}
 $out
}
& $runner @('-i','/lab/sql/02-procedures.sql')
& $runner @('-i','/lab/sql/06-concurrency-seed.sql','-v',"TenantId=$tenant","ExpiryTenantId=$expiry")
# Use server UTC, not workstation time. Future barrier allows independent sqlcmd startup.
$clock=@(& $runner @('-Q',"SET NOCOUNT ON; SELECT CONVERT(varchar(33),DATEADD(second,12,SYSUTCDATETIME()),126);") | Where-Object {$_ -match '^\d{4}-\d{2}-\d{2}T'})
if($clock.Count -ne 1){throw 'Cannot determine server UTC barrier.'}
$gate=$clock[0].Trim()
$jobs=@()
try{
 foreach($worker in @($a,$b)){
  $argsForWorker=@('-i','/lab/sql/07-concurrency-worker.sql','-v',"TenantId=$tenant","WorkerRunId=$worker","GateUtc=$gate")
  $jobs+=Start-Job -ScriptBlock $runner -ArgumentList (,$argsForWorker)
 }
 $done=@($jobs | Wait-Job -Timeout 45)
 if($done.Count -ne 2 -or @($jobs | Where-Object State -ne Completed).Count){throw 'Race workers did not complete successfully.'}
 $output=@($jobs | Receive-Job -ErrorAction Stop)
 $output | Write-Host
 $ready=@($output | Where-Object {$_ -match '^WORKER_READY\|'})
 $results=@($output | Where-Object {$_ -match '^WORKER_RESULT\|'})
 if($ready.Count -ne 2 -or $results.Count -ne 2){throw 'Missing race evidence.'}
 $spids=@($results | ForEach-Object {($_ -split '\|')[1]} | Sort-Object -Unique)
 if($spids.Count -ne 2 -or @($results | Where-Object {$_ -match '\|LEASE_ACQUIRED\|'}).Count -ne 1 -or @($results | Where-Object {$_ -match '\|REVISION_CONFLICT\|'}).Count -ne 1){throw 'Race invariant failed.'}
 Write-Host 'PASS Phase05F.3 two independent sessions; one acquisition and one revision conflict'
}finally{
 $jobs | Where-Object State -eq Running | Stop-Job
 $jobs | Remove-Job -Force
}
& $runner @('-i','/lab/sql/08-concurrency-verify.sql','-v',"TenantId=$tenant","ExpiryTenantId=$expiry","WorkerA=$a","WorkerB=$b")
Write-Host 'PASS Phase05F.3 concurrency and fencing (synthetic SQL lab); live provider runtime NOT RUN.'
