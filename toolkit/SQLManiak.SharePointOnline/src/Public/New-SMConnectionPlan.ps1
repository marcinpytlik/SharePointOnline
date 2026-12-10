function New-SMConnectionPlan {
 [CmdletBinding()]
 param(
 [Parameter(Mandatory)][System.Collections.IDictionary]$Configuration,
 [Parameter(Mandatory)][ValidateSet('PnP','SPO','Graph','EXO')][string]$Provider,
 [Parameter(Mandatory)][guid]$RunId,
 [Parameter(Mandatory)][string]$IdentityAlias,
 [string]$SiteUrl
 )
 Assert-SMConfiguration -Config $Configuration
 if ($RunId -eq [guid]::Empty -or $IdentityAlias -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,39}$') { throw 'Invalid run or identity alias.' }
 if ($Provider -eq 'PnP') {
  if (-not $SiteUrl -or -not (Test-SMSiteScope -Configuration $Configuration -SiteUrl $SiteUrl)) { throw 'Site outside approved scope.' }
 } elseif ($PSBoundParameters.ContainsKey('SiteUrl')) { throw 'SiteUrl is supported only for PnP plan.' }
 [pscustomobject][ordered]@{
  SchemaVersion=1;RunId=$RunId.ToString('D');Provider=$Provider;TenantId=$Configuration.TenantId
  ClientId=if($Provider -in @('PnP','Graph')){$Configuration.ClientId}else{$null}
  Target= switch ($Provider) {
   'PnP' {$SiteUrl}
   'SPO' {'https://' + $Configuration.TenantName + '-admin.sharepoint.com'}
   'Graph' {$Configuration.TenantId}
   'EXO' {$Configuration.TenantName + '.onmicrosoft.com'}
  }
  IdentityAlias=$IdentityAlias;Authentication='DelegatedInteractive';Status='NOT RUN';RuntimeEnabled=$false
 }
}
