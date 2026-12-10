function Get-SM04DTestCases {
 @(
 @{Name='MissingSite';Expected='UNKNOWN';Mutate={param($d) ,@($d[0])}},
 @{Name='Empty';Expected='UNKNOWN';Mutate={param($d) ,@()}},
 @{Name='IncompletePermissions';Expected='UNKNOWN';Mutate={param($d) $d[0].PermissionsComplete=$false;,$d}},
 @{Name='IncompleteLinks';Expected='UNKNOWN';Mutate={param($d) $d[0].LinksComplete=$false;,$d}},
 @{Name='Group';Expected='UNKNOWN';Mutate={param($d) $d[0].Permissions[0].PrincipalKind='Group';,$d}},
 @{Name='UnknownRole';Expected='UNKNOWN';Mutate={param($d) $d[0].Permissions[0].Role='CustomRole';,$d}},
 @{Name='UnknownLink';Expected='UNKNOWN';Mutate={param($d) $d[0].Links[0].Active=$null;,$d}},
 @{Name='Conflict';Expected='UNKNOWN';Mutate={param($d) $d[0].TenantSharingCapability='Disabled';,$d}},
 @{Name='Foreign';Expected='REJECT';Mutate={param($d) $d[0].Url='https://other.sharepoint.com/sites/LAB55238-IT';,$d}},
 @{Name='DuplicateSite';Expected='REJECT';Mutate={param($d) ,@($d[0],$d[0])}},
 @{Name='DuplicateAssignment';Expected='REJECT';Mutate={param($d) $d[0].Permissions=@($d[0].Permissions[0],$d[0].Permissions[0]);,$d}},
 @{Name='DuplicateLink';Expected='REJECT';Mutate={param($d) $d[0].Links=@($d[0].Links[0],$d[0].Links[0]);,$d}},
 @{Name='BadBoolean';Expected='REJECT';Mutate={param($d) $d[0].LinksComplete='true';,$d}},
 @{Name='BadPrincipal';Expected='REJECT';Mutate={param($d) $d[0].Permissions[0].PrincipalId='user@example.com';,$d}}
 )
}
