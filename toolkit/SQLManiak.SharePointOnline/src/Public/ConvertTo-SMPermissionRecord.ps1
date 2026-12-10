function ConvertTo-SMPermissionRecord {
 [CmdletBinding()]
 param([Parameter(Mandatory)][System.Collections.IDictionary]$Observation)
 foreach($key in @('ResourceId','PrincipalId','PrincipalKind','Role','Inherited')){
  if(-not (@($Observation.Keys) -ccontains $key)){throw "Missing permission field: $key"}
 }
 foreach($key in @('ResourceId','PrincipalId')){
  if($Observation[$key] -isnot [string] -or $Observation[$key] -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_-]{0,79}$'){throw "Invalid symbolic identifier: $key"}
 }
 foreach($key in @('PrincipalKind','Role')){
  if($null -ne $Observation[$key] -and ($Observation[$key] -isnot [string] -or $Observation[$key] -cnotmatch '^[A-Za-z][A-Za-z0-9_-]{0,79}$')){throw "Invalid permission field: $key"}
 }
 if($null -ne $Observation.Inherited -and $Observation.Inherited -isnot [bool]){throw 'Invalid inheritance flag.'}
 [pscustomobject][ordered]@{
  ResourceId=$Observation.ResourceId;PrincipalId=$Observation.PrincipalId;PrincipalKind=$Observation.PrincipalKind
  Role=$Observation.Role;Inherited=$Observation.Inherited
  Known=($Observation.PrincipalKind -cin @('Internal','External','Group') -and $Observation.Role -cin @('Read','Edit','FullControl','Contribute','LimitedAccess') -and $null -ne $Observation.Inherited)
 }
}
