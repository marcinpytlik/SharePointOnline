function ConvertTo-SMSiteRecord {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][System.Collections.IDictionary]$Observation)
 Assert-SMConfiguration -Config $Configuration
 $required=@('Url','Template','StorageUsageMB','StorageQuotaMB','SharingCapability','LockState')
 foreach($key in $required){if(-not (@($Observation.Keys) -ccontains $key)){throw "Missing observation property: $key"}}
 if($Observation.Url -isnot [string] -or -not (Test-SMSiteScope -Configuration $Configuration -SiteUrl $Observation.Url)){throw 'Observation outside approved scope.'}
 foreach($key in @('Template','SharingCapability','LockState')){
  if($null -ne $Observation[$key] -and ($Observation[$key] -isnot [string] -or $Observation[$key] -cnotmatch '^[A-Za-z0-9#_-]{1,80}$')){throw "Invalid observation property: $key"}
 }
 foreach($key in @('StorageUsageMB','StorageQuotaMB')){
  $v=$Observation[$key]
  if($null -ne $v -and (($v -isnot [int] -and $v -isnot [long]) -or $v -lt 0 -or $v -gt 1000000000)){throw "Invalid storage property: $key"}
 }
 $knownSharing=@('Disabled','ExistingExternalUserSharingOnly','ExternalUserSharingOnly','ExternalUserAndGuestSharing')
 $knownLocks=@('Unlock','ReadOnly','NoAccess')
 $unknown=[System.Collections.Generic.List[string]]::new()
 foreach($key in $required){if($null -eq $Observation[$key]){$unknown.Add($key)}}
 if($null -ne $Observation.SharingCapability -and $Observation.SharingCapability -cnotin $knownSharing){$unknown.Add('SharingCapability')}
 if($null -ne $Observation.LockState -and $Observation.LockState -cnotin $knownLocks){$unknown.Add('LockState')}
 if($Observation.StorageQuotaMB -eq 0){$unknown.Add('StorageQuotaMB')}
 $ratio=$null
 if($null -ne $Observation.StorageUsageMB -and $null -ne $Observation.StorageQuotaMB -and $Observation.StorageQuotaMB -gt 0){$ratio=[decimal]$Observation.StorageUsageMB*100/[decimal]$Observation.StorageQuotaMB}
 [pscustomobject][ordered]@{
  SchemaVersion=1;Url=$Observation.Url;Template=$Observation.Template
  StorageUsageMB=$Observation.StorageUsageMB;StorageQuotaMB=$Observation.StorageQuotaMB
  StorageUsedPercent=$ratio;SharingCapability=$Observation.SharingCapability;LockState=$Observation.LockState
  UnknownFields=@($unknown.ToArray())
 }
}
