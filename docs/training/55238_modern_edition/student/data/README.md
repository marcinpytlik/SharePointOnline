# Syntetyczne dane

PurchaseRequests.csv to dane do ręcznego wprowadzenia do listy, nie gotowy import schematu ani przepływ. Kwoty w PLN: 300, 1000, 2500, 5000; wartości Status=New. Zatwierdzający pochodzi z zatwierdzonej konfiguracji labu, nie z pliku. DepartmentTerms.csv to propozycja słownika Closed, nie skrypt modyfikujący Term Store. Nie zmieniaj nazw wewnętrznych istniejących kolumn. Dane nie zawierają realnych kont.

Dla LAB06 utwórz dwa syntetyczne dokumenty Word zgodnie z instrukcją M06 (nie zmieniaj rozszerzenia txt na docx). Dla LAB08 użyj wyłącznie znacznika LAB55238-M08-DLP-TEST, bez prawdziwych danych wrażliwych. Dla LAB09 utwórz M09Recovery.txt i zapisz kontrolny hash. Pakiety SPFx nie są częścią tego etapu.

## LAB01 – raporty offline

- [LAB01_ServiceHealth.csv](LAB01_ServiceHealth.csv): syntetyczny raport trzech usług.
- [LAB01_SiteInventory.csv](LAB01_SiteInventory.csv): syntetyczny raport zagregowany wg Template, bez URL i danych użytkowników.

Użyj ich w [scenariuszu offline](../scenarios/LAB01_Offline.md), nie przedstawiaj jako wyników rzeczywistego tenantu.

## LAB02 – dane offline

- [Access Matrix](LAB02_AccessMatrix.csv): 18 oczekiwań A/B, nie wyniki testów runtime.
- [Sharing Cases](LAB02_SharingCases.csv): cztery syntetyczne konfiguracje tenant/site.
- [Tabletop LAB02](../scenarios/LAB02_Offline.md).

## LAB03 – dane offline

- [OneDrive Storage](LAB03_OneDriveStorage.csv): trzy próbki syntetycznego raportu D30, bajty; nie sumować dni.
- [Access Matrix](LAB03_AccessMatrix.csv): dziesięć oczekiwanych obserwacji targeting i sharing.
- [Tabletop LAB03](../scenarios/LAB03_Offline.md), [Offboarding](../scenarios/LAB03_Offboarding.md).

## LAB04 – kontrakt i testy

- [List Contract](LAB04_ListContract.csv): pięć pól szkoleniowych; internal names należy zweryfikować w rzeczywistej liście.
- [Test Cases](LAB04_TestCases.csv): dziesięć oczekiwań, sześć kandydatów runtime i cztery tabletop. Reconcile jest wynikiem diagnostycznym, nie wartością RequestStatus.
- [PurchaseRequests](PurchaseRequests.csv) pozostaje bez zmian; [Tabletop LAB04](../scenarios/LAB04_Offline.md).

## LAB05 – taksonomia i propagacja

- [Metadata Contract](LAB05_MetadataContract.csv): trzy pola, symboliczne klucze zamiast GUID.
- [Propagation Matrix](LAB05_PropagationMatrix.csv): 24 oczekiwania V1/V2 po zakończeniu propagacji.
- [Document Fixtures](LAB05_DocumentFixtures.csv): trzy definicje dokumentów, w tym dwa do LAB06. Nie są gotowymi plikami DOCX.
- [Tabletop LAB05](../scenarios/LAB05_Offline.md). DepartmentTerms.csv bez zmian.

## LAB06 – wyszukiwanie

- [Query Cases](LAB06_QueryCases.csv): sześć zapytań KeyQL z placeholderem TENANT.
- [Schema Contract](LAB06_SchemaContract.csv): mapowanie symboliczne, nie rzeczywista konfiguracja.
- [Security Matrix](LAB06_SecurityMatrix.csv): osiem oczekiwań A/B zgodnych z LAB05.
- [Diagnostic Cases](LAB06_DiagnosticCases.csv): sześć decyzji diagnostycznych; [Tabletop LAB06](../scenarios/LAB06_Offline.md).

## LAB07 – SPFx

- [Package Contract](LAB07_PackageContract.csv): trzy symboliczne wersje, nie rzeczywiste pakiety.
- [Lifecycle Matrix](LAB07_LifecycleMatrix.csv): osiem oczekiwań wdrożenia i powrotu.
- [API Review](LAB07_ApiReview.csv): cztery scenariusze bez nadawania zgód.
- [Legacy Migration](LAB07_LegacyMigration.csv): cztery wzorce migracji; [Tabletop LAB07](../scenarios/LAB07_Offline.md).

## LAB08 – Microsoft Purview

- [Governance](LAB08_GovernanceCases.csv): sześć decyzji klasyfikacji, hold i PHL.
- [Retention](LAB08_RetentionCases.csv): pięć scenariuszy; lata to dane szkoleniowe, nie wymagania prawne.
- [DLP](LAB08_DlpCases.csv): cztery oczekiwania, tylko simulation może być obserwowana runtime.
- [Audit summary](LAB08_AuditSummary.csv): trzy agregaty syntetyczne, 8 zwróconych rekordów, 1 poza zakresem, 1 duplikat, 6 unikatowych dopasowań. Nie sumować powtarzanych liczników.
- [Audit diagnostics](LAB08_AuditCases.csv): pięć decyzji; [Tabletop LAB08](../scenarios/LAB08_Offline.md).

## LAB09 – administracja operacyjna

- [Baseline](LAB09_Baseline.json) i [Current](LAB09_Current.json): syntetyczne snapshoty, bez połączenia do hosta.
- [Drift](LAB09_DriftCases.csv), [Health](LAB09_HealthCases.csv): oczekiwania konfiguracji i progów szkoleniowych.
- [Recovery V1](LAB09_Recovery_V1.txt), [Recovery V2](LAB09_Recovery_V2.txt), [Recovery cases](LAB09_RecoveryCases.csv): syntetyczne treści i oczekiwania, lokalny hash nie dowodzi restore SPO.
- [Incident cases](LAB09_IncidentCases.csv); [Tabletop LAB09](../scenarios/LAB09_Offline.md).

## CAPSTONE – Enterprise IT Portal

- [Requirements](CAPSTONE_Requirements.csv): 16 wymagań, 100 pkt.
- [Test Matrix](CAPSTONE_TestMatrix.csv): 30 oczekiwań, nie dowody wykonania.
- [Rubryka](../assessment/Capstone_Rubric.md), [tabletop](../scenarios/CAPSTONE_Offline.md), [handover](../templates/Capstone_Handover.md).
