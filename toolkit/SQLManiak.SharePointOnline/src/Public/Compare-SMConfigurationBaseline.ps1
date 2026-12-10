function Compare-SMConfigurationBaseline {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][System.Collections.IDictionary]$Baseline,[Parameter(Mandatory)][System.Collections.IDictionary]$Current)
 if($RunId -eq [guid]::Empty){throw 'RunId must not be empty.'}
 $b=ConvertTo-SMConfigurationSnapshot -Configuration $Configuration -Snapshot $Baseline
 $c=ConvertTo-SMConfigurationSnapshot -Configuration $Configuration -Snapshot $Current
 if($b.BaselineVersion -ne $c.BaselineVersion -or [datetimeoffset]$c.CapturedUtc -lt [datetimeoffset]$b.CapturedUtc){throw 'Baseline version or chronology mismatch.'}
 $tenantKeys=@('SharingCapability','DefaultLinkPermission','DefaultSharingLinkType')
 $siteKeys=@('SharingCapability','StorageQuotaMB','LockState')
 if(-not $b.Complete -or $b.Sites.Count -ne $Configuration.ApprovedSites.Count){throw 'Approved baseline must cover all approved sites.'}
 foreach($key in $tenantKeys){if(-not $b.Settings.Contains($key) -or $null -eq $b.Settings[$key]){throw 'Approved tenant baseline incomplete.'}}
 foreach($site in $b.Sites){
  if(-not $site.Complete){throw 'Approved site baseline incomplete.'}
  foreach($key in $siteKeys){if(-not $site.Settings.Contains($key) -or $null -eq $site.Settings[$key]){throw 'Approved site baseline missing setting.'}}
 }
 function CompareSettings($expected,$actual,$complete,$scope,$url,$index){
  $keys=[string[]]@($expected.Keys);[array]::Sort($keys,[StringComparer]::Ordinal)
  foreach($key in $keys){
   $before=$expected[$key];$after=$null;$kind='Unknown';$status='UNKNOWN';$reason='CONFIGURATION_VALUE_UNKNOWN'
   if(-not $actual.Contains($key)){
    if($complete){$kind='Removed';$status='FAIL';$reason='BASELINE_SETTING_MISSING'}
   }else{
    $after=$actual[$key]
    if($null -ne $after){
     if($before -ceq $after){$kind='Match';$status='PASS';$reason='BASELINE_SETTING_MATCH'}
     else{
      $kind='Changed';$status='WARN';$reason='BASELINE_SETTING_CHANGED'
      $levels=@('Disabled','ExistingExternalUserSharingOnly','ExternalUserSharingOnly','ExternalUserAndGuestSharing')
      if(($key -ceq 'SharingCapability' -and [array]::IndexOf($levels,$after) -gt [array]::IndexOf($levels,$before)) -or ($key -ceq 'DefaultLinkPermission' -and $before -ceq 'View' -and $after -ceq 'Edit') -or ($key -ceq 'DefaultSharingLinkType' -and $after -ceq 'Anonymous')){
       $status='FAIL';$reason='SECURITY_SETTING_RELAXED'
      }
     }
    }
   }
   [pscustomobject]@{Scope=$scope;Url=$url;Property=$key;BaselineValue=$before;CurrentValue=$after;ChangeKind=$kind;Check=(New-SMCheckResult -RunId $RunId -CheckId ('Drift.'+$index+'.'+$key) -Status $status -ReasonCode $reason)}
  }
 }
 $rows=[System.Collections.Generic.List[object]]::new()
 foreach($row in CompareSettings $b.Settings $c.Settings $c.Complete Tenant $null Tenant){$rows.Add($row)}
 $i=0
 foreach($site in $b.Sites){
  $i++;$match=@($c.Sites | Where-Object Url -ceq $site.Url)
  $actual=[ordered]@{};$complete=$false
  if($match.Count -eq 1){$actual=$match[0].Settings;$complete=$match[0].Complete}
  foreach($row in CompareSettings $site.Settings $actual $complete Site $site.Url ('Site'+$i)){$rows.Add($row)}
 }
 $partial=(-not $c.Complete -or $c.Sites.Count -ne $b.Sites.Count -or @($c.Sites | Where-Object {-not $_.Complete}).Count -gt 0 -or @($rows.ToArray() | Where-Object {$_.Check.Status -eq 'UNKNOWN'}).Count -gt 0)
 $coverage=New-SMCheckResult -RunId $RunId -CheckId Drift.Coverage -Status $(if($partial){'UNKNOWN'}else{'PASS'}) -ReasonCode $(if($partial){'DRIFT_EVIDENCE_INCOMPLETE'}else{'DECLARED_SCOPE_COMPLETE'})
 $checks=@($rows.ToArray() | ForEach-Object {$_.Check})+@($coverage)
 $counts=[ordered]@{}
 foreach($status in @('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')){$counts[$status]=@($checks | Where-Object Status -ceq $status).Count}
 [pscustomobject]@{SchemaVersion=1;RunId=$RunId.ToString('D');Source='Synthetic';Scope='ApprovedSites';TenantWide=$false;BaselineVersion=$b.BaselineVersion;BaselineFingerprint=(Get-SMConfigurationFingerprint -Configuration $Configuration -Snapshot $Baseline);CurrentFingerprint=(Get-SMConfigurationFingerprint -Configuration $Configuration -Snapshot $Current);Completeness=$(if($partial){'Partial'}else{'Complete'});Rows=@($rows.ToArray());Checks=$checks;CoverageCheck=$coverage;StatusCounts=$counts}
}
