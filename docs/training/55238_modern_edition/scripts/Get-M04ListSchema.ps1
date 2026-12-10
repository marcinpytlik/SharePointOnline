#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][guid]$TenantId,
    [Parameter(Mandatory)][uri]$SiteUrl,
    [Parameter(Mandatory)][guid]$ListId
)
$ErrorActionPreference = 'Stop'
if ($TenantId -eq [guid]::Empty -or $ListId -eq [guid]::Empty) { throw 'Specify lab tenant and list GUIDs.' }
if ($SiteUrl.Scheme -ne 'https' -or
    $SiteUrl.Host -notmatch '^[a-z0-9-]+\.sharepoint\.com$' -or
    $SiteUrl.AbsolutePath -notmatch '^/sites/LAB55238-M04-[a-zA-Z0-9-]+/?$' -or
    $SiteUrl.Query -or $SiteUrl.Fragment -or $SiteUrl.UserInfo -or
    -not $SiteUrl.IsDefaultPort) { throw 'Expected an explicit commercial-cloud M04 lab site URL.' }
Import-Module Microsoft.Graph.Authentication -ErrorAction Stop
if (Get-MgContext) { throw 'Start a fresh PowerShell session.' }
try {
    # Delegated Graph permission must be approved beforehand.
    Connect-MgGraph -TenantId $TenantId.ToString() -Scopes 'Sites.Read.All' -ContextScope Process -NoWelcome
    $context = Get-MgContext
    if (-not $context -or $context.TenantId -ne $TenantId.ToString() -or $context.AuthType -ne 'Delegated') { throw 'Unexpected Graph context.' }
    $sitePath = $SiteUrl.AbsolutePath.TrimEnd('/')
    $siteUri = "https://graph.microsoft.com/v1.0/sites/$($SiteUrl.Host):$sitePath"
    $site = Invoke-MgGraphRequest -Method GET -Uri $siteUri
    if (-not $site.id -or -not $site.webUrl -or ([uri]$site.webUrl).AbsoluteUri.TrimEnd('/') -ne $SiteUrl.AbsoluteUri.TrimEnd('/')) { throw 'Unexpected site identity.' }
    $listUri = "https://graph.microsoft.com/v1.0/sites/$($site.id)/lists/$($ListId.ToString())"
    $list = Invoke-MgGraphRequest -Method GET -Uri $listUri
    if ([string]$list.id -ne $ListId.ToString() -or $list.displayName -ne 'PurchaseRequests') { throw 'Unexpected lab list identity.' }
    $next = $listUri + '/columns'
    $result = [System.Collections.Generic.List[object]]::new()
    do {
        $page = Invoke-MgGraphRequest -Method GET -Uri $next
        foreach ($column in $page.value) {
            $facets = @('boolean','calculated','choice','currency','dateTime','geolocation','hyperlinkOrPicture','lookup','number','personOrGroup','text','term','thumbnail','contentApprovalStatus')
            $types = @($facets | Where-Object { $null -ne $column[$_] })
            $result.Add([pscustomobject]@{
                InternalName = $column.name
                DisplayName = $column.displayName
                TypeFacet = if ($types.Count) { $types -join ',' } else { 'Other/NotReported' }
                Required = $column.required
                Indexed = $column.indexed
                ReadOnly = $column.readOnly
            })
        }
        $next = $page.'@odata.nextLink'
        if ($next -and (([uri]$next).Scheme -ne 'https' -or ([uri]$next).Host -ne 'graph.microsoft.com')) { throw 'Unexpected pagination endpoint.' }
    } while ($next)
    if ($result.Count -eq 0) { throw 'No columns returned.' }
    $result | Sort-Object InternalName
} finally {
    if (Get-MgContext) { Disconnect-MgGraph | Out-Null }
}
