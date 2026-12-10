# M08 – Macierz licencji i ról

Stan przeglądu źródeł: 2026-12-10. Nie jest ofertą licencyjną ani gwarancją funkcji w danym SKU.

| Funkcja | Co zweryfikować | Rola / odpowiedzialność |
|---|---|---|
| Manual sensitivity labels | licencja admina i użytkownika, publikacja | Sensitivity Label Administrator / właściwa grupa |
| Container labels | zakres Groups & sites i konfiguracja Entra/SPO | Information Protection i admin usługi |
| Auto-labeling / default library label | konkretna funkcja i wymagania premium | Information Protection |
| Retention policies/labels | lokalizacja, rodzaj zakresu i metody zastosowania | Data Lifecycle Management |
| Records / regulatory / disposition | wymagania Records Management, role review | Records Management / Compliance |
| DLP simulation | lokalizacja, klasyfikator, licencja i role | DLP policy administrator |
| Audit Standard/Premium | retencja dla użytkowników i zdarzeń, zakres wyszukiwania | Audit Reader / odpowiednia rola audit |
| eDiscovery | funkcja case/hold/review/export, licencja, członkostwo | eDiscovery Manager / role sprawy |

Przed zajęciami: odczyt przypisanych SKU, feature-level licensing, scope administracyjny, dostępność funkcji, właściciel i decyzja PASS/BLOCKED. Nie przyznawaj Global Administrator jako obejścia. Nie zapisuj danych licencyjnych klienta w repo.
Źródła: https://learn.microsoft.com/en-us/purview/get-started-with-sensitivity-labels ; https://learn.microsoft.com/en-us/purview/audit-solutions-overview ; https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-get-started ; https://learn.microsoft.com/en-us/office365/servicedescriptions/microsoft-purview-service-description
