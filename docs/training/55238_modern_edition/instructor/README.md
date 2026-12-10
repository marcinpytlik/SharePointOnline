# Instructor Edition – Phase 02 (draft)

Publiczna warstwa metodyczna autorskiego kursu. Nie jest miejscem na poufne notatki, klucze odpowiedzi do egzaminów ani dane klientów. Materiały wymagające ograniczenia dostępu będą utrzymywane w osobnym prywatnym repozytorium lub lokalnie poza tym repo; nie utworzono jeszcze takiego repozytorium.

## Jak korzystać
1. [Plan zajęć](architecture/Delivery_Plan.md) – harmonogram i zależności.
2. [Architektura referencyjna](architecture/Reference_Architecture.md) – model tenantowy.
3. [Szablon modułu](templates/Module.md) i [szablon demonstracji](templates/Demo.md).
4. [Macierz pokrycia](architecture/Traceability.md).
5. [Standard licencjonowania i źródeł](licensing/Verification_Standard.md).
6. [Bramki jakości](../validation/Phase02A_Acceptance.md).

W kolejnych etapach 02B–02J powstaną publiczne przewodniki techniczne; prywatne wskazówki prowadzącego i rozwiązania oceniane należy przechowywać oddzielnie. Phase 02K to przegląd. Zaliczenie 02A nie oznacza wykonania demonstracji.

## Phase 02B – M01

- [Wykład M01](modules/M01_Microsoft365_Administration.md)
- [Service Health](demonstrations/DEMO-M01-01_ServiceHealth.md)
- [Inventory](demonstrations/DEMO-M01-02_Inventory.md)
- [Runbook](troubleshooting/M01_Runbook.md)
- [Odbiór](../validation/Phase02B_Acceptance.md)

## Phase 02C – M02

- [Wykład M02](modules/M02_Sites_Hubs_Permissions.md)
- [Hub i portal](demonstrations/DEMO-M02-01_Hub.md)
- [ACL i sharing](demonstrations/DEMO-M02-02_Permissions.md)
- [Odzyskiwanie](demonstrations/DEMO-M02-03_Restore.md)
- [Runbook](troubleshooting/M02_Runbook.md)
- [Odbiór](../validation/Phase02C_Acceptance.md)

## Phase 02D – M03

- [Wykład M03](modules/M03_UserProfiles_OneDrive.md)
- [Profile i targeting](demonstrations/DEMO-M03-01_Profiles_Targeting.md)
- [OneDrive storage](demonstrations/DEMO-M03-02_OneDrive_Storage.md)
- [Offboarding](demonstrations/DEMO-M03-03_Offboarding.md)
- [Runbook](troubleshooting/M03_Runbook.md)
- [Odbiór](../validation/Phase02D_Acceptance.md)

## Phase 02E – M04

- [Wykład M04](modules/M04_DataIntegration_Automation.md)
- [Lists](demonstrations/DEMO-M04-01_Lists.md)
- [Approvals](demonstrations/DEMO-M04-02_Approvals.md)
- [Governance i DLP/ACP](demonstrations/DEMO-M04-03_Governance.md)
- [Matryca licencji i governance](licensing/M04_Governance_Matrix.md)
- [Runbook](troubleshooting/M04_Runbook.md)
- [Odbiór](../validation/Phase02E_Acceptance.md)

## Phase 02F – M05

- [Wykład M05](modules/M05_Taxonomy_ManagedMetadata.md)
- [Term Store](demonstrations/DEMO-M05-01_TermStore.md)
- [Content Types](demonstrations/DEMO-M05-02_ContentTypes.md)
- [Propagacja](demonstrations/DEMO-M05-03_Propagation.md)
- [Przegląd istniejących skryptów](architecture/M05_Legacy_Review.md)
- [Runbook](troubleshooting/M05_Runbook.md)
- [Odbiór](../validation/Phase02F_Acceptance.md)

## Phase 02G – M06

- [Wykład M06](modules/M06_MicrosoftSearch.md)
- [Search i KeyQL](demonstrations/DEMO-M06-01_Search_KeyQL.md)
- [Search Schema](demonstrations/DEMO-M06-02_SearchSchema.md)
- [Security Trimming](demonstrations/DEMO-M06-03_SecurityTrimming.md)
- [Runbook](troubleshooting/M06_Runbook.md)
- [Odbiór](../validation/Phase02G_Acceptance.md)

## Phase 02H – M07

- [Wykład M07](modules/M07_SPFx_AppManagement.md)
- [App Catalog](demonstrations/DEMO-M07-01_AppCatalog.md)
- [API Permissions](demonstrations/DEMO-M07-02_ApiPermissions.md)
- [Application Lifecycle](demonstrations/DEMO-M07-03_Lifecycle.md)
- [Macierz migracji](architecture/M07_Legacy_Migration.md)
- [Runbook](troubleshooting/M07_Runbook.md)
- [Odbiór](../validation/Phase02H_Acceptance.md)

## Phase 02I – M08

- [Wykład M08](modules/M08_Purview_InformationGovernance.md)
- [Retention Design](demonstrations/DEMO-M08-01_RetentionDesign.md)
- [Audit](demonstrations/DEMO-M08-02_Audit.md)
- [DLP Simulation](demonstrations/DEMO-M08-03_DLPSimulation.md)
- [Macierz licencji](licensing/M08_Purview_Matrix.md)
- [Runbook](troubleshooting/M08_Runbook.md)
- [Odbiór](../validation/Phase02I_Acceptance.md)

## Phase 02J – M09

- [Wykład M09](modules/M09_OperationalAdministration.md)
- [Baseline](demonstrations/DEMO-M09-01_Baseline.md)
- [Restore](demonstrations/DEMO-M09-02_Restore.md)
- [Daily Health Check](demonstrations/DEMO-M09-03_DailyHealthCheck.md)
- [Runbook](troubleshooting/M09_Runbook.md)
- [Odbiór](../validation/Phase02J_Acceptance.md)

## Phase 02K – Release review

- [Static review and outstanding gates](../validation/Phase02K_Review.md)
- [Syntax regression](../validation/Test-Phase02Syntax.ps1)

Documentation draft; tenant validation pending. Do not treat as production-ready tooling.
