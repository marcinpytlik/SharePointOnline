function Get-SMMetadataDependencies {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][System.Collections.IDictionary]$Snapshot)
 Assert-SMMetadataSnapshot -Configuration $Configuration -Snapshot $Snapshot
 foreach($site in $Snapshot.Sites){
  foreach($field in $site.Fields){
   if($field.Type -cin @('TaxonomyFieldType','TaxonomyFieldTypeMulti')){
    $status=if($null -eq $field.TermSetId){'UNKNOWN'}elseif($field.TermSetId -in @($Snapshot.TermSets | ForEach-Object {$_.Id})){'PASS'}elseif($Snapshot.TaxonomyComplete){'FAIL'}else{'UNKNOWN'}
    [pscustomobject]@{Url=$site.Url;Kind='FieldToTermSet';FromId=$field.Id;ToId=$field.TermSetId;Status=$status}
   }
  }
  foreach($ct in $site.ContentTypes){foreach($id in $ct.FieldIds){
   $status=if($id -in @($site.Fields | ForEach-Object {$_.Id})){'PASS'}elseif($site.Complete){'FAIL'}else{'UNKNOWN'}
   [pscustomobject]@{Url=$site.Url;Kind='ContentTypeToField';FromId=$ct.Id;ToId=$id;Status=$status}
  }}
  foreach($lib in $site.Libraries){foreach($id in $lib.ContentTypeIds){
   $status=if($id -in @($site.ContentTypes | ForEach-Object {$_.Id})){'PASS'}elseif($site.Complete){'FAIL'}else{'UNKNOWN'}
   [pscustomobject]@{Url=$site.Url;Kind='LibraryToContentType';FromId=$lib.Id;ToId=$id;Status=$status}
  }}
 }
}
