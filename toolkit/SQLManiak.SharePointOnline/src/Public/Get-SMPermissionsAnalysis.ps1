function Get-SMPermissionsAnalysis {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations)
 Assert-SMConfiguration -Config $Configuration
 if($RunId -eq [guid]::Empty){throw 'RunId must not be empty.'}
 if($Observations.Count -gt $Configuration.ApprovedSites.Count){throw 'Too many observations.'}
 $levels=@('Disabled','ExistingExternalUserSharingOnly','ExternalUserSharingOnly','ExternalUserAndGuestSharing')
 $seen=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
 $sites=[System.Collections.Generic.List[object]]::new()
 $checks=[System.Collections.Generic.List[object]]::new()
 $tenantLevel=$null
 $tenantConflict=$false
 foreach($o in $Observations){
  foreach($key in @('Url','TenantSharingCapability','SiteSharingCapability','PermissionsComplete','LinksComplete','Permissions','Links')){
   if(-not (@($o.Keys) -ccontains $key)){throw "Missing site security field: $key"}
  }
  if($o.Url -isnot [string] -or -not(Test-SMSiteScope -Configuration $Configuration -SiteUrl $o.Url)){throw 'Security observation outside approved scope.'}
  if(-not $seen.Add($o.Url)){throw 'Duplicate site security observation.'}
  foreach($key in @('TenantSharingCapability','SiteSharingCapability')){
   if($null -ne $o[$key] -and ($o[$key] -isnot [string] -or $o[$key] -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,79}$')){throw "Invalid sharing field: $key"}
  }
  if($o.PermissionsComplete -isnot [bool] -or $o.LinksComplete -isnot [bool] -or $o.Permissions -isnot [array] -or $o.Links -isnot [array]){throw 'Invalid coverage or collection type.'}
  if($o.Permissions.Count -gt 10000 -or $o.Links.Count -gt 10000){throw 'Observation collection limit exceeded.'}
  $t=[array]::IndexOf($levels,$o.TenantSharingCapability)
  $s=[array]::IndexOf($levels,$o.SiteSharingCapability)
  if($t -ge 0){if($null -eq $tenantLevel){$tenantLevel=$t}elseif($tenantLevel -ne $t){$tenantConflict=$true}}
  $knownPermissions=$o.PermissionsComplete
  $knownLinks=$o.LinksComplete
  $unique=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $assignmentKeys=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $linkKeys=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $external=0;$externalPrivileged=0;$anonymous=0
  foreach($p in $o.Permissions){
   $record=ConvertTo-SMPermissionRecord -Observation $p
   if(-not $assignmentKeys.Add(($record.ResourceId+'|'+$record.PrincipalId+'|'+$record.Role))){throw 'Duplicate permission observation.'}
   if(-not $record.Known -or $record.PrincipalKind -ceq 'Group'){$knownPermissions=$false}
   if($null -ne $record.Inherited -and -not $record.Inherited){[void]$unique.Add($record.ResourceId)}
   if($record.PrincipalKind -ceq 'External'){
    $external++
    if($record.Role -cin @('Edit','Contribute','FullControl')){$externalPrivileged++}
   }
  }
  foreach($link in $o.Links){
   if($link -isnot [System.Collections.IDictionary]){throw 'Invalid link observation.'}
   foreach($key in @('LinkId','Kind','Active')){if(-not (@($link.Keys) -ccontains $key)){throw "Missing link field: $key"}}
   if($link.LinkId -isnot [string] -or $link.LinkId -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_-]{0,79}$' -or -not $linkKeys.Add($link.LinkId)){throw 'Invalid or duplicate link ID.'}
   if($null -ne $link.Kind -and ($link.Kind -isnot [string] -or $link.Kind -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,79}$')){throw 'Invalid link kind.'}
   if($null -ne $link.Active -and $link.Active -isnot [bool]){throw 'Invalid link active flag.'}
   if($link.Kind -cnotin @('Anyone','Organization','SpecificPeople','ExistingAccess') -or $null -eq $link.Active){$knownLinks=$false}
   if($link.Kind -ceq 'Anyone' -and $link.Active -eq $true){$anonymous++}
  }
  $siteIndex=$sites.Count+1
  $rules=@(
   @{Id='SharingCeiling';Status=$(if($t -lt 0 -or $s -lt 0){'UNKNOWN'}elseif($s -gt $t){'FAIL'}else{'PASS'});Reason=$(if($t -lt 0 -or $s -lt 0){'SHARING_LEVEL_UNKNOWN'}elseif($s -gt $t){'SITE_EXCEEDS_TENANT_CEILING'}else{'SITE_WITHIN_TENANT_CEILING'})},
   @{Id='UniquePermissions';Status=$(if($unique.Count){'WARN'}elseif(-not $knownPermissions){'UNKNOWN'}else{'PASS'});Reason=$(if($unique.Count){'UNIQUE_RESOURCES_OBSERVED'}elseif(-not $knownPermissions){'PERMISSION_COVERAGE_INCOMPLETE'}else{'NO_UNIQUE_RESOURCES_OBSERVED'})},
   @{Id='ExternalAssignments';Status=$(if($external){'WARN'}elseif(-not $knownPermissions){'UNKNOWN'}else{'PASS'});Reason=$(if($external){'EXTERNAL_ASSIGNMENTS_OBSERVED'}elseif(-not $knownPermissions){'PERMISSION_COVERAGE_INCOMPLETE'}else{'NO_EXTERNAL_ASSIGNMENTS_OBSERVED'})},
   @{Id='ExternalWrite';Status=$(if($externalPrivileged){'WARN'}elseif(-not $knownPermissions){'UNKNOWN'}else{'PASS'});Reason=$(if($externalPrivileged){'EXTERNAL_WRITE_OR_CONTROL_OBSERVED'}elseif(-not $knownPermissions){'PERMISSION_COVERAGE_INCOMPLETE'}else{'NO_EXTERNAL_WRITE_OBSERVED'})},
   @{Id='AnyoneLinks';Status=$(if($anonymous){'WARN'}elseif(-not $knownLinks){'UNKNOWN'}else{'PASS'});Reason=$(if($anonymous){'ACTIVE_ANYONE_LINK_OBSERVED'}elseif(-not $knownLinks){'LINK_COVERAGE_INCOMPLETE'}else{'NO_ACTIVE_ANYONE_LINK_OBSERVED'})}
  )
  $siteChecks=@(foreach($rule in $rules){New-SMCheckResult -RunId $RunId -CheckId ('Security.Site'+$siteIndex+'.'+$rule.Id) -Status $rule.Status -ReasonCode $rule.Reason})
  foreach($check in $siteChecks){$checks.Add($check)}
  $sites.Add([pscustomobject][ordered]@{Url=$o.Url;SiteIndex=$siteIndex;UniqueResourceCount=$unique.Count;ExternalAssignmentCount=$external;ExternalWriteAssignmentCount=$externalPrivileged;ActiveAnyoneLinkCount=$anonymous;PermissionCoverageKnown=$knownPermissions;LinkCoverageKnown=$knownLinks;SharingLevelsKnown=($t -ge 0 -and $s -ge 0);Checks=$siteChecks})
 }
 $missing=@($Configuration.ApprovedSites | Where-Object {-not $seen.Contains($_)})
 $partial=($missing.Count -gt 0 -or $tenantConflict -or @($sites.ToArray() | Where-Object {-not $_.PermissionCoverageKnown -or -not $_.LinkCoverageKnown -or -not $_.SharingLevelsKnown}).Count -gt 0)
 $coverage=New-SMCheckResult -RunId $RunId -CheckId Security.Coverage -Status $(if($partial){'UNKNOWN'}else{'PASS'}) -ReasonCode $(if($tenantConflict){'TENANT_SHARING_OBSERVATIONS_CONFLICT'}elseif($partial){'SECURITY_COVERAGE_INCOMPLETE'}else{'SYNTHETIC_SCOPE_COMPLETE'})
 $checks.Add($coverage)
 [pscustomobject][ordered]@{SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;ExpectedCount=$Configuration.ApprovedSites.Count;ObservedCount=$sites.Count;MissingSites=$missing;Completeness=$(if($partial){'Partial'}else{'Complete'});Sites=@($sites.ToArray());Checks=@($checks.ToArray());CoverageCheck=$coverage}
}
