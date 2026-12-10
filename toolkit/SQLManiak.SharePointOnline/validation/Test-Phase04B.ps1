#Requires -Version 7.4
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Test-Phase04A.ps1')
$root=Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'src/SQLManiak.SharePointOnline.psd1') -Force
$temp=Join-Path ([IO.Path]::GetTempPath()) ('SM04B-'+[guid]::NewGuid().ToString())
[void](New-Item -ItemType Directory -Path $temp)
try {
 $path=Join-Path $root 'config/lab.example.json'
 $c=Import-SMConfiguration -Path $path
 $run=[guid]::NewGuid()
 $names=@(Get-Command -Module SQLManiak.SharePointOnline | Select-Object -ExpandProperty Name | Sort-Object)
 if (@('Get-SMProviderPreflight','Get-SMToolkitInfo','Import-SMConfiguration','New-SMCheckResult','New-SMConnectionPlan','Test-SMSiteScope' | Where-Object { $_ -notin $names }).Count -ne 0) {throw 'Unexpected exports.'}
 Write-Host 'PASS Phase04B required public exports: 6/6'
 foreach($site in $c.ApprovedSites){if(-not(Test-SMSiteScope -Configuration $c -SiteUrl $site)){throw 'Approved scope rejected.'}}
 $site=$c.ApprovedSites[0]
 # Array expressions explicitly parenthesized below to avoid comma/operator ambiguity.
 $denied=@(($site+'/'),($site+'/child'),($site+'?x=1'),($site+'#x'),($site.Replace('https:','http:')),($site.Replace('.sharepoint.com','.sharepoint.com.evil.example')),($site.Replace('/sites/','/teams/')),($site.Replace('LAB55238','lab55238')))
 foreach($target in $denied){if(Test-SMSiteScope -Configuration $c -SiteUrl $target){throw 'Scope expansion accepted.'}}
 Write-Host 'PASS Phase04B site scope: 2 allowed; 8 denied'
 $cases=@('Schema','Guid','Environment','Unknown','Duplicate','ForeignSite','EmptySites','DuplicateSite','NonString')
 foreach($case in $cases){
  $bad=Import-SMConfiguration -Path $path
  switch($case){
   Schema {$bad.SchemaVersion=2}
   Guid {$bad.TenantId='invalid'}
   Environment {$bad.Environment='Production'}
   Unknown {$bad['Secret']='synthetic'}
   ForeignSite {$bad.ApprovedSites=@('https://other.sharepoint.com/sites/LAB55238-X')}
   EmptySites {$bad.ApprovedSites=@()}
   DuplicateSite {$bad.ApprovedSites=@($site,$site)}
   NonString {$bad.ClientId=12}
  }
  $json=ConvertTo-Json -InputObject $bad -Depth 5
  if($case -eq 'Duplicate'){$json='{"SchemaVersion":1,"SchemaVersion":1}'}
  $badPath=Join-Path $temp ($case+'.json')
  Set-Content -LiteralPath $badPath -Value $json -Encoding utf8
  $rejected=$false
  try{$null=Import-SMConfiguration -Path $badPath}catch{$rejected=$true}
  if(-not $rejected){throw "Invalid configuration accepted: $case"}
 }
 Write-Host 'PASS Phase04B negative configurations: 9/9'
 foreach($provider in @('PnP','SPO','Graph','EXO')){
  $params=@{Configuration=$c;Provider=$provider;RunId=$run;IdentityAlias='LAB-A'}
  if($provider -eq 'PnP'){$params.SiteUrl=$site}
  $plan=New-SMConnectionPlan @params
  if($plan.RuntimeEnabled -ne $false -or $plan.Status -cne 'NOT RUN' -or $plan.RunId -cne $run.ToString('D') -or $plan.TenantId -cne $c.TenantId){throw "Invalid plan: $provider"}
  $preflight=Get-SMProviderPreflight -Provider $provider -MinimumVersion ([version]'999.0')
  if($preflight.Status -cne 'BLOCKED'){throw "Unexpected preflight: $provider"}
 }
 Write-Host 'PASS Phase04B offline provider plans: 4/4'
 Write-Host 'PASS Phase04B dependency gates: 4/4'
}finally{
 Remove-Item -LiteralPath $temp -Recurse -Force
 Remove-Module SQLManiak.SharePointOnline -ErrorAction SilentlyContinue
}
Write-Host 'PASS Phase04B configuration and connection planning (offline only); tenant runtime NOT RUN.'
