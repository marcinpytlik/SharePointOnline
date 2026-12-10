function Import-SMConfiguration {
 [CmdletBinding()]
 param([Parameter(Mandatory)][string]$Path)
 $file = Get-Item -LiteralPath $Path -ErrorAction Stop
 if ($file -isnot [System.IO.FileInfo] -or $file.Length -gt 65536) { throw 'Configuration must be a local file up to 64 KiB.' }
 $json = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop
 # JsonDocument preserves duplicate property names; reject before conversion.
 $doc = [System.Text.Json.JsonDocument]::Parse($json)
 try {
  if ($doc.RootElement.ValueKind -ne [System.Text.Json.JsonValueKind]::Object) { throw 'Configuration must be a JSON object.' }
  $names = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  foreach ($property in $doc.RootElement.EnumerateObject()) {
   if (-not $names.Add($property.Name)) { throw 'Duplicate configuration field.' }
  }
 } finally { $doc.Dispose() }
 $config = ConvertFrom-Json -InputObject $json -AsHashtable -ErrorAction Stop
 Assert-SMConfiguration -Config $config
 $config
}
