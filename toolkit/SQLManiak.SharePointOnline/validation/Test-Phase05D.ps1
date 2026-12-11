#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
& (Join-Path $PSScriptRoot 'Test-Phase05C.ps1')
Import-Module (Join-Path $root 'governance/OperationalAudit.psm1') -Force
try{
 $run=[guid]::NewGuid()
 $time='2026-12-11T12:00:00Z'
 function Add-Event([object[]]$chain,[string]$type,[string]$outcome,[string]$reason,[guid]$id=[guid]::NewGuid(),[guid]$runId=$run,[string]$utc=$time){
  New-SMGOperationalAuditEvent -Events $chain -RunId $runId -EventId $id -CapturedUtc $utc -EventType $type -Outcome $outcome -ReasonCode $reason
 }
 function Assert-Chain($result,[bool]$valid,[string]$reason){
  if($result.Valid -ne $valid -or $result.ReasonCode -cne $reason -or $result.ExecutionAuthorized -ne $false -or $result.RuntimeEnabled -ne $false){throw "Unexpected chain result: $($result.ReasonCode); expected $reason"}
 }
 function Assert-Rejected([scriptblock]$action,[string]$reason){
  $caught=$false
  try{$null=& $action}catch{if($_.Exception.Message -cne $reason){throw};$caught=$true}
  if(-not $caught){throw "Expected rejection: $reason"}
 }
 function Copy-Chain([object[]]$chain){
  $out=foreach($e in $chain){$copy=[ordered]@{};foreach($k in $e.Keys){$copy[$k]=$e[$k]};$copy}
  return ,@($out)
 }
 $chain=@()
 foreach($step in @(
  @('Requested','Recorded','REQUEST_RECEIVED'),
  @('Identity','Accepted','IDENTITY_MATCH'),
  @('Secret','Ready','SECRET_READY'),
  @('Admitted','Recorded','SYNTHETIC_ADMISSION'),
  @('Collecting','Recorded','COLLECTION_STARTED'),
  @('Analyzing','Recorded','ANALYSIS_STARTED'),
  @('Reporting','Recorded','REPORT_STARTED'),
  @('Persisting','Recorded','PERSISTENCE_STARTED'),
  @('Evaluating','Recorded','EVALUATION_STARTED'),
  @('Completed','Recorded','RUN_COMPLETED')
 )){
  $chain+=@(Add-Event $chain $step[0] $step[1] $step[2])
 }
 $result=Test-SMGOperationalAuditChain -Events $chain
 Assert-Chain $result $true 'CHAIN_VALID'
 if($result.Count -ne 10 -or -not $result.Terminal){throw 'Completed chain mismatch'}
 $head=$result.HeadHash
 Assert-Chain (Test-SMGOperationalAuditChain -Events $chain -ExpectedHeadHash $head -ExpectedCount 10) $true 'CHAIN_VALID'
 Assert-Chain (Test-SMGOperationalAuditChain -Events @()) $true 'CHAIN_VALID'
 Write-Host 'PASS Phase05D completed lifecycle, empty chain and checkpoint'
 $prefix=@($chain[0])
 $denied=$prefix+@(Add-Event $prefix Identity Denied IDENTITY_DENIED)
 $blocked=$denied+@(Add-Event $denied Blocked Recorded ADMISSION_BLOCKED)
 Assert-Chain (Test-SMGOperationalAuditChain -Events $blocked) $true 'CHAIN_VALID'
 $prefix=@($chain[0..1])
 foreach($case in @(@('Denied','SECRET_DENIED'),@('Unknown','SECRET_UNKNOWN'))){
  $denied=$prefix+@(Add-Event $prefix Secret $case[0] $case[1])
  $blocked=$denied+@(Add-Event $denied Blocked Recorded ADMISSION_BLOCKED)
  Assert-Chain (Test-SMGOperationalAuditChain -Events $blocked) $true 'CHAIN_VALID'
  Assert-Rejected {Add-Event $denied Admitted Recorded SYNTHETIC_ADMISSION} 'INVALID_TRANSITION'
 }
 foreach($case in @(@('Warn','SECRET_EXPIRING'),@('NotRequired','SECRET_NOT_REQUIRED'))){
  $ready=$prefix+@(Add-Event $prefix Secret $case[0] $case[1])
  $admitted=$ready+@(Add-Event $ready Admitted Recorded SYNTHETIC_ADMISSION)
  Assert-Chain (Test-SMGOperationalAuditChain -Events $admitted) $true 'CHAIN_VALID'
 }
 foreach($case in @(@('Failed','OPERATION_FAILED'),@('Cancelled','RUN_CANCELLED'),@('Partial','EVIDENCE_PARTIAL'))){
  $prefix=@($chain[0..4])
  $terminal=$prefix+@(Add-Event $prefix $case[0] Recorded $case[1])
  $result=Test-SMGOperationalAuditChain -Events $terminal
  Assert-Chain $result $true 'CHAIN_VALID'
  if(-not $result.Terminal){throw 'Terminal flag missing'}
 }
 Write-Host 'PASS Phase05D alternate outcomes: 8/8; denied/unknown admission gates: 2/2'
 $cases=@(
 @{Field='EventHash';Value=('F'*64);Reason='HASH_MISMATCH'},
 @{Field='PreviousHash';Value=('F'*64);Reason='HASH_MISMATCH'},
 @{Field='Sequence';Value=3;Reason='INVALID_SEQUENCE'},
 @{Field='RunId';Value=[guid]::NewGuid().ToString('D');Reason='RUN_OR_TIME_MISMATCH'},
 @{Field='CapturedUtc';Value='2026-12-11T11:59:59Z';Reason='RUN_OR_TIME_MISMATCH'},
 @{Field='EventId';Value=$chain[0].EventId;Reason='DUPLICATE_EVENT'},
 @{Field='ReasonCode';Value='raw exception';Reason='INVALID_EVENT'},
 @{Field='Source';Value='Live';Reason='INVALID_SCHEMA'},
 @{Field='Token';Value='SYNTHETIC';Reason='INVALID_FIELDS'},
 @{Field='CapturedUtc';Value='2026-12-11T12:00:00+01:00';Reason='INVALID_UTC'}
 )
 foreach($c in $cases){
  $copy=Copy-Chain $chain
  $copy[1][$c.Field]=$c.Value
  Assert-Chain (Test-SMGOperationalAuditChain -Events $copy) $false $c.Reason
 }
 Assert-Chain (Test-SMGOperationalAuditChain -Events @($chain[0..8]) -ExpectedHeadHash $head -ExpectedCount 10) $false 'CHECKPOINT_MISMATCH'
 Assert-Chain (Test-SMGOperationalAuditChain -Events @($chain[0..8])) $true 'CHAIN_VALID'
 Assert-Chain (Test-SMGOperationalAuditChain -Events $chain -ExpectedCount 10) $false 'INVALID_CHECKPOINT'
 Assert-Chain (Test-SMGOperationalAuditChain -Events @($chain[1..9])) $false 'INVALID_SEQUENCE'
 Write-Host 'PASS Phase05D tampering and checkpoint cases: 14/14'
 Assert-Rejected {Add-Event $chain Cancelled Recorded RUN_CANCELLED} 'CHAIN_NOT_APPENDABLE'
 Assert-Rejected {Add-Event @() Collecting Recorded COLLECTION_STARTED} 'INVALID_TRANSITION'
 Assert-Rejected {Add-Event @($chain[0]) Secret Ready SECRET_READY} 'INVALID_TRANSITION'
 Assert-Rejected {Add-Event @($chain[0]) Identity Accepted IDENTITY_DENIED} 'INVALID_EVENT'
 Assert-Rejected {Add-Event @($chain[0]) Identity Accepted IDENTITY_MATCH -id $chain[0].EventId} 'DUPLICATE_EVENT'
 Write-Host 'PASS Phase05D invalid appends: 5/5'
 if(@(Get-Command -Module OperationalAudit).Count -ne 2){throw 'API mismatch'}
 Write-Host 'PASS Phase05D audit API: 2 exports'
}finally{Remove-Module OperationalAudit -ErrorAction SilentlyContinue}
Write-Host 'PASS Phase05D operational audit (synthetic only); runtime NOT RUN.'
