function ConvertTo-SMConfigurationSnapshot {
 param([System.Collections.IDictionary]$Configuration,[System.Collections.IDictionary]$Snapshot)
 Assert-SMConfiguration -Config $Configuration
 function AssertKeys($row,$keys){
  if($row -isnot [System.Collections.IDictionary] -or $row.Count -ne $keys.Count){throw 'Invalid snapshot object fields.'}
  foreach($key in $keys){if(-not (@($row.Keys) -ccontains $key)){throw "Missing snapshot field: $key"}}
 }
 function ConvertSettings($settings,$scope){
  if($settings -isnot [System.Collections.IDictionary] -or $settings.Count -gt 100){throw 'Invalid settings collection.'}
  $result=[ordered]@{}
  $keys=[string[]]@($settings.Keys)
  [array]::Sort($keys,[StringComparer]::Ordinal)
  foreach($key in $keys){
   if($key -cnotmatch '^[A-Za-z][A-Za-z0-9_]{0,79}$'){throw 'Invalid setting name.'}
   $v=$settings[$key]
   $allowed=switch -CaseSensitive ($key){
    SharingCapability {@('Disabled','ExistingExternalUserSharingOnly','ExternalUserSharingOnly','ExternalUserAndGuestSharing')}
    DefaultLinkPermission {if($scope -eq 'Tenant'){@('View','Edit')}else{throw 'Wrong setting scope.'}}
    DefaultSharingLinkType {if($scope -eq 'Tenant'){@('Direct','Internal','Anonymous')}else{throw 'Wrong setting scope.'}}
    LockState {if($scope -eq 'Site'){@('Unlock','ReadOnly','NoAccess')}else{throw 'Wrong setting scope.'}}
    StorageQuotaMB {if($scope -ne 'Site'){throw 'Wrong setting scope.'};@()}
    default {throw 'Unsupported setting name.'}
   }
   if($null -ne $v){
    if($key -ceq 'StorageQuotaMB'){
     if(($v -isnot [int] -and $v -isnot [long]) -or $v -le 0 -or $v -gt 1000000000){throw 'Invalid quota.'}
     $v=[long]$v
    }elseif($v -isnot [string] -or $v -cnotin @($allowed)){throw 'Invalid setting value.'}
   }
   $result[$key]=$v
  }
  return $result
 }
 AssertKeys $Snapshot @('SchemaVersion','TenantId','BaselineVersion','CapturedUtc','Complete','Settings','Sites')
 foreach($key in @('SchemaVersion','BaselineVersion')){if($Snapshot[$key] -isnot [int] -and $Snapshot[$key] -isnot [long]){throw 'Invalid version type.'}}
 if($Snapshot.SchemaVersion -ne 1 -or $Snapshot.BaselineVersion -lt 1 -or $Snapshot.BaselineVersion -gt 2147483647){throw 'Unsupported snapshot version.'}
 $tenant=[guid]::Empty
 if($Snapshot.TenantId -isnot [string] -or -not [guid]::TryParseExact($Snapshot.TenantId,'D',[ref]$tenant) -or $tenant -ne [guid]$Configuration.TenantId){throw 'Snapshot tenant mismatch.'}
 $stamp=[datetimeoffset]::MinValue
 if($Snapshot.CapturedUtc -isnot [string] -or $Snapshot.CapturedUtc -cnotmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,7})?(?:Z|\+00:00)$' -or -not [datetimeoffset]::TryParse($Snapshot.CapturedUtc,[cultureinfo]::InvariantCulture,[System.Globalization.DateTimeStyles]::None,[ref]$stamp) -or $stamp.Offset -ne [timespan]::Zero){throw 'Invalid snapshot UTC.'}
 if($Snapshot.Complete -isnot [bool] -or $Snapshot.Sites -isnot [array] -or $Snapshot.Sites.Count -gt $Configuration.ApprovedSites.Count){throw 'Invalid snapshot coverage.'}
 $seen=[System.Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
 foreach($site in $Snapshot.Sites){
  AssertKeys $site @('Url','Complete','Settings')
  if($site.Url -isnot [string] -or -not(Test-SMSiteScope -Configuration $Configuration -SiteUrl $site.Url) -or $seen.ContainsKey($site.Url) -or $site.Complete -isnot [bool]){throw 'Invalid or duplicate snapshot site.'}
  $seen.Add($site.Url,[ordered]@{Url=$site.Url;Complete=$site.Complete;Settings=(ConvertSettings $site.Settings Site)})
 }
 $urls=[string[]]@($seen.Keys);[array]::Sort($urls,[StringComparer]::Ordinal)
 [ordered]@{SchemaVersion=1;TenantId=$tenant.ToString('D');BaselineVersion=[int]$Snapshot.BaselineVersion;CapturedUtc=$stamp.ToString('o');Complete=$Snapshot.Complete;Settings=(ConvertSettings $Snapshot.Settings Tenant);Sites=@(foreach($url in $urls){$seen[$url]})}
}
