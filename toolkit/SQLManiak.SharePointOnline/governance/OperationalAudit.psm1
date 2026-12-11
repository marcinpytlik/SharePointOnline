#Requires -Version 7.4
Set-StrictMode -Version Latest
# Synthetic operational audit; no persistence, network, or authorization.
$script:Genesis='0'*64
$script:Fields=@('SchemaVersion','Source','EventId','RunId','Sequence','CapturedUtc','EventType','Outcome','ReasonCode','PreviousHash','EventHash')
$script:Rules=@{
 Requested=@{Outcome='Recorded';Reasons=@('REQUEST_RECEIVED')}
 Identity=@{Outcome=@('Accepted','Denied');Reasons=@('IDENTITY_MATCH','IDENTITY_DENIED')}
 Secret=@{Outcome=@('Ready','Warn','Unknown','Denied','NotRequired');Reasons=@('SECRET_READY','SECRET_EXPIRING','SECRET_UNKNOWN','SECRET_DENIED','SECRET_NOT_REQUIRED')}
 Admitted=@{Outcome='Recorded';Reasons=@('SYNTHETIC_ADMISSION')}
 Collecting=@{Outcome='Recorded';Reasons=@('COLLECTION_STARTED')}
 Analyzing=@{Outcome='Recorded';Reasons=@('ANALYSIS_STARTED')}
 Reporting=@{Outcome='Recorded';Reasons=@('REPORT_STARTED')}
 Persisting=@{Outcome='Recorded';Reasons=@('PERSISTENCE_STARTED')}
 Evaluating=@{Outcome='Recorded';Reasons=@('EVALUATION_STARTED')}
 Completed=@{Outcome='Recorded';Reasons=@('RUN_COMPLETED')}
 Blocked=@{Outcome='Recorded';Reasons=@('ADMISSION_BLOCKED')}
 Failed=@{Outcome='Recorded';Reasons=@('OPERATION_FAILED')}
 Cancelled=@{Outcome='Recorded';Reasons=@('RUN_CANCELLED')}
 Partial=@{Outcome='Recorded';Reasons=@('EVIDENCE_PARTIAL')}
}
$script:Pairs=@{Accepted='IDENTITY_MATCH';Denied='IDENTITY_DENIED';Ready='SECRET_READY';Warn='SECRET_EXPIRING';Unknown='SECRET_UNKNOWN';NotRequired='SECRET_NOT_REQUIRED'}
function Assert-SMAEvent($e){
 if($e -isnot [System.Collections.IDictionary] -or $e.Count -ne $script:Fields.Count){throw 'INVALID_FIELDS'}
 foreach($k in $script:Fields){if(@($e.Keys) -cnotcontains $k){throw 'INVALID_FIELDS'}}
 if(($e.SchemaVersion -isnot [int] -and $e.SchemaVersion -isnot [long]) -or $e.SchemaVersion -ne 1 -or $e.Source -isnot [string] -or $e.Source -cne 'Synthetic'){throw 'INVALID_SCHEMA'}
 foreach($k in @('EventId','RunId')){
  $g=[guid]::Empty
  if($e[$k] -isnot [string] -or -not [guid]::TryParseExact($e[$k],'D',[ref]$g) -or $g -eq [guid]::Empty -or $e[$k] -cne $g.ToString('D')){throw 'INVALID_ID'}
 }
 if(($e.Sequence -isnot [int] -and $e.Sequence -isnot [long]) -or $e.Sequence -lt 1 -or $e.Sequence -gt 10000){throw 'INVALID_SEQUENCE'}
 $t=[datetimeoffset]::MinValue
 if($e.CapturedUtc -isnot [string] -or $e.CapturedUtc -cnotmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$' -or -not [datetimeoffset]::TryParseExact($e.CapturedUtc,"yyyy-MM-dd'T'HH:mm:ss'Z'",[cultureinfo]::InvariantCulture,([Globalization.DateTimeStyles]::AssumeUniversal -bor [Globalization.DateTimeStyles]::AdjustToUniversal),[ref]$t)){throw 'INVALID_UTC'}
 foreach($k in @('EventType','Outcome','ReasonCode')){if($e[$k] -isnot [string]){throw 'INVALID_EVENT'}}
 if(@($script:Rules.Keys) -cnotcontains $e.EventType){throw 'INVALID_EVENT'}
 $rule=$script:Rules[$e.EventType]
 if($rule.Outcome -cnotcontains $e.Outcome -or $rule.Reasons -cnotcontains $e.ReasonCode){throw 'INVALID_EVENT'}
 if($e.EventType -ceq 'Identity' -and $script:Pairs[$e.Outcome] -cne $e.ReasonCode){throw 'INVALID_EVENT'}
 if($e.EventType -ceq 'Secret'){
  $expected=if($e.Outcome -ceq 'Denied'){'SECRET_DENIED'}else{$script:Pairs[$e.Outcome]}
  if($e.ReasonCode -cne $expected){throw 'INVALID_EVENT'}
 }
 foreach($k in @('PreviousHash','EventHash')){if($e[$k] -isnot [string] -or $e[$k] -cnotmatch '^[0-9A-F]{64}$'){throw 'INVALID_HASH'}}
}
function Get-SMAHash($e){
 # Fixed field order, UTF8, LF delimiter, invariant integer representation.
 $parts=foreach($k in $script:Fields){if($k -ne 'EventHash'){if($k -in @('SchemaVersion','Sequence')){$e[$k].ToString([cultureinfo]::InvariantCulture)}else{$e[$k]}}}
 [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes(($parts -join "`n"))))
}
function Get-SMATransition($previous,$e){
 if($null -eq $previous){return ($e.EventType -ceq 'Requested')}
 if($previous.EventType -cin @('Completed','Blocked','Failed','Cancelled','Partial')){return $false}
 if($e.EventType -ceq 'Cancelled'){return $true}
 if($previous.EventType -ceq 'Identity' -and $previous.Outcome -ceq 'Denied'){return ($e.EventType -ceq 'Blocked')}
 if($previous.EventType -ceq 'Secret' -and $previous.Outcome -cin @('Denied','Unknown')){return ($e.EventType -ceq 'Blocked')}
 if($e.EventType -ceq 'Failed'){return $true}
 if($e.EventType -ceq 'Partial'){return ($previous.EventType -cin @('Collecting','Analyzing','Reporting','Persisting','Evaluating'))}
 $next=@{Requested='Identity';Identity='Secret';Secret='Admitted';Admitted='Collecting';Collecting='Analyzing';Analyzing='Reporting';Reporting='Persisting';Persisting='Evaluating';Evaluating='Completed'}
 return ($e.EventType -ceq $next[$previous.EventType])
}
function Test-SMGOperationalAuditChain {
 [CmdletBinding()]
 param([Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Events,[string]$ExpectedHeadHash,[int]$ExpectedCount=-1)
 $reason='INVALID_INPUT';$valid=$false;$terminal=$false;$head=$script:Genesis;$count=0;$previous=$null
 try{
  if($Events.Count -gt 10000){throw 'LIMIT_EXCEEDED'}
  if($PSBoundParameters.ContainsKey('ExpectedHeadHash') -xor $PSBoundParameters.ContainsKey('ExpectedCount')){throw 'INVALID_CHECKPOINT'}
  if($PSBoundParameters.ContainsKey('ExpectedHeadHash') -and ($ExpectedHeadHash -cnotmatch '^[0-9A-F]{64}$' -or $ExpectedCount -lt 0 -or $ExpectedCount -gt 10000)){throw 'INVALID_CHECKPOINT'}
  $ids=[Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
  foreach($e in $Events){
   Assert-SMAEvent $e
   if($e.Sequence -ne ($count+1)){throw 'INVALID_SEQUENCE'}
   if(-not $ids.Add($e.EventId)){throw 'DUPLICATE_EVENT'}
   if($null -ne $previous -and ($e.RunId -cne $previous.RunId -or [string]::CompareOrdinal($e.CapturedUtc,$previous.CapturedUtc) -lt 0)){throw 'RUN_OR_TIME_MISMATCH'}
   if($e.PreviousHash -cne $head -or $e.EventHash -cne (Get-SMAHash $e)){throw 'HASH_MISMATCH'}
   if(-not (Get-SMATransition $previous $e)){throw 'INVALID_TRANSITION'}
   $head=$e.EventHash;$count++;$previous=$e
  }
  if($PSBoundParameters.ContainsKey('ExpectedHeadHash') -and ($head -cne $ExpectedHeadHash -or $count -ne $ExpectedCount)){throw 'CHECKPOINT_MISMATCH'}
  $valid=$true;$reason='CHAIN_VALID'
  $terminal=($null -ne $previous -and $previous.EventType -cin @('Completed','Blocked','Failed','Cancelled','Partial'))
 }catch{
  $safe=@('INVALID_FIELDS','INVALID_SCHEMA','INVALID_ID','INVALID_SEQUENCE','INVALID_UTC','INVALID_EVENT','INVALID_HASH','LIMIT_EXCEEDED','INVALID_CHECKPOINT','DUPLICATE_EVENT','RUN_OR_TIME_MISMATCH','HASH_MISMATCH','INVALID_TRANSITION','CHECKPOINT_MISMATCH')
  if($safe -ccontains $_.Exception.Message){$reason=$_.Exception.Message}
 }
 [pscustomobject][ordered]@{SchemaVersion=1;Valid=$valid;ReasonCode=$reason;Count=$count;HeadHash=$head;Terminal=$terminal;Source='Synthetic';RuntimeEnabled=$false;ExecutionAuthorized=$false}
}
function New-SMGOperationalAuditEvent {
 [CmdletBinding()]
 param([Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Events,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][guid]$EventId,[Parameter(Mandatory)][string]$CapturedUtc,[Parameter(Mandatory)][string]$EventType,[Parameter(Mandatory)][string]$Outcome,[Parameter(Mandatory)][string]$ReasonCode)
 $check=Test-SMGOperationalAuditChain -Events $Events
 if(-not $check.Valid -or $check.Terminal){throw 'CHAIN_NOT_APPENDABLE'}
 $e=[ordered]@{SchemaVersion=1;Source='Synthetic';EventId=$EventId.ToString('D');RunId=$RunId.ToString('D');Sequence=$check.Count+1;CapturedUtc=$CapturedUtc;EventType=$EventType;Outcome=$Outcome;ReasonCode=$ReasonCode;PreviousHash=$check.HeadHash;EventHash=$script:Genesis}
 Assert-SMAEvent $e
 $e.EventHash=Get-SMAHash $e
 $next=Test-SMGOperationalAuditChain -Events @($Events+@($e))
 if(-not $next.Valid){throw $next.ReasonCode}
 return $e
}
Export-ModuleMember -Function New-SMGOperationalAuditEvent,Test-SMGOperationalAuditChain
