#Requires -Version 7.4
Set-StrictMode -Version Latest
# Separate offline governance module; no provider imports or authentication.
function Assert-SMGFields($Object,[string[]]$Names){
 if($Object -isnot [System.Collections.IDictionary] -or $Object.Count -ne $Names.Count){throw 'INVALID_FIELDS'}
 foreach($name in $Names){if(@($Object.Keys) -cnotcontains $name){throw 'INVALID_FIELDS'}}
}
function Assert-SMGGuid($Value){
 $g=[guid]::Empty
 if($Value -isnot [string] -or -not [guid]::TryParseExact($Value,'D',[ref]$g) -or $g -eq [guid]::Empty){throw 'INVALID_GUID'}
}
function Assert-SMGAlias($Value){
 if($Value -isnot [string] -or $Value -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,39}$'){throw 'INVALID_ALIAS'}
}
function Assert-SMGUtc($Value){
 $parsed=[datetimeoffset]::MinValue
 if($Value -isnot [string] -or $Value -cnotmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$' -or -not [datetimeoffset]::TryParseExact($Value,'yyyy-MM-ddTHH:mm:ssZ',[cultureinfo]::InvariantCulture,[Globalization.DateTimeStyles]::AssumeUniversal,[ref]$parsed)){throw 'INVALID_UTC'}
 return $parsed
}
# Fixed internal capability allowlist; symbolic capabilities are not cloud permission claims.
$script:Rules=@{
 'Graph.ServiceHealth.Read'=@{Provider='Graph';Scope='Tenant';Modes=@('DelegatedInteractive','ApplicationCertificate');Permissions=@('Graph.ServiceHealth.Read.All')}
 'SPO.SiteInventory.Read'=@{Provider='SPO';Scope='Tenant';Modes=@('DelegatedInteractive');Permissions=@('SPO.AdminInventory.Read')}
 'PnP.SiteMetadata.Read'=@{Provider='PnP';Scope='Site';Modes=@('DelegatedInteractive','ApplicationCertificate');Permissions=@('PnP.SiteMetadata.Read')}
 'EXO.Audit.Read'=@{Provider='EXO';Scope='Tenant';Modes=@('DelegatedInteractive');Permissions=@('EXO.ViewOnlyAuditLogs')}
}
function Test-SMGIdentityAdmission {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,
 [Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
 [Parameter(Mandatory)][System.Collections.IDictionary]$Request,
 [Parameter(Mandatory)][string]$AsOfUtc
 )
 $decision='Denied';$reason='INVALID_INPUT'
 try{
  $now=Assert-SMGUtc $AsOfUtc
  # Mirror Phase04 configuration guard without importing providers or modifying core module.
  Assert-SMGFields $Configuration @('SchemaVersion','TenantId','TenantName','ClientId','Environment','ApprovedSites')
  if($Configuration.SchemaVersion -isnot [int] -and $Configuration.SchemaVersion -isnot [long]){throw 'INVALID_CONFIGURATION'}
  if($Configuration.SchemaVersion -ne 1 -or $Configuration.Environment -isnot [string] -or $Configuration.Environment -cne 'Lab' -or $Configuration.TenantName -isnot [string] -or $Configuration.TenantName -cnotmatch '^[a-z0-9][a-z0-9-]{0,61}[a-z0-9]$'){throw 'INVALID_CONFIGURATION'}
  Assert-SMGGuid $Configuration.TenantId;Assert-SMGGuid $Configuration.ClientId
  if($Configuration.ApprovedSites -isnot [array] -or $Configuration.ApprovedSites.Count -lt 1 -or $Configuration.ApprovedSites.Count -gt 100){throw 'INVALID_CONFIGURATION'}
  $seen=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $pattern='^https://'+[regex]::Escape($Configuration.TenantName+'.sharepoint.com')+'/sites/LAB55238-[A-Za-z0-9-]+$'
  foreach($site in $Configuration.ApprovedSites){if($site -isnot [string] -or $site -cnotmatch $pattern -or -not $seen.Add($site)){throw 'INVALID_CONFIGURATION'}}
  Assert-SMGFields $Policy @('SchemaVersion','Environment','TenantId','PolicyId','Revision','Source','Grants')
  if(($Policy.SchemaVersion -isnot [int] -and $Policy.SchemaVersion -isnot [long]) -or $Policy.SchemaVersion -ne 1 -or $Policy.Environment -isnot [string] -or $Policy.Environment -cne 'Lab' -or $Policy.Source -isnot [string] -or $Policy.Source -cne 'Synthetic'){throw 'INVALID_POLICY'}
  Assert-SMGGuid $Policy.TenantId;Assert-SMGAlias $Policy.PolicyId
  if(($Policy.Revision -isnot [int] -and $Policy.Revision -isnot [long]) -or $Policy.Revision -lt 1){throw 'INVALID_POLICY'}
  if($Policy.TenantId -cne $Configuration.TenantId){throw 'TENANT_MISMATCH'}
  if($Policy.Grants -isnot [array] -or $Policy.Grants.Count -lt 1 -or $Policy.Grants.Count -gt 100){throw 'INVALID_POLICY'}
  $grantIds=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $identities=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $principals=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  foreach($g in $Policy.Grants){
   Assert-SMGFields $g @('GrantId','IdentityAlias','PrincipalId','ClientId','Capability','Authentication','Target','Permissions','TenantWideApproved','ValidFromUtc','ValidUntilUtc')
   Assert-SMGAlias $g.GrantId;Assert-SMGAlias $g.IdentityAlias;Assert-SMGGuid $g.PrincipalId;Assert-SMGGuid $g.ClientId
   if(-not $grantIds.Add($g.GrantId) -or -not $identities.Add($g.IdentityAlias) -or -not $principals.Add($g.PrincipalId)){throw 'DUPLICATE_GRANT'}
   if($g.Capability -isnot [string] -or @($script:Rules.Keys) -cnotcontains $g.Capability){throw 'UNKNOWN_CAPABILITY'}
   $rule=$script:Rules[$g.Capability]
   if($g.Authentication -isnot [string] -or $rule.Modes -cnotcontains $g.Authentication){throw 'AUTH_MODE_DENIED'}
   if($g.ClientId -cne $Configuration.ClientId){throw 'CLIENT_MISMATCH'}
   if($g.Permissions -isnot [array] -or $g.Permissions.Count -ne $rule.Permissions.Count -or @($g.Permissions | Where-Object {$_ -isnot [string]}).Count -ne 0 -or ($g.Permissions -join ',') -cne ($rule.Permissions -join ',')){throw 'PERMISSIONS_MISMATCH'}
   if($g.TenantWideApproved -isnot [bool] -or $g.Target -isnot [string]){throw 'INVALID_POLICY'}
   if($rule.Scope -eq 'Tenant'){
    if(-not $g.TenantWideApproved -or $g.Target -cne $Configuration.TenantId){throw 'TENANT_SCOPE_DENIED'}
   }else{
    if($g.TenantWideApproved -or $Configuration.ApprovedSites -cnotcontains $g.Target){throw 'SITE_SCOPE_DENIED'}
   }
   $from=Assert-SMGUtc $g.ValidFromUtc;$until=Assert-SMGUtc $g.ValidUntilUtc
   if($from -ge $until){throw 'INVALID_APPROVAL_WINDOW'}
  }
  Assert-SMGFields $Request @('RunId','TenantId','PolicyId','Revision','GrantId','IdentityAlias','PrincipalId','ClientId','Capability','Authentication','Target','Permissions','Source')
  Assert-SMGGuid $Request.RunId;Assert-SMGGuid $Request.TenantId;Assert-SMGGuid $Request.PrincipalId;Assert-SMGGuid $Request.ClientId
  Assert-SMGAlias $Request.GrantId;Assert-SMGAlias $Request.PolicyId
  if($Request.Source -isnot [string] -or $Request.Source -cne 'Synthetic'){throw 'LIVE_SOURCE_DENIED'}
  if($Request.TenantId -cne $Configuration.TenantId){throw 'TENANT_MISMATCH'}
  if($Request.PolicyId -cne $Policy.PolicyId -or $Request.Revision -ne $Policy.Revision -or ($Request.Revision -isnot [int] -and $Request.Revision -isnot [long])){throw 'POLICY_MISMATCH'}
  $matches=@($Policy.Grants|Where-Object {$_.GrantId -ceq $Request.GrantId})
  if($matches.Count -ne 1){throw 'GRANT_NOT_FOUND'}
  $grant=$matches[0]
  foreach($key in @('IdentityAlias','PrincipalId','ClientId','Capability','Authentication','Target')){
   if($Request[$key] -isnot [string] -or $Request[$key] -cne $grant[$key]){throw 'GRANT_BINDING_MISMATCH'}
  }
  if($Request.Permissions -isnot [array] -or $Request.Permissions.Count -ne $grant.Permissions.Count -or @($Request.Permissions | Where-Object {$_ -isnot [string]}).Count -ne 0 -or ($Request.Permissions -join ',') -cne ($grant.Permissions -join ',')){throw 'PERMISSIONS_MISMATCH'}
  if($now -lt (Assert-SMGUtc $grant.ValidFromUtc) -or $now -ge (Assert-SMGUtc $grant.ValidUntilUtc)){throw 'APPROVAL_EXPIRED_OR_NOT_YET_VALID'}
  $decision='PlanAccepted';$reason='SYNTHETIC_PLAN_MATCH'
 }catch{
  # Never export arbitrary exception text or caller identifiers.
  $safe=@('INVALID_FIELDS','INVALID_GUID','INVALID_ALIAS','INVALID_UTC','INVALID_CONFIGURATION','INVALID_POLICY','TENANT_MISMATCH','DUPLICATE_GRANT','UNKNOWN_CAPABILITY','AUTH_MODE_DENIED','CLIENT_MISMATCH','PERMISSIONS_MISMATCH','TENANT_SCOPE_DENIED','SITE_SCOPE_DENIED','INVALID_APPROVAL_WINDOW','LIVE_SOURCE_DENIED','POLICY_MISMATCH','GRANT_NOT_FOUND','GRANT_BINDING_MISMATCH','APPROVAL_EXPIRED_OR_NOT_YET_VALID')
  if($safe -ccontains $_.Exception.Message){$reason=$_.Exception.Message}
 }
 [pscustomobject][ordered]@{SchemaVersion=1;Decision=$decision;ReasonCode=$reason;RuntimeEnabled=$false;ExecutionAuthorized=$false;Source='Synthetic'}
}
Export-ModuleMember -Function Test-SMGIdentityAdmission
