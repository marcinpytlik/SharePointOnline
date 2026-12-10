function Get-SMStorageSeries {
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations,[Parameter(Mandatory)][datetimeoffset]$AsOfUtc)
 Assert-SMConfiguration -Config $Configuration
 if($AsOfUtc.Offset -ne [timespan]::Zero){throw 'AsOfUtc must be UTC.'}
 if($Observations.Count -gt 10000){throw 'Storage history limit exceeded.'}
 $seen=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
 $rows=[System.Collections.Generic.List[object]]::new()
 foreach($o in $Observations){
  $s=ConvertTo-SMStorageSample -Configuration $Configuration -Observation $o -AsOfUtc $AsOfUtc
  if(-not $seen.Add(($s.Url+'|'+$s.CapturedUtc.UtcTicks))){throw 'Duplicate storage observation.'}
  $rows.Add($s)
 }
 foreach($url in $Configuration.ApprovedSites){
  [pscustomobject]@{Url=$url;Samples=@($rows.ToArray() | Where-Object Url -ceq $url | Sort-Object CapturedUtc)}
 }
}
