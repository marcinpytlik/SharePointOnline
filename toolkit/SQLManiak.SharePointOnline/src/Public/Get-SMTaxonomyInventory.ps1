function Get-SMTaxonomyInventory {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][System.Collections.IDictionary]$Snapshot)
 Assert-SMMetadataSnapshot -Configuration $Configuration -Snapshot $Snapshot
 [pscustomobject]@{Source='Synthetic';Scope='DeclaredTermSets';TenantWide=$false;Complete=$Snapshot.TaxonomyComplete;TermSets=@($Snapshot.TermSets | ForEach-Object {[pscustomobject]@{Id=$_.Id;GroupId=$_.GroupId;Name=$_.Name}})}
}
