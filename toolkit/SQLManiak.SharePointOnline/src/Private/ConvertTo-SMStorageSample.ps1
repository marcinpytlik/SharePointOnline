function ConvertTo-SMStorageSample {
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][System.Collections.IDictionary]$Observation,[Parameter(Mandatory)][datetimeoffset]$AsOfUtc)
 foreach($key in @('Url','CapturedUtc','StorageUsageMB','StorageQuotaMB')){
  if(-not (@($Observation.Keys) -ccontains $key)){throw "Missing storage field: $key"}
 }
 if($Observation.Url -isnot [string] -or -not(Test-SMSiteScope -Configuration $Configuration -SiteUrl $Observation.Url)){throw 'Storage observation outside approved scope.'}
 $stamp=[datetimeoffset]::MinValue
 if($Observation.CapturedUtc -isnot [string] -or $Observation.CapturedUtc -cnotmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,7})?(?:Z|\+00:00)$' -or -not [datetimeoffset]::TryParse($Observation.CapturedUtc,[cultureinfo]::InvariantCulture,[System.Globalization.DateTimeStyles]::None,[ref]$stamp) -or $stamp.Offset -ne [timespan]::Zero -or $stamp -gt $AsOfUtc){throw 'Invalid or future observation time.'}
 foreach($key in @('StorageUsageMB','StorageQuotaMB')){
  $v=$Observation[$key]
  if($null -ne $v -and (($v -isnot [int] -and $v -isnot [long]) -or $v -lt 0 -or $v -gt 1000000000)){throw "Invalid storage field: $key"}
 }
 [pscustomobject]@{Url=$Observation.Url;CapturedUtc=$stamp;StorageUsageMB=$Observation.StorageUsageMB;StorageQuotaMB=$Observation.StorageQuotaMB}
}
