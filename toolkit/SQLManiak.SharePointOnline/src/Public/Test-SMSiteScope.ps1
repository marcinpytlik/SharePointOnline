function Test-SMSiteScope {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][string]$SiteUrl)
 Assert-SMConfiguration -Config $Configuration
 # Exact string match: no normalization of ports, escapes, query, fragments or paths.
 return [bool](@($Configuration.ApprovedSites) -ccontains $SiteUrl)
}
