# LAB04 – Flow Design (wzorzec szkoleniowy)

Nie jest to importowalny pakiet ani wdrożony flow. Prowadzący przygotowuje wcześniej i testuje w dedykowanym środowisku. Reguła z 55215: 0 < Amount <= 1000 auto Approved, >1000 approval. Używamy statusów M04 i zatwierdzonego approvera z konfiguracji.

```mermaid
flowchart TD
 A[Item created] --> V{Valid amount and New?}
 V -->|Invalid amount| E[Error]
 V -->|Already processed| S[Skip / reconcile]
 V -->|Yes| Q{Amount <= 1000?}
 Q -->|Yes| P[Approved]
 Q -->|No| W[Pending / approval]
 W -->|Approve| P
 W -->|Reject| R[Rejected]
 W -->|Timeout / failed| E
 P --> L[Decision UTC / comment / log]
 R --> L
 E --> D[Run history / reconciliation]
 L -->|Write failed| D
```

## Akcje i stan
1. Trigger SharePoint When an item is created, wskazany site/list. Bez on modified dla tej samej aktualizacji.
2. Scope Try: Get item, sprawdzenie New oraz dodatniej kwoty. Przed akcją approval sprawdź istniejącą decyzję/klucz. Dla statusu innego niż New nie uruchamiaj ponownie; uzgodnij stan. To kontrola szkoleniowa, nie atomowy claim.
3. Condition: w projektancie porównanie numeryczne, nie tekstowe; null/nienumeryczna kwota jest błędem. Dodatnia kwota <=1000 -> Approved bez approval. >1000 -> Pending, zatwierdzony testowy approver, Start and wait for an approval. Rozróżnij dokładne wartości outcome zwracane przez wybraną akcję (sprawdź run history). Unknown -> Error. Nie wysyłaj dodatkowych e-maili poza lab.
4. Update item: decyzja, UTC, komentarz; PurchaseDecisionLog: RequestKey (site/list/item identity lub stabilny klucz), Outcome, DecisionUtc, RunReference. Rejestr i status nie są atomową transakcją. Nie zapisuj sekretów. Ogranicz zapis do zaufanej tożsamości; edytowalne pola listy nie są granicą autoryzacji.
5. Scope Catch: configure run after failed/timed out. Jeśli decyzja nie zapadła, Error, jeśli możliwy zapis; gdy decyzja zapadła, lecz log/update zawiódł, uzgodnij stan i nie nadpisuj jej automatycznie. Sprawdź aktywne approvals; timeout nie oznacza odrzucenia ani anulowania.
6. Rozliczenie: potwierdź końcowy status i jeden oczekiwany log na test. Deduplikacja produkcyjna wymaga atomowego claim (np. unikatowego klucza rejestru), kontroli współbieżności, warunkowych aktualizacji i strategii recovery dla przerwania między utworzeniem approval a zapisem ID. Nawet concurrency=1 nie zapewnia exactly-once. Nie testuj powtórzeń na zakończonych rzeczywistych wnioskach.

## Przygotowanie
Prowadzący zapewnia listę, kontrakt, log, połączenia, zatwierdzone konta i testowe środowisko; potwierdza akcje w projektancie, timeout i możliwość rozliczenia approvals. Bez gotowego flow – tabletop. Pełny wzorzec produkcyjny poza zakresem Phase 03E.
