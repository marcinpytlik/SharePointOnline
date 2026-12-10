function Get-SMFieldInventory {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][System.Collections.IDictionary]$Snapshot)
 Assert-SMMetadataSnapshot -Configuration $Configuration -Snapshot $Snapshot
 foreach($site in $Snapshot.Sites){foreach($field in $site.Fields){
  [pscustomobject]@{Source='Synthetic';Url=$site.Url;Id=$field.Id;InternalName=$field.InternalName;Type=$field.Type;Required=$field.Required;TermSetId=$field.TermSetId}
 }}
}
