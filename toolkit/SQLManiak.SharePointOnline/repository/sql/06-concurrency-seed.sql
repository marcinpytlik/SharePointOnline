SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'SQLManiakSPOHistoryLab' THROW 51100,'Dedicated lab required.',1;
DECLARE @tenant uniqueidentifier='$(TenantId)',@expiryTenant uniqueidentifier='$(ExpiryTenantId)';
IF @tenant=@expiryTenant OR @tenant='11111111-1111-4111-8111-111111111111' OR @expiryTenant='11111111-1111-4111-8111-111111111111' THROW 51101,'Separate test tenants required.',1;
-- Anchor and worker barrier share the same exact UTC second.
DECLARE @anchor datetime2(0)=CONVERT(datetime2(0),DATEADD(second,30,SYSUTCDATETIME()));
BEGIN TRAN;
INSERT gov.Tenant VALUES(@tenant,'Lab'),(@expiryTenant,'Lab');
INSERT gov.PolicyRevision VALUES(@tenant,1),(@expiryTenant,1);
INSERT ops.Schedule VALUES(@tenant,1,@anchor,2,1,120,240),(@expiryTenant,1,@anchor,2,1,3,60);
INSERT ops.Lease(TenantId) VALUES(@tenant),(@expiryTenant);
COMMIT;
PRINT 'PASS Phase05F.3 isolated test tenants seeded';
SELECT CONVERT(varchar(19),@anchor,126) AS GateUtc;
