SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'SQLManiakSPOHistoryLab' THROW 51100,'Dedicated lab required.',1;
DECLARE @tenant uniqueidentifier='$(TenantId)',@run uniqueidentifier='$(WorkerRunId)',@reason varchar(40),@slot datetime2(0),@gate datetime2(7)='$(GateUtc)';
SELECT @slot=AnchorUtc FROM ops.Schedule WHERE TenantId=@tenant;
IF @slot IS NULL OR @slot<>@gate THROW 51102,'Worker barrier differs from persisted schedule anchor.',1;
-- Both sessions arrive at a shared UTC barrier before executing the procedure.
IF SYSUTCDATETIME()>=@gate THROW 51102,'Worker arrived after barrier; retry with new test tenants.',1;
SELECT CONCAT('WORKER_READY|',@@SPID,'|',CONVERT(varchar(36),@run)) AS Evidence;
WHILE SYSUTCDATETIME()<@gate WAITFOR DELAY '00:00:00.050';
SELECT CONCAT('WORKER_TIMING|',@@SPID,'|',CONVERT(varchar(33),SYSUTCDATETIME(),126),'|',CONVERT(varchar(19),@slot,126)) AS Evidence;
EXEC ops.TransitionLease @tenant,0,'Acquire',@run,NULL,@slot,@reason OUTPUT;
IF ISNULL(@reason,'') NOT IN ('LEASE_ACQUIRED','REVISION_CONFLICT') THROW 51103,'Unexpected race result.',1;
SELECT CONCAT('WORKER_RESULT|',@@SPID,'|',@reason,'|',CONVERT(varchar(36),@run)) AS Evidence;
