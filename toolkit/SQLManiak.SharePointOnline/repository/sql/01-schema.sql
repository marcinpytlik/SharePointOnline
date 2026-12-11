-- Phase05F. Run only in a dedicated, empty SQLManiakSPOHistoryLab database.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'SQLManiakSPOHistoryLab' THROW 51000, 'Dedicated lab database required.', 1;
IF TRY_CONVERT(int, SERVERPROPERTY('ProductMajorVersion')) <> 16 THROW 51001, 'SQL Server 2022 required.', 1;
IF EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped=0) THROW 51002, 'Empty lab database required; no destructive upgrade.', 1;
BEGIN TRAN;
EXEC(N'CREATE SCHEMA gov AUTHORIZATION dbo');
EXEC(N'CREATE SCHEMA ops AUTHORIZATION dbo');
EXEC(N'CREATE SCHEMA dhc AUTHORIZATION dbo');
CREATE TABLE gov.Tenant(
 TenantId uniqueidentifier NOT NULL CONSTRAINT PK_Tenant PRIMARY KEY,
 Environment varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL CONSTRAINT CK_Tenant_Lab CHECK(Environment='Lab'),
 CONSTRAINT CK_Tenant_Id CHECK(TenantId<>'00000000-0000-0000-0000-000000000000')
);
CREATE TABLE gov.PolicyRevision(
 TenantId uniqueidentifier NOT NULL, Revision int NOT NULL CHECK(Revision>0),
 CONSTRAINT PK_PolicyRevision PRIMARY KEY(TenantId,Revision),
 CONSTRAINT FK_Policy_Tenant FOREIGN KEY(TenantId) REFERENCES gov.Tenant(TenantId)
);
CREATE TABLE ops.Schedule(
 TenantId uniqueidentifier NOT NULL CONSTRAINT PK_Schedule PRIMARY KEY,
 PolicyRevision int NOT NULL, AnchorUtc datetime2(0) NOT NULL,
 IntervalMinutes int NOT NULL CHECK(IntervalMinutes BETWEEN 1 AND 10080),
 GraceMinutes int NOT NULL, LeaseSeconds int NOT NULL, TimeoutSeconds int NOT NULL,
 CONSTRAINT CK_Schedule_Ranges CHECK(GraceMinutes>=0 AND GraceMinutes<IntervalMinutes AND LeaseSeconds BETWEEN 1 AND TimeoutSeconds AND TimeoutSeconds<=86400),
 CONSTRAINT FK_Schedule_Policy FOREIGN KEY(TenantId,PolicyRevision) REFERENCES gov.PolicyRevision(TenantId,Revision)
);
CREATE TABLE ops.Run(
 TenantId uniqueidentifier NOT NULL, RunId uniqueidentifier NOT NULL,
 PolicyRevision int NOT NULL, ScheduledUtc datetime2(0) NOT NULL, StartedUtc datetime2(7) NOT NULL,
 Fence bigint NOT NULL CHECK(Fence>0), EndedUtc datetime2(7) NULL,
 State varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL,
 CONSTRAINT PK_Run PRIMARY KEY(TenantId,RunId),
 CONSTRAINT UQ_Run_Slot UNIQUE(TenantId,ScheduledUtc),
 CONSTRAINT UQ_Run_Fence UNIQUE(TenantId,Fence),
 CONSTRAINT FK_Run_Policy FOREIGN KEY(TenantId,PolicyRevision) REFERENCES gov.PolicyRevision(TenantId,Revision),
 CONSTRAINT CK_Run_State CHECK((State IN ('Active','RecoveryRequired') AND EndedUtc IS NULL) OR (State IN ('Released','Failed') AND EndedUtc>=StartedUtc)),
 CONSTRAINT CK_Run_Id CHECK(RunId<>'00000000-0000-0000-0000-000000000000')
);
CREATE TABLE ops.Lease(
 TenantId uniqueidentifier NOT NULL CONSTRAINT PK_Lease PRIMARY KEY,
 Revision bigint NOT NULL DEFAULT 0 CHECK(Revision>=0),
 Fence bigint NOT NULL DEFAULT 0,
 CONSTRAINT CK_Lease_Fence CHECK(Fence>=0 AND Fence<=Revision),
 State varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL DEFAULT 'Idle',
 RunId uniqueidentifier NULL, ExpiresUtc datetime2(7) NULL, DeadlineUtc datetime2(7) NULL,
 LastActionUtc datetime2(7) NULL, LastClaimedSlotUtc datetime2(0) NULL,
 CONSTRAINT FK_Lease_Schedule FOREIGN KEY(TenantId) REFERENCES ops.Schedule(TenantId),
 CONSTRAINT FK_Lease_Run FOREIGN KEY(TenantId,RunId) REFERENCES ops.Run(TenantId,RunId),
 CONSTRAINT CK_Lease_State CHECK((State='Idle' AND RunId IS NULL AND ExpiresUtc IS NULL AND DeadlineUtc IS NULL) OR (State IN ('Active','RecoveryRequired') AND RunId IS NOT NULL AND ExpiresUtc IS NOT NULL AND DeadlineUtc IS NOT NULL AND ExpiresUtc<=DeadlineUtc))
);
CREATE TABLE dhc.RunSummary(
 TenantId uniqueidentifier NOT NULL, RunId uniqueidentifier NOT NULL,
 AsOfUtc datetime2(7) NOT NULL, Source varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL CHECK(Source='Synthetic'),
 Execution varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL CHECK(Execution IN ('Complete','Partial')),
 Completeness varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL CHECK(Completeness IN ('Complete','Partial')),
 OverallStatus varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL CHECK(OverallStatus IN ('PASS','WARN','FAIL','UNKNOWN')),
 PayloadHash binary(32) NOT NULL, StoredUtc datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
 CONSTRAINT PK_RunSummary PRIMARY KEY(TenantId,RunId),
 CONSTRAINT FK_Summary_Run FOREIGN KEY(TenantId,RunId) REFERENCES ops.Run(TenantId,RunId)
);
CREATE TABLE dhc.SectionResult(
 TenantId uniqueidentifier NOT NULL, RunId uniqueidentifier NOT NULL,
 Section varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL CHECK(Section IN ('Inventory','Security','Storage','Metadata','Search','Audit','Drift')),
 Execution varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL CHECK(Execution IN ('Completed','Error','NotRun')),
 Completeness varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL CHECK(Completeness IN ('Complete','Partial')),
 CONSTRAINT PK_Section PRIMARY KEY(TenantId,RunId,Section),
 CONSTRAINT FK_Section_Summary FOREIGN KEY(TenantId,RunId) REFERENCES dhc.RunSummary(TenantId,RunId)
);
CREATE TABLE dhc.CheckResult(
 TenantId uniqueidentifier NOT NULL, RunId uniqueidentifier NOT NULL, Section varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL,
 CheckId varchar(80) COLLATE Latin1_General_100_CI_AS NOT NULL,
 Status varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL CHECK(Status IN ('PASS','WARN','FAIL','UNKNOWN','BLOCKED','NOT RUN')),
 ReasonCode varchar(80) COLLATE Latin1_General_100_BIN2 NOT NULL,
 CONSTRAINT PK_Check PRIMARY KEY(TenantId,RunId,CheckId),
 CONSTRAINT FK_Check_Section FOREIGN KEY(TenantId,RunId,Section) REFERENCES dhc.SectionResult(TenantId,RunId,Section),
 CONSTRAINT CK_Check_Id CHECK(CheckId COLLATE Latin1_General_100_BIN2 LIKE '[A-Za-z]%' AND CheckId COLLATE Latin1_General_100_BIN2 NOT LIKE '%[^A-Za-z0-9._-]%'),
 CONSTRAINT CK_Check_Reason CHECK(ReasonCode LIKE '[A-Z]%' AND ReasonCode NOT LIKE '%[^A-Z0-9_]%')
);
CREATE INDEX IX_Check_History ON dhc.CheckResult(TenantId,CheckId,RunId) INCLUDE(Status,Section,ReasonCode);
CREATE INDEX IX_Summary_AsOf ON dhc.RunSummary(TenantId,AsOfUtc,RunId) INCLUDE(OverallStatus,Completeness,Execution);
CREATE TABLE ops.AuditEvent(
 TenantId uniqueidentifier NOT NULL, RunId uniqueidentifier NOT NULL, Sequence int NOT NULL CHECK(Sequence BETWEEN 1 AND 10000),
 EventId uniqueidentifier NOT NULL, CapturedUtc datetime2(0) NOT NULL,
 EventType varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL, Outcome varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL,
 ReasonCode varchar(80) COLLATE Latin1_General_100_BIN2 NOT NULL, PreviousHash binary(32) NOT NULL, EventHash binary(32) NOT NULL,
 CONSTRAINT PK_AuditEvent PRIMARY KEY(TenantId,RunId,Sequence),
 CONSTRAINT UQ_AuditEvent UNIQUE(TenantId,EventId),
 CONSTRAINT FK_Audit_Run FOREIGN KEY(TenantId,RunId) REFERENCES ops.Run(TenantId,RunId)
);
CREATE TABLE ops.AuditCheckpoint(
 TenantId uniqueidentifier NOT NULL, RunId uniqueidentifier NOT NULL, Sequence int NOT NULL, HeadHash binary(32) NOT NULL,
 StoredUtc datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
 CONSTRAINT PK_Checkpoint PRIMARY KEY(TenantId,RunId,Sequence),
 CONSTRAINT FK_Checkpoint_Event FOREIGN KEY(TenantId,RunId,Sequence) REFERENCES ops.AuditEvent(TenantId,RunId,Sequence)
);
EXEC(N'CREATE VIEW dhc.StatusHistory AS SELECT c.TenantId,c.CheckId,c.RunId,s.AsOfUtc,c.Section,c.Status,c.ReasonCode,s.Completeness FROM dhc.CheckResult c JOIN dhc.RunSummary s ON s.TenantId=c.TenantId AND s.RunId=c.RunId');
COMMIT;
