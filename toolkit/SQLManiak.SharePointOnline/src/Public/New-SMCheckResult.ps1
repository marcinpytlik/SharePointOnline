function New-SMCheckResult {
 [CmdletBinding()]
 param(
  [Parameter(Mandatory)][guid]$RunId,
  [Parameter(Mandatory)][ValidatePattern('^[A-Za-z][A-Za-z0-9._-]{0,79}$')][string]$CheckId,
  [Parameter(Mandatory)][ValidateSet('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')][string]$Status,
  [Parameter(Mandatory)][ValidatePattern('^[A-Z][A-Z0-9_]{0,79}$')][string]$ReasonCode,
  [ValidateRange(0,2147483647)][int]$DurationMs = 0
 )
 if ($ReasonCode -cnotmatch '^[A-Z][A-Z0-9_]{0,79} [guid]::Empty) { throw 'RunId must not be empty.' }
 [pscustomobject][ordered]@{
  SchemaVersion = $script:ResultSchemaVersion
  RunId = $RunId.ToString('D')
  CheckId = $CheckId
  Status = $Status.ToUpperInvariant()
  ReasonCode = $ReasonCode
  CapturedUtc = [datetime]::UtcNow.ToString('o')
  DurationMs = $DurationMs
 }
}
) { throw 'ReasonCode must be uppercase.' }
 if ($RunId -eq [guid]::Empty) { throw 'RunId must not be empty.' }
 [pscustomobject][ordered]@{
  SchemaVersion = $script:ResultSchemaVersion
  RunId = $RunId.ToString('D')
  CheckId = $CheckId
  Status = $Status.ToUpperInvariant()
  ReasonCode = $ReasonCode
  CapturedUtc = [datetime]::UtcNow.ToString('o')
  DurationMs = $DurationMs
 }
}
