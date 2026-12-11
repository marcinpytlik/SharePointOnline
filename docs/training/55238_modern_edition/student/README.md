# Student Edition – MS-55238 Modern Edition

Autorski kurs po polsku, 3 dni, 21 godzin zegarowych netto. Materiały publiczne, bez danych klientów, sekretów i kluczy oceniania. Phase 03A–03K: fundament, LAB00–LAB09 i Capstone są gotowe jako instrukcje; Phase 03L: przegląd techniczny i końcowa regresja offline PASS (test użytkownika po hotfix 2f1e272). Runtime NOT RUN.

## Instrukcje krok po kroku (Phase 03M)

Wszystkie LAB00–LAB09 i CAPSTONE mają sekcję **Instrukcja wykonawcza krok po kroku – Phase 03M**. Przeczytaj najpierw wymagania i STOP, następnie wykonaj Exercises; bloki poleceń w pierwotnej części pozostają obowiązujące. Nie wykonuj obu części jako dwóch osobnych przebiegów. [Standard instrukcji](architecture/Lab_Manual_Standard.md) · [Walidacja Phase03M](../validation/Test-Phase03M.ps1) · [Odbiór](../validation/Phase03M_Acceptance.md). Phase 03M local structural acceptance PASS (f8b7ea6); runtime NOT RUN.

## Zacznij tutaj
1. [Środowisko](00_Environment.md), [role](architecture/Role_Matrix.md) i [reguły bezpieczeństwa](00_Safety.md).
2. [LAB00 – Preflight](labs/LAB00_Preflight.md).
3. [Plan laboratoriów](architecture/Lab_Map.md), [rejestr zasobów](architecture/Resource_Registry.md).
4. [Dane syntetyczne](data/README.md).
5. [Zasady dowodów i zaliczenia](assessment/Assessment_Standard.md).
6. [Szablon raportu uczestnika](templates/Evidence.md), [cleanup](00_Cleanup.md).

Prowadzący potwierdza dostępność licencji i funkcji; uczestnik nie nadaje sobie ról. Brak funkcji oznacza BLOCKED, nie PASS. Tabletop oceniany osobno. Nie uruchamiaj niezweryfikowanych skryptów Instructor Edition na produkcji.

## Dzień 1 – laboratoria

- [LAB00 – Preflight](labs/LAB00_Preflight.md) – 15 min.
- [LAB01 – Microsoft 365 Administration](labs/LAB01_Microsoft365_Administration.md) – 30 min; [alternatywa offline](scenarios/LAB01_Offline.md).

- [LAB02 – Sites, Hubs & Permissions](labs/LAB02_Sites_Hubs_Permissions.md) – 55 min; [alternatywa offline](scenarios/LAB02_Offline.md).

- [LAB03 – User Profiles & OneDrive](labs/LAB03_UserProfiles_OneDrive.md) – 35 min; [alternatywa offline](scenarios/LAB03_Offline.md), [offboarding](scenarios/LAB03_Offboarding.md).

## Dzień 2 – laboratoria

- [LAB04 – Data Integration & Automation](labs/LAB04_DataIntegration_Automation.md) – 45 min; [alternatywa offline](scenarios/LAB04_Offline.md), [projekt flow](scenarios/LAB04_FlowDesign.md).

- [LAB05 – Taxonomy & Managed Metadata](labs/LAB05_Taxonomy_ManagedMetadata.md) – 35 min; [alternatywa offline](scenarios/LAB05_Offline.md).

- [LAB06 – Microsoft Search](labs/LAB06_MicrosoftSearch.md) – 30 min; [alternatywa offline](scenarios/LAB06_Offline.md).

- [LAB07 – SPFx & App Management](labs/LAB07_SPFx_AppManagement.md) – 40 min; [alternatywa offline](scenarios/LAB07_Offline.md). Pakiety sppkg nie są dostarczone.

## Dzień 3 – laboratoria

- [LAB08 – Microsoft Purview](labs/LAB08_Purview_InformationGovernance.md) – 55 min; [alternatywa offline](scenarios/LAB08_Offline.md). Bez aktywowania retencji, hold i enforcement DLP.

- [LAB09 – Operational Administration](labs/LAB09_OperationalAdministration.md) – 40 min; [alternatywa offline](scenarios/LAB09_Offline.md).

- [CAPSTONE – Enterprise IT Portal](labs/CAPSTONE_EnterpriseITPortal.md) – 90 min; [alternatywa offline](scenarios/CAPSTONE_Offline.md), [rubryka](assessment/Capstone_Rubric.md), [handover](templates/Capstone_Handover.md).

## Walidacja lokalna
Uruchom [Test-Phase03Regression.ps1](../validation/Test-Phase03Regression.ps1) z PowerShell. Offline, bez logowania. Test nie potwierdza dostępności usług.

[Przegląd 03L](../validation/Phase03L_Review.md) · [Runtime readiness](../validation/Phase03L_Runtime_Readiness.md) · [Test-Phase03L.ps1](../validation/Test-Phase03L.ps1).

## Phase 03N – materiały praktyczne

[Generator dokumentów i arkusza](assets/README.md) · [Budowa flow](assets/powerautomate/Build-Flow.md) · [SPFx](assets/spfx/README.md) · [Runbook prowadzącego](../instructor/architecture/Phase03N_Provisioning.md) · [Walidacja](../validation/Test-Phase03N.ps1). Wygeneruj pliki przed zajęciami; pakiety SPFx i flow wymagają osobnego przygotowania. Phase03N local acceptance pending.

## Phase 03O – paczki dla uczestników

[Dystrybucja Student Edition](distribution/README.md) – generuj wszystkie 11 ZIP lub pojedynczy LAB, bez klonowania repozytorium przez uczestnika. [Walidacja paczek](../validation/Test-Phase03O.ps1). Phase03O local packaging acceptance PASS (bb01c86, 2026-12-11); 11/11 ZIP, single LAB and no overwrite. Runtime NOT RUN. [Odbiór](../validation/Phase03O_Acceptance.md).
