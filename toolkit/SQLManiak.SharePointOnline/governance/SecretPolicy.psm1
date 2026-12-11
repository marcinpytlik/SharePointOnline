#Requires -Version 7.4
Set-StrictMode -Version Latest
# Offline broker: never loads a private key, opens a vault or returns a credential.
function Assert-SMSFields($Object,[string[]]$Names){
 if($Object -isnot [System.Collections.IDictionary] -or $Object.Count -ne $Names.Count){throw 'INVALID_FIELDS'}
 foreach($name in $Names){if(@($Object.Keys) -cnotcontains $name){throw 'INVALID_FIELDS'}}
}
function Assert-SMSAlias($Value){
 if($Value -isnot [string] -or $Value -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,39}$'){throw 'INVALID_ALIAS'}
}
function Read-SMSUtc($Value){
 $parsed=[datetimeoffset]::MinValue
 if($Value -isnot [string] -or $Value -cnotmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$' -or -not [datetimeoffset]::TryParseExact($Value,"yyyy-MM-dd'T'HH:mm:ss'Z'",[cultureinfo]::InvariantCulture,([Globalization.DateTimeStyles]::AssumeUniversal -bor [Globalization.DateTimeStyles]::AdjustToUniversal),[ref]$parsed)){throw 'INVALID_UTC'}
 return $parsed
}
function Test-SMGSecretReadiness {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,
 [Parameter(Mandatory)][System.Collections.IDictionary]$IdentityPolicy,
 [Parameter(Mandatory)][System.Collections.IDictionary]$Request,
 [Parameter(Mandatory)][System.Collections.IDictionary]$SecretPolicy,
 [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Observations,
 [Parameter(Mandatory)][string]$AsOfUtc
 )
 $decision='Denied';$reason='INVALID_INPUT'
 try{
  $now=Read-SMSUtc $AsOfUtc
  # Recompute admission for the actual request; do not trust a caller-provided result object.
  $identity=Import-Module (Join-Path $PSScriptRoot 'IdentityPolicy.psm1') -Scope Local -PassThru -ErrorAction Stop
  $admission=& ($identity.ExportedCommands['Test-SMGIdentityAdmission']) -Configuration $Configuration -Policy $IdentityPolicy -Request $Request -AsOfUtc $AsOfUtc
  if($admission.Decision -cne 'PlanAccepted' -or $admission.ExecutionAuthorized -ne $false -or $admission.RuntimeEnabled -ne $false){throw 'IDENTITY_DENIED'}
  Assert-SMSFields $SecretPolicy @('SchemaVersion','Source','TenantId','PolicyId','Revision','ExpiryWarningDays','References')
  if(($SecretPolicy.SchemaVersion -isnot [int] -and $SecretPolicy.SchemaVersion -isnot [long]) -or $SecretPolicy.SchemaVersion -ne 1 -or $SecretPolicy.Source -isnot [string] -or $SecretPolicy.Source -cne 'Synthetic'){throw 'INVALID_POLICY'}
  if($SecretPolicy.TenantId -isnot [string] -or $SecretPolicy.TenantId -cne $Request.TenantId -or $SecretPolicy.PolicyId -isnot [string] -or $SecretPolicy.PolicyId -cne $Request.PolicyId -or ($SecretPolicy.Revision -isnot [int] -and $SecretPolicy.Revision -isnot [long]) -or $SecretPolicy.Revision -ne $Request.Revision){throw 'POLICY_BINDING_MISMATCH'}
  $warn=$SecretPolicy.ExpiryWarningDays
  if(($warn -isnot [int] -and $warn -isnot [long]) -or $warn -lt 1 -or $warn -gt 90){throw 'INVALID_POLICY'}
  if($SecretPolicy.References -isnot [array] -or $SecretPolicy.References.Count -gt 100){throw 'INVALID_POLICY'}
  $ids=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $bindings=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $locators=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $selected=$null
  foreach($ref in $SecretPolicy.References){
   Assert-SMSFields $ref @('ReferenceId','GrantId','IdentityAlias','PrincipalId','ClientId','Backend','Locator','Version')
   foreach($key in @('ReferenceId','GrantId','IdentityAlias','Version')){Assert-SMSAlias $ref[$key]}
   if(-not $ids.Add($ref.ReferenceId) -or -not $bindings.Add($ref.GrantId)){throw 'DUPLICATE_REFERENCE'}
   $grants=@($IdentityPolicy.Grants|Where-Object {$_.GrantId -ceq $ref.GrantId})
   if($grants.Count -ne 1){throw 'REFERENCE_BINDING_MISMATCH'}
   $g=$grants[0]
   foreach($key in @('IdentityAlias','PrincipalId','ClientId')){if($ref[$key] -isnot [string] -or $ref[$key] -cne $g[$key]){throw 'REFERENCE_BINDING_MISMATCH'}}
   if($g.Authentication -cne 'ApplicationCertificate'){throw 'REFERENCE_NOT_ALLOWED'}
   if($ref.Backend -isnot [string] -or $ref.Backend -cnotin @('CertificateStore','VaultCertificate') -or $ref.Locator -isnot [string]){throw 'BACKEND_DENIED'}
   # Locators are symbolic handles, never paths, URLs, thumbprints or secret values.
   Assert-SMSAlias $ref.Locator
   if(-not $locators.Add($ref.Backend+'/'+$ref.Locator)){throw 'DUPLICATE_REFERENCE'}
   if($ref.GrantId -ceq $Request.GrantId){$selected=$ref}
  }
  $obsIds=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $observed=$null
  if($Observations.Count -gt 100){throw 'INVALID_OBSERVATION'}
  foreach($o in $Observations){
   Assert-SMSFields $o @('ReferenceId','Version','Backend','Source','State','PrivateKeyUsable','ObservedUtc','NotBeforeUtc','NotAfterUtc')
   Assert-SMSAlias $o.ReferenceId;Assert-SMSAlias $o.Version
   if(-not $obsIds.Add($o.ReferenceId)){throw 'DUPLICATE_OBSERVATION'}
   $refs=@($SecretPolicy.References|Where-Object {$_.ReferenceId -ceq $o.ReferenceId})
   if($refs.Count -ne 1 -or $o.Version -cne $refs[0].Version -or $o.Backend -cne $refs[0].Backend -or $o.Version -isnot [string] -or $o.Backend -isnot [string]){throw 'OBSERVATION_BINDING_MISMATCH'}
   if($o.Source -isnot [string] -or $o.Source -cne 'Synthetic' -or $o.State -isnot [string] -or $o.State -cnotin @('Available','Missing','Denied','Revoked','Unknown') -or $o.PrivateKeyUsable -isnot [bool]){throw 'INVALID_OBSERVATION'}
   $seen=Read-SMSUtc $o.ObservedUtc
   $start=Read-SMSUtc $o.NotBeforeUtc;$end=Read-SMSUtc $o.NotAfterUtc
   if($start -ge $end -or $seen -gt $now){throw 'INVALID_OBSERVATION'}
   if($null -ne $selected -and $o.ReferenceId -ceq $selected.ReferenceId){$observed=$o}
  }
  if($Request.Authentication -ceq 'DelegatedInteractive'){
   $decision='NotRequired';$reason='INTERACTIVE_NO_SECRET'
  }elseif($null -eq $selected){throw 'REFERENCE_MISSING'}
  elseif($null -eq $observed){$decision='Unknown';$reason='OBSERVATION_MISSING'}
  elseif(($now-(Read-SMSUtc $observed.ObservedUtc)).TotalHours -gt 24){$decision='Unknown';$reason='OBSERVATION_STALE'}
  elseif($observed.State -ceq 'Unknown'){$decision='Unknown';$reason='OBSERVATION_UNKNOWN'}
  elseif($observed.State -cne 'Available'){throw 'CERTIFICATE_UNAVAILABLE'}
  elseif(-not $observed.PrivateKeyUsable){throw 'PRIVATE_KEY_UNUSABLE'}
  elseif($now -lt (Read-SMSUtc $observed.NotBeforeUtc) -or $now -ge (Read-SMSUtc $observed.NotAfterUtc)){throw 'CERTIFICATE_OUTSIDE_VALIDITY'}
  elseif(((Read-SMSUtc $observed.NotAfterUtc)-$now).TotalDays -le $warn){$decision='Warn';$reason='CERTIFICATE_EXPIRING'}
  else{$decision='PlanReady';$reason='SYNTHETIC_CERTIFICATE_READY'}
 }catch{
  $safe=@('INVALID_FIELDS','INVALID_ALIAS','INVALID_UTC','IDENTITY_DENIED','INVALID_POLICY','POLICY_BINDING_MISMATCH','DUPLICATE_REFERENCE','REFERENCE_BINDING_MISMATCH','REFERENCE_NOT_ALLOWED','BACKEND_DENIED','INVALID_OBSERVATION','DUPLICATE_OBSERVATION','OBSERVATION_BINDING_MISMATCH','REFERENCE_MISSING','CERTIFICATE_UNAVAILABLE','PRIVATE_KEY_UNUSABLE','CERTIFICATE_OUTSIDE_VALIDITY')
  if($safe -ccontains $_.Exception.Message){$reason=$_.Exception.Message}
 }
 [pscustomobject][ordered]@{SchemaVersion=1;Decision=$decision;ReasonCode=$reason;RuntimeEnabled=$false;ExecutionAuthorized=$false;SecretResolved=$false;Source='Synthetic'}
}
Export-ModuleMember -Function Test-SMGSecretReadiness
