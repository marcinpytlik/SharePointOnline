function Get-SMMetadataDrift {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][System.Collections.IDictionary]$Snapshot)
 Assert-SMMetadataSnapshot -Configuration $Configuration -Snapshot $Snapshot
 foreach($site in $Snapshot.Sites){
  foreach($expected in $Snapshot.BaselineFields){
   $actual=@($site.Fields | Where-Object Id -eq $expected.Id)
   $diff=@()
   if($actual.Count){
    $diff=@(foreach($key in @('InternalName','Type','Required','TermSetId')){
     if($key -eq 'TermSetId'){if($expected[$key] -ne $actual[0][$key]){$key}}
     elseif($expected[$key] -cne $actual[0][$key]){$key}
    })
    $status=if($diff.Count){'WARN'}else{'PASS'}
   }else{$status=if($site.Complete){'FAIL'}else{'UNKNOWN'};$diff=@('Missing')}
   [pscustomobject]@{Url=$site.Url;Kind='Field';Id=$expected.Id;Status=$status;Differences=$diff}
  }
  foreach($expected in $Snapshot.BaselineContentTypes){
   $actual=@($site.ContentTypes | Where-Object Id -eq $expected.Id)
   $diff=@()
   if($actual.Count){
    $diff=@(foreach($id in $expected.FieldIds){if($id -notin $actual[0].FieldIds){'MissingField:'+ $id}})
    $status=if($diff.Count -and $site.Complete){'WARN'}elseif($diff.Count){'UNKNOWN'}else{'PASS'}
   }else{$status=if($site.Complete){'FAIL'}else{'UNKNOWN'};$diff=@('Missing')}
   [pscustomobject]@{Url=$site.Url;Kind='ContentType';Id=$expected.Id;Status=$status;Differences=$diff}
  }
 }
}
