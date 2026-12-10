function Get-SMSearchSchemaAnalysis {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations)
 Assert-SMSearchObservations -Configuration $Configuration -Observations $Observations
 foreach($site in $Observations){foreach($m in $site.Schema){
  $status='PASS';$reason='MAPPING_DECLARED'
  if($m.Mapped -eq $false -or $m.Queryable -eq $false){$status='FAIL';$reason='MAPPING_OR_QUERYABILITY_DISABLED'}
  elseif($null -eq $m.Mapped -or $null -eq $m.Queryable -or $null -eq $m.CrawledProperty -or $null -eq $m.ManagedProperty -or $null -eq $m.Alias){$status='UNKNOWN';$reason='MAPPING_EVIDENCE_INCOMPLETE'}
  [pscustomobject]@{Url=$site.Url;Id=$m.Id;Status=$status;ReasonCode=$reason}
 }}
}
