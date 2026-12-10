function Get-SMContentTypeInventory {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][System.Collections.IDictionary]$Snapshot)
 Assert-SMMetadataSnapshot -Configuration $Configuration -Snapshot $Snapshot
 foreach($site in $Snapshot.Sites){foreach($ct in $site.ContentTypes){
  [pscustomobject]@{Source='Synthetic';Url=$site.Url;Id=$ct.Id;FieldIds=@($ct.FieldIds)}
 }}
}
