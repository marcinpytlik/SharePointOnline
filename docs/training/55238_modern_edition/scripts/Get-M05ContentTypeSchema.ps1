#Requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][uri]$SiteUrl,
    [Parameter(Mandatory)][guid]$ClientId,
    [Parameter(Mandatory)][ValidateSet('LabDocuments')][string]$Library,
    [Parameter(Mandatory)][ValidatePattern('^0x0101[0-9A-Fa-f]+$')][string]$ContentTypeId
)
$ErrorActionPreference = 'Stop'
if ($ClientId -eq [guid]::Empty) { throw 'Specify an approved Entra application client ID.' }
if ($SiteUrl.Scheme -ne 'https' -or
    $SiteUrl.Host -notmatch '^[a-z0-9-]+\.sharepoint\.com$' -or
    $SiteUrl.AbsolutePath -notmatch '^/sites/LAB55238-M05-[a-zA-Z0-9-]+/?$' -or
    $SiteUrl.Query -or $SiteUrl.Fragment -or $SiteUrl.UserInfo -or
    -not $SiteUrl.IsDefaultPort) { throw 'Expected an explicit commercial-cloud M05 lab site URL.' }
Import-Module PnP.PowerShell -ErrorAction Stop
# Explicit connection avoids switching the global default connection.
$connection = Connect-PnPOnline -Url $SiteUrl.AbsoluteUri -Interactive -ClientId $ClientId.ToString() -ReturnConnection
try {
    $web = Get-PnPWeb -Includes Url -Connection $connection
    if (([uri]$web.Url).AbsoluteUri.TrimEnd('/') -ne $SiteUrl.AbsoluteUri.TrimEnd('/')) { throw 'Unexpected site identity.' }
    $list = Get-PnPList -Identity $Library -Connection $connection
    if ($list.Title -ne $Library -or $list.BaseTemplate -ne 101) { throw 'Unexpected lab library.' }
    $siteTypes = @(Get-PnPContentType -Connection $connection | Where-Object { $_.Id.StringValue -eq $ContentTypeId })
    $listTypes = @(Get-PnPContentType -List $list.Id -Connection $connection | Where-Object {
        $_.Id.StringValue.StartsWith($ContentTypeId, [StringComparison]::OrdinalIgnoreCase)
    })
    if ($siteTypes.Count -ne 1 -or $listTypes.Count -ne 1) {
        throw 'Missing or ambiguous site/list content type; inspect publishing and library association.'
    }
    foreach ($entry in @(
        @{ Scope = 'Site'; Type = $siteTypes[0] },
        @{ Scope = 'Library'; Type = $listTypes[0] }
    )) {
        $links = @(Get-PnPProperty -ClientObject $entry.Type -Property FieldLinks -Connection $connection)
        foreach ($link in $links) {
            $field = if ($entry.Scope -eq 'Site') {
                Get-PnPField -Identity $link.Id -Connection $connection
            } else {
                Get-PnPField -Identity $link.Id -List $list.Id -Connection $connection
            }
            if (-not $field -or $field.Id -ne $link.Id) { throw 'Missing or mismatched field.' }
            [xml]$schema = $field.SchemaXml
            $termSet = $schema.SelectSingleNode("//Property[Name='TermSetId']/Value")
            [pscustomobject]@{
                Scope = $entry.Scope
                ContentTypeId = $entry.Type.Id.StringValue
                FieldId = $field.Id
                InternalName = $field.InternalName
                TypeAsString = $field.TypeAsString
                Required = $link.Required
                TermSetId = if ($termSet) { $termSet.InnerText } else { $null }
            }
        }
    }
} finally {
    # ReturnConnection is not the global current connection. Close the dedicated process after use.
    $connection = $null
}
