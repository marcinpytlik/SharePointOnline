#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
& (Join-Path $PSScriptRoot 'Test-Phase05D.ps1')
Import-Module (Join-Path $root 'governance/SchedulingPolicy.psm1') -Force
try{
 $p=@{SchemaVersion=1;Source='Synthetic';Environment='Lab';TenantId='11111111-1111-4111-8111-111111111111';ScheduleId='LAB-DHC';IntervalMinutes=60;GraceMinutes=5;LeaseSeconds=60;TimeoutSeconds=180}
 $slot='2026-12-11T12:00:00Z';$run=[guid]::NewGuid().ToString('D')
 $other=[guid]::NewGuid().ToString('D')
 function Assert-Decision($r,$d,$reason,[bool]$changed){
  if($r.Decision -cne $d -or $r.ReasonCode -cne $reason -or $r.Changed -ne $changed -or $r.RuntimeEnabled -ne $false -or $r.ExecutionAuthorized -ne $false){throw "Unexpected decision: $($r.Decision)/$($r.ReasonCode); expected $d/$reason"}
 }
 function Assert-Rejected([scriptblock]$action,[string]$reason){
  $caught=$false
  try{$null=& $action}catch{if($_.Exception.Message -cne $reason){throw};$caught=$true}
  if(-not $caught){throw "Expected rejection: $reason"}
 }
 foreach($case in @(@('2026-12-11T11:59:59Z','NotDue'),@($slot,'Due'),@('2026-12-11T12:05:00Z','Due'),@('2026-12-11T12:05:01Z','Missed'))){
  $d=Get-SMGScheduleDecision -Policy $p -ScheduledUtc $slot -AsOfUtc $case[0]
  if($d.Decision -cne $case[1] -or $d.NextScheduledUtc -cne '2026-12-11T13:00:00Z' -or $d.ExecutionAuthorized -ne $false){throw 'Schedule mismatch'}
 }
 Write-Host 'PASS Phase05E schedule boundaries: 4/4'
 $s=New-SMGLeaseState -Policy $p
 $a=Invoke-SMGLeaseTransition -Policy $p -State $s -Action Acquire -ExpectedRevision 0 -AsOfUtc $slot -RunId $run -ScheduledUtc $slot
 Assert-Decision $a Acquired LEASE_ACQUIRED $true
 if($s.Status -cne 'Idle' -or $a.State.Fence -ne 1 -or $a.State.Revision -ne 1 -or $a.State.ExpiresUtc -cne '2026-12-11T12:01:00Z'){throw 'Acquire mismatch'}
 $busy=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Acquire -ExpectedRevision 1 -AsOfUtc $slot -RunId $other -ScheduledUtc $slot
 Assert-Decision $busy Denied LEASE_BUSY_OR_RECOVERY $false
 $stale=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Acquire -ExpectedRevision 0 -AsOfUtc $slot -RunId $other -ScheduledUtc $slot
 Assert-Decision $stale Denied REVISION_CONFLICT $false
 $wrong=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Release -ExpectedRevision 1 -AsOfUtc $slot -RunId $other -Fence 1
 Assert-Decision $wrong Denied OWNER_OR_FENCE_MISMATCH $false
 $wrong=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Renew -ExpectedRevision 1 -AsOfUtc $slot -RunId $run -Fence 2
 Assert-Decision $wrong Denied OWNER_OR_FENCE_MISMATCH $false
 $clock=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Renew -ExpectedRevision 1 -AsOfUtc '2026-12-11T11:59:59Z' -RunId $run -Fence 1
 Assert-Decision $clock Denied CLOCK_REGRESSION $false
 $same=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Renew -ExpectedRevision 1 -AsOfUtc $slot -RunId $run -Fence 1
 Assert-Decision $same Denied NO_LEASE_EXTENSION $false
 $renew=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Renew -ExpectedRevision 1 -AsOfUtc '2026-12-11T12:00:30Z' -RunId $run -Fence 1
 Assert-Decision $renew Renewed LEASE_RENEWED $true
 if($renew.State.ExpiresUtc -cne '2026-12-11T12:01:30Z' -or $renew.State.Revision -ne 2 -or $renew.State.Fence -ne 1){throw 'Renew mismatch'}
 $release=Invoke-SMGLeaseTransition -Policy $p -State $renew.State -Action Release -ExpectedRevision 2 -AsOfUtc '2026-12-11T12:00:40Z' -RunId $run -Fence 1
 Assert-Decision $release Released LEASE_RELEASED $true
 $duplicate=Invoke-SMGLeaseTransition -Policy $p -State $release.State -Action Acquire -ExpectedRevision 3 -AsOfUtc '2026-12-11T12:00:40Z' -RunId $other -ScheduledUtc $slot
 Assert-Decision $duplicate Denied SLOT_ALREADY_CLAIMED $false
 $next=Invoke-SMGLeaseTransition -Policy $p -State $release.State -Action Acquire -ExpectedRevision 3 -AsOfUtc '2026-12-11T13:00:00Z' -RunId $other -ScheduledUtc '2026-12-11T13:00:00Z'
 Assert-Decision $next Acquired LEASE_ACQUIRED $true
 if($next.State.Fence -ne 2 -or $next.State.Revision -ne 4){throw 'Fence did not advance'}
 Write-Host 'PASS Phase05E lease lifecycle and optimistic concurrency: 11/11'
 $expired=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Reconcile -ExpectedRevision 1 -AsOfUtc '2026-12-11T12:01:00Z'
 Assert-Decision $expired RecoveryRequired LEASE_EXPIRED $true
 $blocked=Invoke-SMGLeaseTransition -Policy $p -State $expired.State -Action Acquire -ExpectedRevision 2 -AsOfUtc '2026-12-11T13:00:00Z' -RunId $other -ScheduledUtc '2026-12-11T13:00:00Z'
 Assert-Decision $blocked Denied LEASE_BUSY_OR_RECOVERY $false
 $blocked=Invoke-SMGLeaseTransition -Policy $p -State $expired.State -Action Release -ExpectedRevision 2 -AsOfUtc '2026-12-11T12:01:01Z' -RunId $run -Fence 1
 Assert-Decision $blocked Denied EXTERNAL_RECOVERY_REQUIRED $false
 $timed=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Reconcile -ExpectedRevision 1 -AsOfUtc '2026-12-11T12:03:00Z'
 Assert-Decision $timed RecoveryRequired RUN_TIMEOUT $true
 $active=Invoke-SMGLeaseTransition -Policy $p -State $a.State -Action Reconcile -ExpectedRevision 1 -AsOfUtc '2026-12-11T12:00:59Z'
 Assert-Decision $active Denied LEASE_STILL_ACTIVE $false
 $r=$a
 foreach($t in @('2026-12-11T12:00:50Z','2026-12-11T12:01:40Z','2026-12-11T12:02:30Z')){
  $r=Invoke-SMGLeaseTransition -Policy $p -State $r.State -Action Renew -ExpectedRevision $r.State.Revision -AsOfUtc $t -RunId $run -Fence 1
  Assert-Decision $r Renewed LEASE_RENEWED $true
 }
 if($r.State.ExpiresUtc -cne $r.State.DeadlineUtc){throw 'Deadline cap missing'}
 Write-Host 'PASS Phase05E expiry, recovery and timeout: 8/8'
 foreach($case in @(
 @{Field='Environment';Value='Production';Reason='INVALID_SCOPE'},
 @{Field='Source';Value='Live';Reason='INVALID_SCOPE'},
 @{Field='GraceMinutes';Value=60;Reason='INVALID_NUMBER'},
 @{Field='LeaseSeconds';Value=181;Reason='INVALID_NUMBER'},
 @{Field='IntervalMinutes';Value=0;Reason='INVALID_NUMBER'},
 @{Field='ScheduleId';Value='bad/path';Reason='INVALID_SCHEDULE'},
 @{Field='Password';Value='SYNTHETIC';Reason='INVALID_FIELDS'}
 )){
  $bad=$p.Clone();$bad[$case.Field]=$case.Value
  Assert-Rejected {New-SMGLeaseState -Policy $bad} $case.Reason
 }
 Assert-Rejected {Get-SMGScheduleDecision -Policy $p -ScheduledUtc $slot -AsOfUtc '2026-12-11T12:00:00+01:00'} 'INVALID_UTC'
 $bad=New-SMGLeaseState -Policy $p;$bad.TenantId=$other
 Assert-Rejected {Invoke-SMGLeaseTransition -Policy $p -State $bad -Action Reconcile -ExpectedRevision 0 -AsOfUtc $slot} 'STATE_BINDING_MISMATCH'
 $bad=New-SMGLeaseState -Policy $p;$bad.RunId=$run
 Assert-Rejected {Invoke-SMGLeaseTransition -Policy $p -State $bad -Action Reconcile -ExpectedRevision 0 -AsOfUtc $slot} 'INVALID_STATE'
 Write-Host 'PASS Phase05E invalid policies and states: 10/10'
 if(@(Get-Command -Module SchedulingPolicy).Count -ne 3){throw 'API mismatch'}
 Write-Host 'PASS Phase05E scheduling API: 3 exports'
}finally{Remove-Module SchedulingPolicy -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase05E scheduling and concurrency (synthetic only); runtime NOT RUN.'
