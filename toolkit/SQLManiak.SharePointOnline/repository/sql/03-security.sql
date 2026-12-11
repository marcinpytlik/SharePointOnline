IF DB_NAME() <> N'SQLManiakSPOHistoryLab' THROW 51000, 'Dedicated lab database required.', 1;
GO
IF DATABASE_PRINCIPAL_ID('SMHistoryWriter') IS NULL CREATE ROLE SMHistoryWriter AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID('SMHistoryReader') IS NULL CREATE ROLE SMHistoryReader AUTHORIZATION dbo;
GRANT EXECUTE ON OBJECT::ops.TransitionLease TO SMHistoryWriter;
GRANT EXECUTE ON OBJECT::dhc.StoreReport TO SMHistoryWriter;
GRANT SELECT ON OBJECT::dhc.StatusHistory TO SMHistoryReader;
-- Lab roles deliberately tenant-wide; not a tenant isolation boundary.
-- No members created. Do not assign db_owner or direct table DML.
GO
