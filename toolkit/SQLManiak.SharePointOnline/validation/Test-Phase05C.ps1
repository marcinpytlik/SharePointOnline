#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
& (Join-Path $PSScriptRoot 'Test-Phase05B.ps1')
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
Import-Module (Join-Path $root 'governance/SecretPolicy.psm1') -Force
try{
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 function Read-Fixture([string]$name){
  $raw=Get-Content -LiteralPath (Join-Path $root "governance/$name") -Raw
  if((Get-Command ConvertFrom-Json).Parameters.ContainsKey('DateKind')){
   return ,(ConvertFrom-Json -InputObject $raw -AsHashtable -DateKind String -NoEnumerate)
  }
  $parsed=ConvertFrom-Json -InputObject $raw -AsHashtable -NoEnumerate
  $items=if($name -eq 'identity.example.json'){$parsed.Grants}elseif($name -eq 'certificate-observations.example.json'){$parsed}else{@()}
  foreach($item in $items){
   foreach($key in @('ValidFromUtc','ValidUntilUtc','ObservedUtc','NotBeforeUtc','NotAfterUtc')){
    if($item.Contains($key)){
     if($item[$key] -is [datetime]){$item[$key]=$item[$key].ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss'Z'",[cultureinfo]::InvariantCulture)}
     elseif($item[$key] -is [datetimeoffset]){$item[$key]=$item[$key].UtcDateTime.ToString("yyyy-MM-ddTHH:mm:ss'Z'",[cultureinfo]::InvariantCulture)}
    }
   }
  }
  return ,$parsed
 }
 $identity=Read-Fixture 'identity.example.json'
 $now='2026-12-11T12:00:00Z'
 function New-Request([int]$index){
  $g=$identity.Grants[$index]
  @{RunId=[guid]::NewGuid().ToString('D');TenantId=$identity.TenantId;PolicyId=$identity.PolicyId;Revision=$identity.Revision;GrantId=$g.GrantId;IdentityAlias=$g.IdentityAlias;PrincipalId=$g.PrincipalId;ClientId=$g.ClientId;Capability=$g.Capability;Authentication=$g.Authentication;Target=$g.Target;Permissions=@($g.Permissions);Source='Synthetic'}
 }
 function Assert-Result($result,$decision,$reason){
  if($result.SchemaVersion -ne 1 -or $result.Decision -cne $decision -or $result.ReasonCode -cne $reason -or $result.RuntimeEnabled -ne $false -or $result.ExecutionAuthorized -ne $false -or $result.SecretResolved -ne $false -or $result.Source -cne 'Synthetic' -or ($result.PSObject.Properties.Name -join ',') -cne 'SchemaVersion,Decision,ReasonCode,RuntimeEnabled,ExecutionAuthorized,SecretResolved,Source'){throw "Unexpected result: $($result.Decision)/$($result.ReasonCode); expected $decision/$reason"}
 }
 function Invoke-Case($request,$policy,[object[]]$observations){
  Test-SMGSecretReadiness -Configuration $config -IdentityPolicy $identity -Request $request -SecretPolicy $policy -Observations $observations -AsOfUtc $now
 }
 $q=New-Request 0
 $p=Read-Fixture 'secrets.example.json'
 $o=Read-Fixture 'certificate-observations.example.json'
 Assert-Result (Invoke-Case $q $p $o) 'PlanReady' 'SYNTHETIC_CERTIFICATE_READY'
 foreach($i in 1..3){Assert-Result (Invoke-Case (New-Request $i) $p @()) 'NotRequired' 'INTERACTIVE_NO_SECRET'}
 $p.References[0].Backend='VaultCertificate';$o[0].Backend='VaultCertificate'
 Assert-Result (Invoke-Case $q $p $o) 'PlanReady' 'SYNTHETIC_CERTIFICATE_READY'
 Write-Host 'PASS Phase05C synthetic reference plans: 5/5'
 $cases=@(
 @{Field='NotAfterUtc';Value='2027-01-10T12:00:00Z';Decision='Warn';Reason='CERTIFICATE_EXPIRING'},
 @{Field='NotAfterUtc';Value='2027-01-10T12:00:01Z';Decision='PlanReady';Reason='SYNTHETIC_CERTIFICATE_READY'},
 @{Field='NotAfterUtc';Value=$now;Decision='Denied';Reason='CERTIFICATE_OUTSIDE_VALIDITY'},
 @{Field='NotBeforeUtc';Value='2026-12-12T00:00:00Z';Decision='Denied';Reason='CERTIFICATE_OUTSIDE_VALIDITY'},
 @{Field='NotBeforeUtc';Value=$now;Decision='PlanReady';Reason='SYNTHETIC_CERTIFICATE_READY'},
 @{Field='ObservedUtc';Value='2026-12-10T12:00:00Z';Decision='PlanReady';Reason='SYNTHETIC_CERTIFICATE_READY'},
 @{Field='ObservedUtc';Value='2026-12-10T11:59:59Z';Decision='Unknown';Reason='OBSERVATION_STALE'},
 @{Field='ObservedUtc';Value='2026-12-11T12:00:01Z';Decision='Denied';Reason='INVALID_OBSERVATION'},
 @{Field='State';Value='Revoked';Decision='Denied';Reason='CERTIFICATE_UNAVAILABLE'},
 @{Field='State';Value='Missing';Decision='Denied';Reason='CERTIFICATE_UNAVAILABLE'},
 @{Field='State';Value='Denied';Decision='Denied';Reason='CERTIFICATE_UNAVAILABLE'},
 @{Field='State';Value='Unknown';Decision='Unknown';Reason='OBSERVATION_UNKNOWN'},
 @{Field='PrivateKeyUsable';Value=$false;Decision='Denied';Reason='PRIVATE_KEY_UNUSABLE'},
 @{Field='PrivateKeyUsable';Value='true';Decision='Denied';Reason='INVALID_OBSERVATION'},
 @{Field='Source';Value='Live';Decision='Denied';Reason='INVALID_OBSERVATION'},
 @{Field='Version';Value='V0';Decision='Denied';Reason='OBSERVATION_BINDING_MISMATCH'},
 @{Field='Backend';Value='VaultCertificate';Decision='Denied';Reason='OBSERVATION_BINDING_MISMATCH'},
 @{Field='SecretValue';Value='SYNTHETIC';Decision='Denied';Reason='INVALID_FIELDS'}
 )
 foreach($c in $cases){
  $p=Read-Fixture 'secrets.example.json';$o=Read-Fixture 'certificate-observations.example.json';$o[0][$c.Field]=$c.Value
  Assert-Result (Invoke-Case $q $p $o) $c.Decision $c.Reason
 }
 Write-Host 'PASS Phase05C certificate observations: 18/18'
 $p=Read-Fixture 'secrets.example.json';$o=Read-Fixture 'certificate-observations.example.json'
 Assert-Result (Invoke-Case $q $p @()) 'Unknown' 'OBSERVATION_MISSING'
 Assert-Result (Invoke-Case $q $p @($o[0],$o[0])) 'Denied' 'DUPLICATE_OBSERVATION'
 $p.References[0].Version='V2'
 Assert-Result (Invoke-Case $q $p $o) 'Denied' 'OBSERVATION_BINDING_MISMATCH'
 $o[0].Version='V2'
 Assert-Result (Invoke-Case $q $p $o) 'PlanReady' 'SYNTHETIC_CERTIFICATE_READY'
 Write-Host 'PASS Phase05C missing/duplicate evidence and rotation version: 4/4'
 $cases=@(
 @{Field='TenantId';Value='77777777-7777-4777-8777-777777777777';Reason='POLICY_BINDING_MISMATCH'},
 @{Field='Revision';Value=2;Reason='POLICY_BINDING_MISMATCH'},
 @{Field='ExpiryWarningDays';Value=0;Reason='INVALID_POLICY'},
 @{Field='ExpiryWarningDays';Value=91;Reason='INVALID_POLICY'},
 @{Field='Source';Value='Live';Reason='INVALID_POLICY'},
 @{Field='Password';Value='SYNTHETIC';Reason='INVALID_FIELDS'}
 )
 foreach($c in $cases){
  $p=Read-Fixture 'secrets.example.json';$o=Read-Fixture 'certificate-observations.example.json';$p[$c.Field]=$c.Value
  Assert-Result (Invoke-Case $q $p $o) 'Denied' $c.Reason
 }
 Write-Host 'PASS Phase05C negative policies: 6/6'
 $cases=@(
 @{Field='Locator';Value='C:\keys\app.pfx';Reason='INVALID_ALIAS'},
 @{Field='Backend';Value='InlineSecret';Reason='BACKEND_DENIED'},
 @{Field='IdentityAlias';Value='LAB-OTHER';Reason='REFERENCE_BINDING_MISMATCH'},
 @{Field='PrincipalId';Value='77777777-7777-4777-8777-777777777777';Reason='REFERENCE_BINDING_MISMATCH'},
 @{Field='ClientId';Value='77777777-7777-4777-8777-777777777777';Reason='REFERENCE_BINDING_MISMATCH'},
 @{Field='GrantId';Value='G-MISSING';Reason='REFERENCE_BINDING_MISMATCH'},
 @{Field='PrivateKey';Value='SYNTHETIC';Reason='INVALID_FIELDS'}
 )
 foreach($c in $cases){
  $p=Read-Fixture 'secrets.example.json';$o=Read-Fixture 'certificate-observations.example.json';$p.References[0][$c.Field]=$c.Value
  Assert-Result (Invoke-Case $q $p $o) 'Denied' $c.Reason
 }
 $p=Read-Fixture 'secrets.example.json';$p.References=@()
 Assert-Result (Invoke-Case $q $p @()) 'Denied' 'REFERENCE_MISSING'
 $p=Read-Fixture 'secrets.example.json';$p.References=@($p.References[0],$p.References[0])
 Assert-Result (Invoke-Case $q $p @()) 'Denied' 'DUPLICATE_REFERENCE'
 $p=Read-Fixture 'secrets.example.json';$g=$identity.Grants[1]
 foreach($key in @('GrantId','IdentityAlias','PrincipalId','ClientId')){$p.References[0][$key]=$g[$key]}
 Assert-Result (Invoke-Case (New-Request 1) $p @()) 'Denied' 'REFERENCE_NOT_ALLOWED'
 Write-Host 'PASS Phase05C negative references: 10/10'
 $p=Read-Fixture 'secrets.example.json';$o=Read-Fixture 'certificate-observations.example.json';$q=New-Request 0;$q.Source='Live'
 Assert-Result (Invoke-Case $q $p $o) 'Denied' 'IDENTITY_DENIED'
 $q=New-Request 0;$q.Permissions=@('Sites.FullControl.All')
 Assert-Result (Invoke-Case $q $p $o) 'Denied' 'IDENTITY_DENIED'
 Write-Host 'PASS Phase05C identity revalidation: 2/2'
 if(@(Get-Command -Module SQLManiak.SharePointOnline).Count -ne 33 -or @(Get-Command -Module SecretPolicy).Count -ne 1){throw 'API mismatch'}
 Write-Host 'PASS Phase05C API isolation: core 33; secret policy 1'
}finally{
 Remove-Module SecretPolicy -ErrorAction SilentlyContinue
 Remove-Module IdentityPolicy -ErrorAction SilentlyContinue
 Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue
}
Write-Host 'PASS Phase05C secret reference readiness (synthetic only); runtime NOT RUN.'
