function Get-SMSiteInventorySummary {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations)
 $inventory=Get-SMSiteInventory -Configuration $Configuration -RunId $RunId -Observations $Observations
 $usage=[long]0
 $quota=[long]0
 $usageCount=0
 $quotaCount=0
 foreach($record in $inventory.Records){
  if($null -ne $record.StorageUsageMB){$usage+=[long]$record.StorageUsageMB;$usageCount++}
  if($null -ne $record.StorageQuotaMB -and $record.StorageQuotaMB -gt 0){$quota+=[long]$record.StorageQuotaMB;$quotaCount++}
 }
 [pscustomobject][ordered]@{
 RunId=$inventory.RunId;Source=$inventory.Source;Scope=$inventory.Scope;TenantWide=$false
 Completeness=$inventory.Completeness;ExpectedCount=$inventory.ExpectedCount;ObservedCount=$inventory.ObservedCount
 KnownStorageUsageMB=$usage;KnownStorageQuotaMB=$quota;KnownUsageCount=$usageCount;KnownQuotaCount=$quotaCount
 ByTemplate=@($inventory.Records | Group-Object Template | Sort-Object Name | Select-Object Name,Count)
 BySharing=@($inventory.Records | Group-Object SharingCapability | Sort-Object Name | Select-Object Name,Count)
 ByLockState=@($inventory.Records | Group-Object LockState | Sort-Object Name | Select-Object Name,Count)
 Check=$inventory.Check
 }
}
