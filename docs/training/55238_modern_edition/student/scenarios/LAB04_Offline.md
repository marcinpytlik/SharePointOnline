# LAB04 – Offline tabletop

45 min bez logowania. [Kontrakt](../data/LAB04_ListContract.csv), [wnioski](../data/PurchaseRequests.csv), [testy](../data/LAB04_TestCases.csv), [Flow Design](LAB04_FlowDesign.md).
1. 5 min: role, zakres, zgody.
2. 10 min: porównaj pola i typy, zaproponuj walidację oraz indeks; wyjaśnij internal/display names.
3. 10 min: narysuj flow, stan Pending, decyzje, Try/Catch i rejestr. Wskaż granice transakcji.
4. 10 min: przeanalizuj testy dodatnie, granicę 1000, zero/ujemną kwotę, timeout, duplicate oraz awarię logu. Dla każdego wskaż wynik i ryzyko.
5. 5 min: DLP/ownership tabletop, go/no-go bez zmiany polityk.
6. 5 min: Evidence i plan cleanup, rozliczenie Pending.

```powershell
$root = '.\docs\training\55238_modern_edition\student\data'
Import-Csv (Join-Path $root 'PurchaseRequests.csv') | Format-Table
Import-Csv (Join-Path $root 'LAB04_TestCases.csv') | Format-Table
```
Fixture zawiera oczekiwania testów, nie dowody wykonania. Nie uruchamiaj skryptu Graph ani przepływu. Ocena koncepcyjna oddzielnie, runtime NOT RUN/BLOCKED.
