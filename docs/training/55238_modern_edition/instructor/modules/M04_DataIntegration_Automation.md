# M04 – Data Integration & Automation

Status: IMPLEMENTED / DRAFT; runtime NOT RUN. 120 min: 40 wykład, 35 demo, 45 praktyka. Publiczny materiał autorski. Przegląd dokumentacji Microsoft dotyczącej ownership, DLP/ACP, limitów i solutions: 2026-12-10.

## Cele
Uczestnik projektuje granice danych i uprawnień, rozróżnia konektor od połączenia i właściciela, analizuje stan procesu oraz awarię, ocenia polityki konektorów i przygotowuje plan przekazania procesu po odejściu autora.

## Preflight
Dedykowany tenant i środowisko Power Platform, syntetyczna witryna LAB55238-M04-Purchases, konta maker, approver, operator i administrator, zatwierdzone licencje oraz konektory. Dataverse i uprawnienia do solutions/Approvals, jeśli wymagane. Wstępnie przygotowany przepływ z materiałów 55215, bez wysyłania do rzeczywistych adresatów. Nie zmieniamy polityk tenantowych, nie usuwamy kont, nie obchodzimy CA/DLP. Nie obiecujemy funkcji premium na podstawie samego posiadania M365.

## 1. Lists i model danych (5 min)
Lista to źródło danych procesu, nie pełny relacyjny silnik transakcyjny. Typy kolumn, nazwy wewnętrzne, wymagane pola, wartości Choice i indeksy są kontraktem integracji. Próg widoku 5000 elementów nie oznacza maksymalnej liczby elementów listy; projektuj selektywne filtry i indeksy. Walidacja formularza nie zastępuje walidacji procesu. Współbieżne zmiany i operacje między listami nie zapewniają wspólnej transakcji ACID. Dla wysokiej złożoności, relacji i bezpieczeństwa oceniaj Dataverse lub dedykowane API.

## 2. Power Apps (5 min)
Dostosowany formularz listy i samodzielna canvas app mają różny cykl życia. Ukrycie pola w aplikacji nie zabezpiecza danych źródłowych. Użytkownik może mieć bezpośredni dostęp do listy, a połączenie przepływu może wykonywać operacje z inną tożsamością. Delegation zależy od funkcji i źródła; ostrzeżenia delegacji wymagają testów na większym zbiorze. Nie traktuj limitu lokalnego pobierania jako globalnego limitu listy.

## 3. Power Automate i Approvals (5 min)
Trigger, akcje, warunki, scopes, run-after i run history. Przepływ wniosku zakupowego z 55215 wykorzystuje próg 1000 PLN wyłącznie jako regułę szkoleniową. Nie jest to rzeczywista polityka zakupowa. Ustal approvera z zaufanego źródła, nie z dowolnej wartości podanej przez wnioskodawcę. Stan biznesowy i stan techniczny runu to różne informacje. Pojedynczy run ma limit 30 dni, włącznie z oczekiwaniem na approval. Procesy dłuższe wymagają trwałego stanu i osobnego wzorca wznawiania.

```mermaid
flowchart TD
 L[Lista wniosków] --> V[Walidacja i identyfikator]
 V -->|poprawny| Q{Kwota}
 V -->|błąd| X[Rejestr błędu]
 Q -->|do 1000 PLN| A[Auto-approval - reguła lab]
 Q -->|powyżej 1000 PLN| P[Approval]
 P -->|approve / reject| D[Decyzja]
 P -->|timeout / failure| X
 A --> D
 D --> R[Rejestr decyzji i status]
 R --> N[Powiadomienie]
```

## 4. Tożsamość i połączenia (10 min)
| Pojęcie | Rola |
|---|---|
| Connector | kontrakt operacji i uwierzytelniania |
| Connection | konkretne uwierzytelnione połączenie |
| Connection reference | komponent solution wskazujący połączenie |
| Flow owner | zarządzanie cyklem życia i uprawnieniami przepływu |
| Business owner | odpowiedzialność biznesowa |

Współwłaściciel nie przejmuje automatycznie poświadczeń innej osoby. Zmiana właściciela nie naprawia automatycznie połączeń. Solution-aware flow umożliwia zmianę ownera w miejscu, podczas gdy non-solution flow wymaga innej ścieżki (np. dodania do solution, jeśli wspierane, albo kopii/importu z nowym identyfikatorem). Service principal application user może być właścicielem w obsługiwanym scenariuszu, ale nie każdy konektor obsługuje jego uwierzytelnienie. Zweryfikuj licencję procesu, połączenia, role i zakres dostępu; nie używaj wspólnego hasła ani nie wyłączaj MFA.

## 5. Solutions i ALM (5 min)
DEV: unmanaged solution, connection references, environment variables (URL i identyfikatory źródeł, nie sekrety). TEST/PROD: kontrolowany import, preferowane managed solutions, mapowanie połączeń, kontrola wersji, test po wdrożeniu. Lista SPO i jej dane nie są automatycznie transportowane przez solution. Provisioning schematu, mapowanie identyfikatorów i ACL wymagają odrębnego procesu. Rollback solution nie jest rollbackiem danych ani anulowaniem wysłanych akceptacji. Nie eksportuj sekretów i nie przełączaj istniejących produkcyjnych przepływów w labie.

## 6. Governance (5 min)
Klasyczne data policies: Business, Non-business, Blocked. Różne grupy danych nie mogą być używane razem zgodnie z polityką; zablokowany konektor jest niedostępny, z uwzględnieniem ograniczeń klasyfikacji konektorów. Polityki nakładają się. Advanced Connector Policies (ACP) wprowadzają podejście allowlist; sprawdź dostępność i tryb współdziałania z klasycznymi politykami w konkretnym środowisku. To nie jest Purview DLP analizujące treść dokumentów. DLP nie zastępuje ACL, autoryzacji API i oceny miejsca docelowego danych. Przed zmianą wykonaj analizę wpływu na istniejące aplikacje i flows. Standard/Premium/Custom to klasyfikacja licencji/typu, nie grupy DLP. Licencje zależą od konektora, kontekstu wykonania i modelu procesu.

## 7. Power BI i Graph (5 min)
Power BI może odczytywać listę przez wspierany konektor SharePoint Online List; rozróżnij dostęp do źródła, modelu semantycznego, odświeżanie i dostęp odbiorcy raportu. Graph pozwala czytać listy i elementy w ramach wspieranych endpointów i uprawnień; nie jest zamiennikiem wszystkich API SharePoint. Delegated vs application, minimalne uprawnienia i ograniczenia zasobu. Odczyt Graph nie wymaga wdrażania BCS. Nie twórz szerokiej aplikacji dla jednego demo.

## Demonstracje (35 min)
- [DEMO-M04-01](../demonstrations/DEMO-M04-01_Lists.md) – 10 min.
- [DEMO-M04-02](../demonstrations/DEMO-M04-02_Approvals.md) – 15 min.
- [DEMO-M04-03](../demonstrations/DEMO-M04-03_Governance.md) – 10 min.

## Praktyka (45 min)
15 min: projekt kontraktu kolumn i ACL. 15 min: macierz testów 300/1000/2500/5000 PLN, brak danych, powtórzenie i timeout; porównaj stan biznesowy i run. 15 min: tabletop utraty ownera, mapowanie połączeń, DLP/ACP i plan ALM. Wynik: dowód, ryzyko, właściciel, procedura odtworzenia.

## Scenariusz korporacyjny
Autor procesu odchodzi, jego połączenie SharePoint wygasa, oczekujące approvals i nowe wnioski wymagają kontroli. Administrator identyfikuje flow, ownera, connection references i zależności; uzgadnia przerwę i nowego operatora, zabezpiecza stan wniosków, przypisuje uprawnionego ownera zgodnie z typem flow, odtwarza połączenia i wykonuje test syntetyczny. Nie ponawia masowo zakończonych wniosków. Dokumentuje decyzje i przywraca monitoring.

## Pytania kontrolne
Dlaczego co-owner nie wystarcza do zapewnienia ciągłości? Co dzieje się z oczekującym approval po limicie run? Czy DLP zastępuje ACL? Dlaczego import solution nie tworzy automatycznie listy SPO? Jak uniknąć powtórnej decyzji po retry?

## Materiały repo
- [Projekt zakupowy 55215](../../../55215_automation_edition/07_Final_Project_Purchase_Request_Process.md)
- [Governance checklist 55215](../../../55215_automation_edition/09_Power_Automate_Governance_Checklist.md)
- [Runbook M04](../troubleshooting/M04_Runbook.md)
- [Macierz polityk i licencji](../licensing/M04_Governance_Matrix.md)

## Źródła
- https://learn.microsoft.com/en-us/power-automate/change-cloud-flow-owner
- https://learn.microsoft.com/en-us/troubleshoot/power-platform/power-automate/flow-management/manage-orphan-flow-when-owner-leaves-org
- https://learn.microsoft.com/en-us/power-automate/limits-and-config
- https://learn.microsoft.com/en-us/power-platform/admin/advanced-connector-policies
- https://learn.microsoft.com/en-us/power-platform/admin/dlp-combined-effect-multiple-policies
- https://learn.microsoft.com/en-us/power-platform/admin/dlp-impact-policies-apps-flows
- https://learn.microsoft.com/en-us/power-automate/create-flow-solution
- https://learn.microsoft.com/en-us/power-apps/maker/data-platform/create-connection-reference
- https://learn.microsoft.com/en-us/troubleshoot/sharepoint/lists-and-libraries/fails-filtering-sharepoint-column
- https://learn.microsoft.com/en-us/power-platform/admin/power-automate-licensing/faqs
