#Requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][uri]$SiteUrl,
    [Parameter(Mandatory)][guid]$ClientId,
    [Parameter(Mandatory)][ValidateSet('M06Public.docx','M06Restricted.docx')][string]$FileName
)
$ErrorActionPreference = 'Stop'
if ($ClientId -eq [guid]::Empty) { throw 'Specify an approved Entra application client ID.' }
if ($SiteUrl.Scheme -ne 'https' -or
    $SiteUrl.Host -notmatch '^[a-z0-9-]+\.sharepoint\.com$' -or
    $SiteUrl.AbsolutePath -notmatch '^/sites/LAB55238-M05-HR/?$' -or
    $SiteUrl.Query -or $SiteUrl.Fragment -or $SiteUrl.UserInfo -or
    -not $SiteUrl.IsDefaultPort) { throw 'Expected the explicit M05 HR lab site URL.' }
Import-Module PnP.PowerShell -ErrorAction Stop
$connection = Connect-PnPOnline -Url $SiteUrl.AbsoluteUri -Interactive -ClientId $ClientId.ToString() -ReturnConnection
try {
    $web = Get-PnPWeb -Includes Url -Connection $connection
    if (([uri]$web.Url).AbsoluteUri.TrimEnd('/') -ne $SiteUrl.AbsoluteUri.TrimEnd('/')) { throw 'Unexpected site identity.' }
    $prefix = $SiteUrl.AbsoluteUri.TrimEnd('/') + '/'
    $query = 'Path:"{0}" AND IsDocument:1 AND FileName:"{1}"' -f $prefix, $FileName
    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    $response = Submit-PnPSearchQuery -Query $query -SelectProperties @('Path','FileName') -MaxResults 50 -TrimDuplicates:$false -Connection $connection
    $timer.Stop()
    if ($null -eq $response -or -not $response.PSObject.Properties['ResultRows']) { throw 'Unexpected search response shape.' }
    $rows = @($response.ResultRows | Where-Object { $null -ne $_ })
    $exact = 0
    foreach ($row in $rows) {
        $path = [string]$row['Path']
        if (-not $path.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) { throw 'Unexpected result outside lab scope.' }
        if ([string]$row['FileName'] -eq $FileName) { $exact++ }
    }
    [pscustomobject]@{
        LabFile = $FileName
        ReturnedRows = $rows.Count
        ExactNameHits = $exact
        ReportedTotalRows = $response.TotalRows
        PageLimit = 50
        ElapsedMs = $timer.ElapsedMilliseconds
        CapturedUtc = [datetime]::UtcNow.ToString('o')
        Scope = 'Delegated search; bounded page, not an ACL proof'
    }
} finally {
    # Explicit connection is scoped to this fresh process.
    # ReturnConnection is not the global current connection. Close the dedicated process after use.
    $connection = $null
}
