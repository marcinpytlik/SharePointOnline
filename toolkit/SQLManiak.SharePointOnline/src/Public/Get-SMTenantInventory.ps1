function Get-SMTenantInventory {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations)
 $summary=Get-SMSiteInventorySummary -Configuration $Configuration -RunId $RunId -Observations $Observations
 [pscustomobject][ordered]@{
 SchemaVersion=1;RunId=$summary.RunId;Source='Synthetic';Scope='ApprovedSites';TenantWide=$false
 TenantInventoryStatus='NOT RUN';ApprovedSiteSummary=$summary
 Check=(New-SMCheckResult -RunId $RunId -CheckId Inventory.Tenant -Status 'NOT RUN' -ReasonCode LIVE_PROVIDER_NOT_IMPLEMENTED)
 }
}
