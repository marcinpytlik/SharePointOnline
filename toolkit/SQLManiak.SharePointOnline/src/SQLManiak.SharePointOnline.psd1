@{
 RootModule = 'SQLManiak.SharePointOnline.psm1'
 ModuleVersion = '0.12.0'
 GUID = 'b3505461-5058-4bea-8c68-4f2df7da04a1'
 Author = 'SQLManiak'
 Description = 'SharePoint Online administration toolkit – offline foundation.'
 PowerShellVersion = '7.4'
 CompatiblePSEditions = @('Core')
 FunctionsToExport = @('Get-SMToolkitInfo','New-SMCheckResult','Import-SMConfiguration','Test-SMSiteScope','Get-SMProviderPreflight','New-SMConnectionPlan','ConvertTo-SMSiteRecord','Get-SMSiteInventory','Get-SMSiteInventorySummary','Get-SMTenantInventory','ConvertTo-SMPermissionRecord','Get-SMPermissionsAnalysis','Get-SMSecuritySummary','Get-SMStorageAnalysis','Get-SMStorageGrowth','Get-SMStorageForecast','Get-SMStorageSummary','Get-SMTaxonomyInventory','Get-SMFieldInventory','Get-SMContentTypeInventory','Get-SMMetadataDependencies','Get-SMMetadataDrift','Get-SMMetadataSummary','Get-SMSearchSchemaAnalysis','Get-SMSearchDiagnostics','Get-SMSearchSummary','Get-SMAuditAnalysis','Get-SMAuditSummary','Get-SMConfigurationFingerprint','Compare-SMConfigurationBaseline','Invoke-SMDailyHealthCheck','ConvertTo-SMHealthReport','Export-SMHealthReport')
 CmdletsToExport = @()
 VariablesToExport = @()
 AliasesToExport = @()
 PrivateData = @{ PSData = @{ Tags = @('SharePointOnline','Administration','SQLManiak'); Prerelease = 'alpha' } }
}
