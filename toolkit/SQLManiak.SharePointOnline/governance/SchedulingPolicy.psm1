#Requires -Version 7.4
Set-StrictMode -Version Latest
# Pure synthetic scheduling model. No real lock, scheduler, provider or persistence.
function Read-SMGTimestamp($Value){
 $t=[datetimeoffset]::MinValue
 if($Value -isnot [string] -or $Value -cnotmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$' -or -not [datetimeoffset]::TryParseExact($Value,"yyyy-MM-dd'T'HH:mm:ss'Z'",[cultureinfo]::InvariantCulture,([Globalization.DateTimeStyles]::AssumeUniversal -bor [Globalization.DateTimeStyles]::AdjustToUniversal),[ref]$t)){throw 'INVALID_UTC'}
 return $t
}
function Format-SMGTimestamp([datetimeoffset]$Value){$Value.UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'",[cultureinfo]::InvariantCulture)}
function Assert-SMGShape($Object,[string[]]$Names){
 if($Object -isnot [System.Collections.IDictionary] -or $Object.Count -ne $Names.Count){throw 'INVALID_FIELDS'}
 foreach($name in $Names){if(@($Object.Keys) -cnotcontains $name){throw 'INVALID_FIELDS'}}
}
function Assert-SMGNumber($Value,[long]$Min,[long]$Max){
 if(($Value -isnot [int] -and $Value -isnot [long]) -or $Value -lt $Min -or $Value -gt $Max){throw 'INVALID_NUMBER'}
}
function Assert-SMGId($Value){
 $g=[guid]::Empty
 if($Value -isnot [string] -or -not [guid]::TryParseExact($Value,'D',[ref]$g) -or $g -eq [guid]::Empty -or $Value -cne $g.ToString('D')){throw 'INVALID_ID'}
}
function Assert-SMGSchedule($p){
 Assert-SMGShape $p @('SchemaVersion','Source','Environment','TenantId','ScheduleId','IntervalMinutes','GraceMinutes','LeaseSeconds','TimeoutSeconds')
 Assert-SMGNumber $p.SchemaVersion 1 1
 if($p.Source -isnot [string] -or $p.Source -cne 'Synthetic' -or $p.Environment -isnot [string] -or $p.Environment -cne 'Lab'){throw 'INVALID_SCOPE'}
 Assert-SMGId $p.TenantId
 if($p.ScheduleId -isnot [string] -or $p.ScheduleId -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,39}$'){throw 'INVALID_SCHEDULE'}
 Assert-SMGNumber $p.IntervalMinutes 1 10080
 Assert-SMGNumber $p.GraceMinutes 0 ($p.IntervalMinutes-1)
 Assert-SMGNumber $p.TimeoutSeconds 1 86400
 Assert-SMGNumber $p.LeaseSeconds 1 $p.TimeoutSeconds
}
function Get-SMGScheduleDecision {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Policy,[Parameter(Mandatory)][string]$ScheduledUtc,[Parameter(Mandatory)][string]$AsOfUtc)
 Assert-SMGSchedule $Policy
 $due=Read-SMGTimestamp $ScheduledUtc;$now=Read-SMGTimestamp $AsOfUtc
 $elapsed=($now-$due).TotalSeconds
 $decision=if($elapsed -lt 0){'NotDue'}elseif($elapsed -le ($Policy.GraceMinutes*60)){'Due'}else{'Missed'}
 # No implicit catch-up or automatic scheduling. Caller declares the slot.
 [pscustomobject][ordered]@{SchemaVersion=1;Source='Synthetic';Decision=$decision;ScheduledUtc=$ScheduledUtc;NextScheduledUtc=(Format-SMGTimestamp ($due.AddMinutes($Policy.IntervalMinutes)));RuntimeEnabled=$false;ExecutionAuthorized=$false}
}
function New-SMGLeaseState {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Policy)
 Assert-SMGSchedule $Policy
 # Conservative tenant-wide lock for the entire DHC, regardless of site or schedule alias.
 [ordered]@{SchemaVersion=1;Source='Synthetic';TenantId=$Policy.TenantId;ScheduleId=$Policy.ScheduleId;IntervalMinutes=$Policy.IntervalMinutes;GraceMinutes=$Policy.GraceMinutes;LeaseSeconds=$Policy.LeaseSeconds;TimeoutSeconds=$Policy.TimeoutSeconds;Revision=[long]0;Fence=[long]0;Status='Idle';RunId=$null;ScheduledUtc=$null;StartedUtc=$null;ExpiresUtc=$null;DeadlineUtc=$null;LastActionUtc=$null;LastClaimedSlotUtc=$null}
}
function Invoke-SMGLeaseTransition {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
 [Parameter(Mandatory)][System.Collections.IDictionary]$State,
 [Parameter(Mandatory)][ValidateSet('Acquire','Renew','Release','Reconcile')][string]$Action,
 [Parameter(Mandatory)][long]$ExpectedRevision,
 [Parameter(Mandatory)][string]$AsOfUtc,
 [string]$RunId,
 [string]$ScheduledUtc,
 [long]$Fence
 )
 Assert-SMGSchedule $Policy
 $template=New-SMGLeaseState -Policy $Policy
 Assert-SMGShape $State @($template.Keys)
 foreach($k in @('SchemaVersion','Source','TenantId','ScheduleId','IntervalMinutes','GraceMinutes','LeaseSeconds','TimeoutSeconds')){
  if($State[$k] -is [array] -or $State[$k] -cne $template[$k]){throw 'STATE_BINDING_MISMATCH'}
 }
 foreach($k in @('SchemaVersion','IntervalMinutes','GraceMinutes','LeaseSeconds','TimeoutSeconds')){Assert-SMGNumber $State[$k] $template[$k] $template[$k]}
 Assert-SMGNumber $State.Revision 0 ([long]::MaxValue-1)
 Assert-SMGNumber $State.Fence 0 $State.Revision
 if($State.Status -isnot [string] -or $State.Status -cnotin @('Idle','Active','RecoveryRequired')){throw 'INVALID_STATE'}
 $now=Read-SMGTimestamp $AsOfUtc
 $last=$null
 if($null -ne $State.LastActionUtc){$last=Read-SMGTimestamp $State.LastActionUtc}
 if($State.Revision -eq 0){
  if($State.Fence -ne 0 -or $State.Status -cne 'Idle' -or $null -ne $last -or $null -ne $State.LastClaimedSlotUtc){throw 'INVALID_STATE'}
 }else{
  if($null -eq $last -or $State.Fence -lt 1 -or $null -eq $State.LastClaimedSlotUtc){throw 'INVALID_STATE'}
  $claimed=Read-SMGTimestamp $State.LastClaimedSlotUtc
  if($claimed -gt $last){throw 'INVALID_STATE'}
 }
 if($State.Status -ceq 'Idle'){
  foreach($k in @('RunId','ScheduledUtc','StartedUtc','ExpiresUtc','DeadlineUtc')){if($null -ne $State[$k]){throw 'INVALID_STATE'}}
 }else{
  Assert-SMGId $State.RunId
  $slot=Read-SMGTimestamp $State.ScheduledUtc
  $start=Read-SMGTimestamp $State.StartedUtc
  $expires=Read-SMGTimestamp $State.ExpiresUtc
  $deadline=Read-SMGTimestamp $State.DeadlineUtc
  if($State.ScheduledUtc -cne $State.LastClaimedSlotUtc -or $slot -gt $start -or $start -gt $last -or $expires -le $start -or $expires -gt $deadline -or $deadline -ne $start.AddSeconds($Policy.TimeoutSeconds)){throw 'INVALID_STATE'}
 }
 $next=[ordered]@{};foreach($k in $State.Keys){$next[$k]=$State[$k]}
 $decision='Denied';$reason='INVALID_ACTION';$changed=$false
 if($ExpectedRevision -ne $State.Revision){$reason='REVISION_CONFLICT'}
 elseif($null -ne $last -and $now -lt $last){$reason='CLOCK_REGRESSION'}
 elseif($Action -eq 'Acquire'){
  Assert-SMGId $RunId
  $due=Read-SMGTimestamp $ScheduledUtc
  if($PSBoundParameters.ContainsKey('Fence')){throw 'UNEXPECTED_FENCE'}
  if($State.Status -ne 'Idle'){$reason='LEASE_BUSY_OR_RECOVERY'}
  elseif($null -ne $State.LastClaimedSlotUtc -and $due -le (Read-SMGTimestamp $State.LastClaimedSlotUtc)){$reason='SLOT_ALREADY_CLAIMED'}
  else{
   $schedule=Get-SMGScheduleDecision -Policy $Policy -ScheduledUtc $ScheduledUtc -AsOfUtc $AsOfUtc
   if($schedule.Decision -ne 'Due'){$reason='SLOT_'+$schedule.Decision.ToUpperInvariant()}
   else{
    $next.Fence=[long]($State.Fence+1);$next.Status='Active';$next.RunId=$RunId
    $next.ScheduledUtc=$ScheduledUtc;$next.LastClaimedSlotUtc=$ScheduledUtc;$next.StartedUtc=$AsOfUtc
    $next.ExpiresUtc=Format-SMGTimestamp ($now.AddSeconds($Policy.LeaseSeconds))
    $next.DeadlineUtc=Format-SMGTimestamp ($now.AddSeconds($Policy.TimeoutSeconds))
    $decision='Acquired';$reason='LEASE_ACQUIRED';$changed=$true
   }
  }
 }elseif($State.Status -eq 'Idle'){$reason='NO_ACTIVE_LEASE'}
 elseif($PSBoundParameters.ContainsKey('ScheduledUtc')){throw 'UNEXPECTED_SLOT'}
 elseif($State.Status -eq 'Active' -and ($now -ge $expires -or $now -ge $deadline)){
  # Expiry never automatically releases or transfers ownership.
  $next.Status='RecoveryRequired';$decision='RecoveryRequired';$reason=if($now -ge $deadline){'RUN_TIMEOUT'}else{'LEASE_EXPIRED'};$changed=$true
 }elseif($Action -eq 'Reconcile'){
  # No assertion that an old worker stopped. Recovery remains blocked until external evidence exists.
  $reason=if($State.Status -eq 'RecoveryRequired'){'EXTERNAL_RECOVERY_REQUIRED'}else{'LEASE_STILL_ACTIVE'}
 }elseif($State.Status -eq 'RecoveryRequired'){$reason='EXTERNAL_RECOVERY_REQUIRED'}
 elseif(-not $PSBoundParameters.ContainsKey('Fence') -or $Fence -ne $State.Fence -or $RunId -cne $State.RunId){$reason='OWNER_OR_FENCE_MISMATCH'}
 elseif($Action -eq 'Renew'){
  $candidate=$now.AddSeconds($Policy.LeaseSeconds)
  if($candidate -gt $deadline){$candidate=$deadline}
  if($candidate -le $expires){$reason='NO_LEASE_EXTENSION'}
  else{$next.ExpiresUtc=Format-SMGTimestamp $candidate;$decision='Renewed';$reason='LEASE_RENEWED';$changed=$true}
 }elseif($Action -eq 'Release'){
  $next.Status='Idle'
  foreach($k in @('RunId','ScheduledUtc','StartedUtc','ExpiresUtc','DeadlineUtc')){$next[$k]=$null}
  $decision='Released';$reason='LEASE_RELEASED';$changed=$true
 }
 if($changed){$next.Revision=[long]($State.Revision+1);$next.LastActionUtc=$AsOfUtc}
 [pscustomobject][ordered]@{SchemaVersion=1;Source='Synthetic';Decision=$decision;ReasonCode=$reason;Changed=$changed;State=$next;RuntimeEnabled=$false;ExecutionAuthorized=$false}
}
Export-ModuleMember -Function Get-SMGScheduleDecision,New-SMGLeaseState,Invoke-SMGLeaseTransition
