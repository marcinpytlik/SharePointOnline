#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
& (Join-Path $PSScriptRoot 'Test-Phase05A.ps1')
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
Import-Module (Join-Path $root 'governance/IdentityPolicy.psm1') -Force
try{
 $config=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json')
 $raw=Get-Content -LiteralPath (Join-Path $root 'governance/identity.example.json') -Raw
 function Get-Policy {
  if((Get-Command ConvertFrom-Json).Parameters.ContainsKey('DateKind')){
   return (ConvertFrom-Json -InputObject $raw -AsHashtable -DateKind String)
  }
  $parsed=ConvertFrom-Json -InputObject $raw -AsHashtable
  # Compatibility with PS7.4 JSON timestamp conversion; synthetic fixture only.
  foreach($grant in $parsed.Grants){
   foreach($key in @('ValidFromUtc','ValidUntilUtc')){
    if($grant[$key] -is [datetime]){$grant[$key]=$grant[$key].ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss'Z'",[cultureinfo]::InvariantCulture)}
    elseif($grant[$key] -is [datetimeoffset]){$grant[$key]=$grant[$key].UtcDateTime.ToString("yyyy-MM-ddTHH:mm:ss'Z'",[cultureinfo]::InvariantCulture)}
   }
  }
  return $parsed
 }
 function New-Request($policy,$index){
  $g=$policy.Grants[$index]
  @{
   RunId=[guid]::NewGuid().ToString('D');TenantId=$policy.TenantId;PolicyId=$policy.PolicyId;Revision=$policy.Revision
   GrantId=$g.GrantId;IdentityAlias=$g.IdentityAlias;PrincipalId=$g.PrincipalId;ClientId=$g.ClientId
   Capability=$g.Capability;Authentication=$g.Authentication;Target=$g.Target;Permissions=@($g.Permissions);Source='Synthetic'
  }
 }
 $now='2026-12-11T12:00:00Z'
 function Assert-Result($result,$decision,$reason){
  if($result.Decision -cne $decision -or $result.ReasonCode -cne $reason -or $result.RuntimeEnabled -ne $false -or $result.ExecutionAuthorized -ne $false -or $result.Source -cne 'Synthetic' -or ($result.PSObject.Properties.Name -join ',') -cne 'SchemaVersion,Decision,ReasonCode,RuntimeEnabled,ExecutionAuthorized,Source'){throw "Unexpected admission result: $($result.Decision)/$($result.ReasonCode); expected $decision/$reason"}
 }
 $policy=Get-Policy
 for($i=0;$i -lt 4;$i++){
  $q=New-Request $policy $i
  Assert-Result (Test-SMGIdentityAdmission -Configuration $config -Policy $policy -Request $q -AsOfUtc $now) 'PlanAccepted' 'SYNTHETIC_PLAN_MATCH'
 }
 Write-Host 'PASS Phase05B synthetic capability plans: 4/4; execution not authorized'
 $cases=@(
 @{Name='ForeignTenant';Field='TenantId';Value='77777777-7777-4777-8777-777777777777';Reason='TENANT_MISMATCH'},
 @{Name='Revision';Field='Revision';Value=2;Reason='POLICY_MISMATCH'},
 @{Name='UnknownGrant';Field='GrantId';Value='G-MISSING';Reason='GRANT_NOT_FOUND'},
 @{Name='Principal';Field='PrincipalId';Value='77777777-7777-4777-8777-777777777777';Reason='GRANT_BINDING_MISMATCH'},
 @{Name='Identity';Field='IdentityAlias';Value='LAB-OTHER';Reason='GRANT_BINDING_MISMATCH'},
 @{Name='Client';Field='ClientId';Value='77777777-7777-4777-8777-777777777777';Reason='GRANT_BINDING_MISMATCH'},
 @{Name='Target';Field='Target';Value=$config.ApprovedSites[1];Reason='GRANT_BINDING_MISMATCH'},
 @{Name='Auth';Field='Authentication';Value='ClientSecret';Reason='GRANT_BINDING_MISMATCH'},
 @{Name='Permission';Field='Permissions';Value=@('PnP.SiteMetadata.Read','Sites.FullControl.All');Reason='PERMISSIONS_MISMATCH'},
 @{Name='Live';Field='Source';Value='Live';Reason='LIVE_SOURCE_DENIED'},
 @{Name='InlineSecret';Field='Secret';Value='SYNTHETIC';Reason='INVALID_FIELDS'},
 @{Name='EmptyRun';Field='RunId';Value=[guid]::Empty.ToString('D');Reason='INVALID_GUID'}
 )
 foreach($c in $cases){
  $policy=Get-Policy;$q=New-Request $policy 2;$q[$c.Field]=$c.Value
  Assert-Result (Test-SMGIdentityAdmission -Configuration $config -Policy $policy -Request $q -AsOfUtc $now) 'Denied' $c.Reason
 }
 Write-Host 'PASS Phase05B negative requests: 12/12'
 $cases=@(
 @{Index=0;Field='TenantWideApproved';Value=$false;Reason='TENANT_SCOPE_DENIED'},
 @{Index=2;Field='Target';Value='https://other.sharepoint.com/sites/LAB55238-IT';Reason='SITE_SCOPE_DENIED'},
 @{Index=2;Field='Authentication';Value='ClientSecret';Reason='AUTH_MODE_DENIED'},
 @{Index=3;Field='Authentication';Value='ApplicationCertificate';Reason='AUTH_MODE_DENIED'},
 @{Index=2;Field='Capability';Value='PnP.SiteMetadata.Write';Reason='UNKNOWN_CAPABILITY'},
 @{Index=2;Field='Permissions';Value=@('Sites.FullControl.All');Reason='PERMISSIONS_MISMATCH'},
 @{Index=2;Field='IdentityAlias';Value='LAB-GRAPH';Reason='DUPLICATE_GRANT'},
 @{Index=2;Field='PrincipalId';Value='33333333-3333-4333-8333-333333333333';Reason='DUPLICATE_GRANT'},
 @{Index=2;Field='ClientId';Value='77777777-7777-4777-8777-777777777777';Reason='CLIENT_MISMATCH'},
 @{Index=2;Field='ValidUntilUtc';Value='2026-12-10T00:00:00Z';Reason='INVALID_APPROVAL_WINDOW'}
 )
 foreach($c in $cases){
  $policy=Get-Policy;$q=New-Request $policy 2;$policy.Grants[$c.Index][$c.Field]=$c.Value
  Assert-Result (Test-SMGIdentityAdmission -Configuration $config -Policy $policy -Request $q -AsOfUtc $now) 'Denied' $c.Reason
 }
 Write-Host 'PASS Phase05B negative grants: 10/10'
 $policy=Get-Policy;$q=New-Request $policy 2
 foreach($time in @('2026-12-10T23:59:59Z','2026-12-12T00:00:00Z')){
  Assert-Result (Test-SMGIdentityAdmission -Configuration $config -Policy $policy -Request $q -AsOfUtc $time) 'Denied' 'APPROVAL_EXPIRED_OR_NOT_YET_VALID'
 }
 Assert-Result (Test-SMGIdentityAdmission -Configuration $config -Policy $policy -Request $q -AsOfUtc '2026-12-11T00:00:00Z') 'PlanAccepted' 'SYNTHETIC_PLAN_MATCH'
 Assert-Result (Test-SMGIdentityAdmission -Configuration $config -Policy $policy -Request $q -AsOfUtc '2026-12-11T12:00:00+01:00') 'Denied' 'INVALID_UTC'
 Write-Host 'PASS Phase05B UTC boundaries: 4/4'
 $bad=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json');$bad.Environment='Production'
 Assert-Result (Test-SMGIdentityAdmission -Configuration $bad -Policy $policy -Request $q -AsOfUtc $now) 'Denied' 'INVALID_CONFIGURATION'
 $bad=Import-SMConfiguration -Path (Join-Path $root 'config/lab.example.json');$bad.ApprovedSites=@($config.ApprovedSites[0],$config.ApprovedSites[0])
 Assert-Result (Test-SMGIdentityAdmission -Configuration $bad -Policy $policy -Request $q -AsOfUtc $now) 'Denied' 'INVALID_CONFIGURATION'
 Write-Host 'PASS Phase05B negative configurations: 2/2'
 if(@(Get-Command -Module SQLManiak.SharePointOnline).Count -ne 33 -or @(Get-Command -Module IdentityPolicy).Count -ne 1){throw 'API mismatch'}
 Write-Host 'PASS Phase05B API isolation: core 33; governance 1'
}finally{
 Remove-Module IdentityPolicy -ErrorAction SilentlyContinue
 Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue
}
Write-Host 'PASS Phase05B identity admission (synthetic only); runtime NOT RUN.'
