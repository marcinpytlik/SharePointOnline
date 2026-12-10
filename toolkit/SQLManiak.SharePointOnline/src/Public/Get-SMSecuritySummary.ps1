function Get-SMSecuritySummary {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][guid]$RunId,[Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations)
 $analysis=Get-SMPermissionsAnalysis -Configuration $Configuration -RunId $RunId -Observations $Observations
 $counts=[ordered]@{}
 foreach($status in @('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')){$counts[$status]=@($analysis.Checks | Where-Object Status -ceq $status).Count}
 [pscustomobject][ordered]@{
 SchemaVersion=1;RunId=$analysis.RunId;Source=$analysis.Source;Scope=$analysis.Scope;TenantWide=$false
 Completeness=$analysis.Completeness;ExpectedCount=$analysis.ExpectedCount;ObservedCount=$analysis.ObservedCount
 StatusCounts=$counts;CoverageCheck=$analysis.CoverageCheck
 }
}
