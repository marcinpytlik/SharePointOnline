@{
 RootModule = 'SQLManiak.SharePointOnline.psm1'
 ModuleVersion = '0.2.0'
 GUID = 'b3505461-5058-4bea-8c68-4f2df7da04a1'
 Author = 'SQLManiak'
 Description = 'SharePoint Online administration toolkit – offline foundation.'
 PowerShellVersion = '7.4'
 CompatiblePSEditions = @('Core')
 FunctionsToExport = @('Get-SMToolkitInfo','New-SMCheckResult','Import-SMConfiguration','Test-SMSiteScope','Get-SMProviderPreflight','New-SMConnectionPlan')
 CmdletsToExport = @()
 VariablesToExport = @()
 AliasesToExport = @()
 PrivateData = @{ PSData = @{ Tags = @('SharePointOnline','Administration','SQLManiak'); Prerelease = 'alpha' } }
}
