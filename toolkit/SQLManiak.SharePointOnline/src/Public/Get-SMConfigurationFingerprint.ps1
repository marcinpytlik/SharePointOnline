function Get-SMConfigurationFingerprint {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][System.Collections.IDictionary]$Snapshot)
 $normalized=ConvertTo-SMConfigurationSnapshot -Configuration $Configuration -Snapshot $Snapshot
 # Canonical payload excludes capture time, but includes baseline version and coverage.
 $normalized.Remove('CapturedUtc')
 $json=ConvertTo-Json -InputObject $normalized -Depth 10 -Compress
 [Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([System.Text.Encoding]::UTF8.GetBytes($json))).ToLowerInvariant()
}
