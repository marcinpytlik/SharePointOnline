function Export-SMHealthReport {
 [CmdletBinding(SupportsShouldProcess)]
 param([Parameter(Mandatory)]$HealthCheck,[Parameter(Mandatory)][string]$OutputDirectory,
 [ValidateSet('JSON','CSV','HTML')][string[]]$Format=@('JSON','CSV','HTML'))
 $ErrorActionPreference='Stop'
 if($null -eq $Format -or @($Format).Count -eq 0){throw 'At least one export format is required.'}
 $report=ConvertTo-SMHealthReport -HealthCheck $HealthCheck
 if(-not [IO.Path]::IsPathFullyQualified($OutputDirectory)){throw 'An absolute output directory is required.'}
 $dir=[IO.Path]::GetFullPath($OutputDirectory)
 if(-not [IO.Directory]::Exists($dir)){throw 'Output directory must already exist.'}
 # Reject repository trees and reparse points along the entire existing ancestor chain.
 $ancestor=[IO.DirectoryInfo]::new($dir)
 while($null -ne $ancestor){
  if(($ancestor.Attributes -band [IO.FileAttributes]::ReparsePoint) -or [IO.File]::Exists([IO.Path]::Combine($ancestor.FullName,'.git')) -or [IO.Directory]::Exists([IO.Path]::Combine($ancestor.FullName,'.git'))){throw 'Repository or reparse-point output is prohibited.'}
  $ancestor=$ancestor.Parent
 }
 $payloads=[ordered]@{}
 foreach($f in $Format){
  $ext=$f.ToLowerInvariant()
  if($payloads.Contains($ext)){throw 'Duplicate export format.'}
  switch($f){
   JSON {$payloads[$ext]=ConvertTo-Json -InputObject $report -Depth 10}
   CSV {$payloads[$ext]=($report.Checks | ConvertTo-Csv -NoTypeInformation) -join [Environment]::NewLine}
   HTML {
    $encode={param($v) [Net.WebUtility]::HtmlEncode([string]$v)}
    $sb=[Text.StringBuilder]::new()
    [void]$sb.AppendLine('<!doctype html><html lang="en"><head><meta charset="utf-8"><title>SQLManiak Health Check</title><style>body{font:15px system-ui;margin:32px;color:#172033}table{border-collapse:collapse;width:100%;margin-bottom:24px}th,td{border:1px solid #ccd3dd;padding:8px;text-align:left}th{background:#edf1f5}.FAIL{color:#a51616}.WARN{color:#805400}.PASS{color:#17643b}</style></head><body>')
    [void]$sb.AppendLine('<h1>SharePoint Online Daily Health Check</h1><p>Synthetic evidence only. Tenant runtime NOT RUN.</p>')
    foreach($key in @('RunId','AsOfUtc','Execution','Completeness','OverallStatus')){[void]$sb.AppendLine(('<p><strong>{0}:</strong> {1}</p>' -f $key,(& $encode $report.$key)))}
    [void]$sb.AppendLine('<h2>Executive summary</h2><table><tr><th>Status</th><th>Count</th></tr>')
    foreach($key in $report.StatusCounts.Keys){[void]$sb.AppendLine(('<tr><td>{0}</td><td>{1}</td></tr>' -f (& $encode $key),$report.StatusCounts[$key]))}
    [void]$sb.AppendLine('</table><h2>Sections</h2><table><tr><th>Name</th><th>Execution</th><th>Completeness</th><th>Checks</th></tr>')
    foreach($s in $report.Sections){[void]$sb.AppendLine(('<tr><td>{0}</td><td>{1}</td><td>{2}</td><td>{3}</td></tr>' -f (& $encode $s.Name),(& $encode $s.Execution),(& $encode $s.Completeness),$s.CheckCount))}
    [void]$sb.AppendLine('</table><h2>Diagnostic checks</h2><table><tr><th>Section</th><th>Check ID</th><th>Status</th><th>Reason</th></tr>')
    foreach($c in $report.Checks){[void]$sb.AppendLine(('<tr><td>{0}</td><td>{1}</td><td>{2}</td><td>{3}</td></tr>' -f (& $encode $c.Section),(& $encode $c.CheckId),(& $encode $c.Status),(& $encode $c.ReasonCode)))}
    [void]$sb.AppendLine('</table></body></html>');$payloads[$ext]=$sb.ToString()
   }
  }
 }
 $paths=[ordered]@{}
 foreach($ext in $payloads.Keys){
  $path=[IO.Path]::Combine($dir,('SM-DHC-'+$report.RunId+'.'+$ext))
  if([IO.File]::Exists($path) -or [IO.Directory]::Exists($path)){throw 'Export target already exists.'}
  $paths[$ext]=$path
 }
 if(-not $PSCmdlet.ShouldProcess($dir,'Create health report files')){return}
 $created=[System.Collections.Generic.List[string]]::new()
 try{
  foreach($ext in $paths.Keys){
   $stream=[IO.File]::Open($paths[$ext],[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
   $created.Add($paths[$ext])
   try{
    $bytes=[Text.UTF8Encoding]::new($false).GetBytes($payloads[$ext])
    $stream.Write($bytes,0,$bytes.Length)
   }finally{$stream.Dispose()}
  }
 }catch{
  foreach($path in $created){try{[IO.File]::Delete($path)}catch{Write-Warning 'Export cleanup failed; inspect output directory.'}}
  throw
 }
 foreach($ext in $paths.Keys){[pscustomobject]@{RunId=$report.RunId;Format=$ext.ToUpperInvariant();Path=$paths[$ext];SHA256=(Get-FileHash -LiteralPath $paths[$ext] -Algorithm SHA256).Hash.ToLowerInvariant()}}
}
