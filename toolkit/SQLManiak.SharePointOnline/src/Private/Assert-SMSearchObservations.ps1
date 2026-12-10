function Assert-SMSearchObservations {
 param([System.Collections.IDictionary]$Configuration,[AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations)
 Assert-SMConfiguration -Config $Configuration
 function Keys($row,$names){
  if($row -isnot [System.Collections.IDictionary]){throw 'Invalid search object.'}
  foreach($name in $names){if(-not (@($row.Keys) -ccontains $name)){throw "Missing search property: $name"}}
 }
 function Symbol($value){
  if($value -isnot [string] -or $value -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,79}$'){throw 'Invalid search identifier.'}
 }
 $seen=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
 foreach($site in $Observations){
  Keys $site @('Url','Complete','Schema','Probes')
  if($site.Url -isnot [string] -or -not(Test-SMSiteScope -Configuration $Configuration -SiteUrl $site.Url) -or -not $seen.Add($site.Url)){throw 'Invalid or duplicate search site.'}
  if($site.Complete -isnot [bool] -or $site.Schema -isnot [array] -or $site.Probes -isnot [array] -or $site.Schema.Count -gt 1000 -or $site.Probes.Count -gt 10000){throw 'Invalid search coverage or collection.'}
  $ids=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  foreach($m in $site.Schema){
   Keys $m @('Id','CrawledProperty','ManagedProperty','Alias','Queryable','Mapped')
   Symbol $m.Id
   if(-not $ids.Add($m.Id)){throw 'Duplicate mapping.'}
   foreach($key in @('CrawledProperty','ManagedProperty','Alias')){if($null -ne $m[$key]){Symbol $m[$key]}}
   foreach($key in @('Queryable','Mapped')){if($null -ne $m[$key] -and $m[$key] -isnot [bool]){throw 'Invalid mapping flag.'}}
  }
  $ids.Clear()
  $pairs=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  foreach($p in $site.Probes){
   Keys $p @('Id','DocumentId','Actor','ExpectedAccess','Direct','FileQuery','PropertyQuery','Complete')
   Symbol $p.Id;Symbol $p.DocumentId;Symbol $p.Actor
   if(-not $ids.Add($p.Id) -or -not $pairs.Add(($p.DocumentId+'|'+$p.Actor))){throw 'Duplicate probe.'}
   if($p.Actor -cnotin @('A','B') -or $p.ExpectedAccess -cnotin @('ALLOW','DENY') -or $p.Direct -cnotin @('ALLOW','DENY','UNKNOWN') -or $p.FileQuery -cnotin @('FOUND','NOT_FOUND','UNKNOWN') -or $p.PropertyQuery -cnotin @('FOUND','NOT_FOUND','UNKNOWN') -or $p.Complete -isnot [bool]){throw 'Invalid probe state.'}
   if(($p.DocumentId -ceq 'Public' -and $p.ExpectedAccess -cne 'ALLOW') -or ($p.DocumentId -ceq 'Restricted' -and $p.ExpectedAccess -cne $(if($p.Actor -ceq 'A'){'ALLOW'}else{'DENY'})) -or $p.DocumentId -cnotin @('Public','Restricted')){throw 'Unexpected controlled probe contract.'}
  }
 }
}
