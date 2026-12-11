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
 param([string]$SqlArgsJson)
 $SqlArgs=[string[]]@(ConvertFrom-Json -InputObject $SqlArgsJson)
 $ErrorActionPreference='Stop'
 $PSNativeCommandUseErrorActionPreference=$false
 $out=& docker exec sqlmaniak-spo-history sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b -d SQLManiakSPOHistoryLab -h -1 -W "$@"' sh @SqlArgs 2>&1
 if($LASTEXITCODE -ne 0){throw "SQL command failed: $($out -join [Environment]::NewLine)"}
 $out | ForEach-Object { $_.ToString() }
}
function Invoke-LabSql([string[]]$SqlArgs){
 & $runner (ConvertTo-Json -InputObject $SqlArgs -Compress)
}
Invoke-LabSql @('-i','/lab/sql/02-procedures.sql')
$seed=@(Invoke-LabSql @('-i','/lab/sql/06-concurrency-seed.sql','-v',"TenantId=$tenant","ExpiryTenantId=$expiry"))
$seed | Write-Host
# Read the exact persisted schedule anchor, also used as the worker barrier.
$clock=@($seed | Where-Object {$_ -match '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}
if($clock.Count -ne 1){throw 'Cannot determine server UTC barrier.'}
$gate=$clock[0].Trim()
Write-Host "Shared schedule anchor / UTC barrier: $gate"
$jobs=@()
try{
 foreach($worker in @($a,$b)){
  $argsForWorker=@('-i','/lab/sql/07-concurrency-worker.sql','-v',"TenantId=$tenant","WorkerRunId=$worker","GateUtc=$gate")
  $jobs+=Start-Job -Name "SPO-Race-$worker" -ScriptBlock $runner -ArgumentList (ConvertTo-Json -InputObject $argsForWorker -Compress)
 }
 $null=$jobs | Wait-Job -Timeout 90
 $output=@()
 foreach($job in $jobs){
  Write-Host "Worker $($job.Name): $($job.State)"
  foreach($child in $job.ChildJobs){
   if($child.JobStateInfo.Reason){Write-Host "Worker failure: $($child.JobStateInfo.Reason.Message)"}
  }
  $records=@(Receive-Job -Job $job -Keep -ErrorAction Continue 2>&1)
  foreach($record in $records){Write-Host $record.ToString()}
  $output+=@($records | ForEach-Object {$_.ToString()})
 }
 if(@($jobs | Where-Object State -ne Completed).Count){throw 'Race workers did not complete successfully; see worker diagnostics above.'}
 $ready=@($output | Where-Object {$_ -match '^WORKER_READY\|'})
 $results=@($output | Where-Object {$_ -match '^WORKER_RESULT\|'})
 if($ready.Count -ne 2 -or $results.Count -ne 2){throw 'Missing race evidence.'}
 $spids=@($results | ForEach-Object {($_ -split '\|')[1]} | Sort-Object -Unique)
 if($spids.Count -ne 2 -or @($results | Where-Object {$_ -match '\|LEASE_ACQUIRED\|'}).Count -ne 1 -or @($results | Where-Object {$_ -match '\|REVISION_CONFLICT\|'}).Count -ne 1){throw 'Race invariant failed.'}
 Write-Host 'PASS Phase05F.3 two independent sessions; one acquisition and one revision conflict'
}finally{
 $jobs | Where-Object State -in @('Running','NotStarted','Blocked') | Stop-Job
 $jobs | Remove-Job -Force
}
Invoke-LabSql @('-i','/lab/sql/08-concurrency-verify.sql','-v',"TenantId=$tenant","ExpiryTenantId=$expiry","WorkerA=$a","WorkerB=$b")
Write-Host 'PASS Phase05F.3 concurrency and fencing (synthetic SQL lab); live provider runtime NOT RUN.'
})
if($clock.Count -ne 1){throw 'Cannot determine server UTC barrier.'}
$gate=$clock[0].Trim()
$jobs=@()
try{
 foreach($worker in @($a,$b)){
  $argsForWorker=@('-i','/lab/sql/07-concurrency-worker.sql','-v',"TenantId=$tenant","WorkerRunId=$worker","GateUtc=$gate")
  $jobs+=Start-Job -Name "SPO-Race-$worker" -ScriptBlock $runner -ArgumentList (ConvertTo-Json -InputObject $argsForWorker -Compress)
 }
 $null=$jobs | Wait-Job -Timeout 60
 $output=@()
 foreach($job in $jobs){
  Write-Host "Worker $($job.Name): $($job.State)"
  foreach($child in $job.ChildJobs){
   if($child.JobStateInfo.Reason){Write-Host "Worker failure: $($child.JobStateInfo.Reason.Message)"}
  }
  $records=@(Receive-Job -Job $job -Keep -ErrorAction Continue 2>&1)
  foreach($record in $records){Write-Host $record.ToString()}
  $output+=@($records | ForEach-Object {$_.ToString()})
 }
 if(@($jobs | Where-Object State -ne Completed).Count){throw 'Race workers did not complete successfully; see worker diagnostics above.'}
 $ready=@($output | Where-Object {$_ -match '^WORKER_READY\|'})
 $results=@($output | Where-Object {$_ -match '^WORKER_RESULT\|'})
 if($ready.Count -ne 2 -or $results.Count -ne 2){throw 'Missing race evidence.'}
 $spids=@($results | ForEach-Object {($_ -split '\|')[1]} | Sort-Object -Unique)
 if($spids.Count -ne 2 -or @($results | Where-Object {$_ -match '\|LEASE_ACQUIRED\|'}).Count -ne 1 -or @($results | Where-Object {$_ -match '\|REVISION_CONFLICT\|'}).Count -ne 1){throw 'Race invariant failed.'}
 Write-Host 'PASS Phase05F.3 two independent sessions; one acquisition and one revision conflict'
}finally{
 $jobs | Where-Object State -in @('Running','NotStarted','Blocked') | Stop-Job
 $jobs | Remove-Job -Force
}
Invoke-LabSql @('-i','/lab/sql/08-concurrency-verify.sql','-v',"TenantId=$tenant","ExpiryTenantId=$expiry","WorkerA=$a","WorkerB=$b")
Write-Host 'PASS Phase05F.3 concurrency and fencing (synthetic SQL lab); live provider runtime NOT RUN.'
