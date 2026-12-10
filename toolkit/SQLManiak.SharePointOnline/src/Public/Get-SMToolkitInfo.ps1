function Get-SMToolkitInfo {
 [CmdletBinding()]
 param()
 [pscustomobject][ordered]@{
  Name = 'SQLManiak.SharePointOnline'
  Version = $script:ToolkitVersion
  ResultSchemaVersion = $script:ResultSchemaVersion
  Phase = '04H'
  RuntimeEnabled = $false
  PowerShellVersion = $PSVersionTable.PSVersion.ToString()
  CapturedUtc = [datetime]::UtcNow.ToString('o')
 }
}
