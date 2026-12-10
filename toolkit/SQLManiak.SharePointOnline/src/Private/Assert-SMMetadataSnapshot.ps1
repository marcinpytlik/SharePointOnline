function Assert-SMMetadataSnapshot {
 param([System.Collections.IDictionary]$Configuration,[System.Collections.IDictionary]$Snapshot)
 Assert-SMConfiguration -Config $Configuration
 function RequireKeys($row,$keys){
  if($row -isnot [System.Collections.IDictionary]){throw 'Invalid metadata object.'}
  foreach($key in $keys){if(-not (@($row.Keys) -ccontains $key)){throw "Missing metadata key: $key"}}
 }
 function AssertId($id,$kind){
  if($id -isnot [string]){throw 'Invalid metadata identifier type.'}
  if($kind -eq 'Guid'){
   $v=[guid]::Empty
   if(-not [guid]::TryParseExact($id,'D',[ref]$v) -or $v -eq [guid]::Empty){throw 'Invalid metadata GUID.'}
  }elseif($kind -eq 'CT'){
   if($id -cnotmatch '^0x(?:[0-9A-Fa-f]{2}){1,512}$'){throw 'Invalid content type ID.'}
  }elseif($id -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,79}$'){throw 'Invalid symbolic ID.'}
 }
 function AssertArray($rows){
  if($rows -isnot [array] -or $rows.Count -gt 10000){throw 'Invalid metadata collection.'}
 }
 function AssertIds($ids,$kind){
  AssertArray $ids
  $seen=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  foreach($id in $ids){AssertId $id $kind;if(-not $seen.Add($id)){throw 'Duplicate metadata identifier.'}}
 }
 function AssertFields($rows){
  AssertArray $rows
  $ids=@(foreach($row in $rows){
   RequireKeys $row @('Id','InternalName','Type','Required','TermSetId')
   AssertId $row.Id Guid
   AssertId $row.InternalName Symbol
   AssertId $row.Type Symbol
   if($row.Required -isnot [bool]){throw 'Invalid required flag.'}
   if($null -ne $row.TermSetId){AssertId $row.TermSetId Guid}
   if($row.Type -cnotin @('TaxonomyFieldType','TaxonomyFieldTypeMulti') -and $null -ne $row.TermSetId){throw 'Unexpected term set binding.'}
   $row.Id
  })
  AssertIds $ids Guid
 }
 function AssertContentTypes($rows){
  AssertArray $rows
  $ids=@(foreach($row in $rows){RequireKeys $row @('Id','FieldIds');AssertId $row.Id CT;AssertIds $row.FieldIds Guid;$row.Id})
  AssertIds $ids CT
 }
 RequireKeys $Snapshot @('TaxonomyComplete','TermSets','BaselineComplete','BaselineFields','BaselineContentTypes','Sites')
 if($Snapshot.TaxonomyComplete -isnot [bool] -or $Snapshot.BaselineComplete -isnot [bool]){throw 'Invalid metadata coverage flag.'}
 AssertArray $Snapshot.TermSets
 $ids=@(foreach($row in $Snapshot.TermSets){RequireKeys $row @('Id','GroupId','Name');AssertId $row.Id Guid;AssertId $row.GroupId Guid;AssertId $row.Name Symbol;$row.Id})
 AssertIds $ids Guid
 AssertFields $Snapshot.BaselineFields
 AssertContentTypes $Snapshot.BaselineContentTypes
 AssertArray $Snapshot.Sites
 $seen=[System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
 foreach($site in $Snapshot.Sites){
  RequireKeys $site @('Url','Complete','Fields','ContentTypes','Libraries')
  if($site.Url -isnot [string] -or -not(Test-SMSiteScope -Configuration $Configuration -SiteUrl $site.Url) -or -not $seen.Add($site.Url)){throw 'Invalid or duplicate metadata site.'}
  if($site.Complete -isnot [bool]){throw 'Invalid site coverage flag.'}
  AssertFields $site.Fields;AssertContentTypes $site.ContentTypes;AssertArray $site.Libraries
  $ids=@(foreach($row in $site.Libraries){RequireKeys $row @('Id','ContentTypeIds');AssertId $row.Id Symbol;AssertIds $row.ContentTypeIds CT;$row.Id})
  AssertIds $ids Symbol
 }
}
