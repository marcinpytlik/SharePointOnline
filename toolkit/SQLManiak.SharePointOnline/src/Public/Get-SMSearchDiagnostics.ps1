function Get-SMSearchDiagnostics {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,[Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.IDictionary[]]$Observations)
 Assert-SMSearchObservations -Configuration $Configuration -Observations $Observations
 foreach($site in $Observations){foreach($p in $site.Probes){
  $status='UNKNOWN';$reason='PROBE_EVIDENCE_INCOMPLETE'
  if($p.Direct -ceq 'DENY' -and ($p.FileQuery -ceq 'FOUND' -or $p.PropertyQuery -ceq 'FOUND')){$status='FAIL';$reason='SEARCH_RESULT_WITH_DIRECT_DENIAL'}
  elseif($p.Direct -cne 'UNKNOWN' -and $p.Direct -cne $p.ExpectedAccess){$status='FAIL';$reason='DIRECT_ACCESS_MISMATCH'}
  elseif($p.ExpectedAccess -ceq 'ALLOW' -and $p.Direct -ceq 'ALLOW' -and $p.Complete){
   if($p.FileQuery -ceq 'NOT_FOUND'){$status='WARN';$reason='CHECK_INDEX_QUERY_AND_SCOPE'}
   elseif($p.FileQuery -ceq 'FOUND' -and $p.PropertyQuery -ceq 'NOT_FOUND'){$status='WARN';$reason='CHECK_MAPPING_AND_INDEX'}
   elseif($p.FileQuery -ceq 'FOUND' -and $p.PropertyQuery -ceq 'FOUND'){$status='PASS';$reason='AUTHORIZED_SEARCH_POSITIVE_CONTROL'}
  }
  elseif($p.ExpectedAccess -ceq 'DENY' -and $p.Direct -ceq 'DENY' -and $p.Complete -and $p.FileQuery -ceq 'NOT_FOUND' -and $p.PropertyQuery -ceq 'NOT_FOUND'){
   $positive=@($site.Probes | Where-Object {$_.Actor -ceq 'A' -and $_.DocumentId -ceq $p.DocumentId -and $_.Direct -ceq 'ALLOW' -and $_.FileQuery -ceq 'FOUND' -and $_.PropertyQuery -ceq 'FOUND' -and $_.Complete})
   $actorControl=@($site.Probes | Where-Object {$_.Actor -ceq $p.Actor -and $_.DocumentId -ceq 'Public' -and $_.Direct -ceq 'ALLOW' -and $_.FileQuery -ceq 'FOUND' -and $_.PropertyQuery -ceq 'FOUND' -and $_.Complete})
   if($positive.Count -eq 1 -and $actorControl.Count -eq 1){$status='PASS';$reason='CONTROLLED_TRIMMING_OBSERVATION'}
   else{$reason='POSITIVE_CONTROL_MISSING'}
  }
  [pscustomobject]@{Url=$site.Url;Id=$p.Id;DocumentId=$p.DocumentId;Actor=$p.Actor;Status=$status;ReasonCode=$reason}
 }}
}
