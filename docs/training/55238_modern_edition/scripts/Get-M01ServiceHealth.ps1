#Requires -Version 5.1
[CmdletBinding()]
param([Parameter(Mandatory)][guid]$TenantId)
$ErrorActionPreference = 'Stop'
if ($TenantId -eq [guid]::Empty) { throw 'Specify the lab tenant GUID.' }
Import-Module Microsoft.Graph.Authentication -ErrorAction Stop
if (Get-MgContext) { throw 'Start a fresh PowerShell session.' }
try {
    Connect-MgGraph -TenantId $TenantId.ToString() -Scopes 'ServiceHealth.Read.All' -ContextScope Process -NoWelcome
    $context = Get-MgContext
    if (-not $context -or $context.TenantId -ne $TenantId.ToString() -or $context.AuthType -ne 'Delegated') { throw 'Unexpected Graph context.' }
    $uri = 'https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/healthOverviews'
    $rows = [System.Collections.Generic.List[object]]::new()
    do {
        $page = Invoke-MgGraphRequest -Method GET -Uri $uri
        foreach ($item in $page.value) {
            $rows.Add([pscustomobject]@{ Service = $item.service; Status = $item.status })
        }
        $uri = $page.'@odata.nextLink'
        if ($uri -and ([uri]$uri).Host -ne 'graph.microsoft.com') { throw 'Unexpected pagination host.' }
    } while ($uri)
    if ($rows.Count -eq 0) { throw 'No service health results; investigate scope and access.' }
    $rows | Sort-Object Service
} finally {
    if (Get-MgContext) { Disconnect-MgGraph | Out-Null }
}
