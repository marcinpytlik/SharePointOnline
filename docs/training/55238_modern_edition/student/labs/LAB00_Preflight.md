# LAB00 – Preflight

Phase 03A; 15 min praktyki. Runtime NOT RUN. Cel: bezpiecznie potwierdzić gotowość stanowiska i przydzielony zakres. Nie wykonujemy zmian tenantowych.

## Wymagania
Git, PowerShell, przeglądarka, lokalne kopie materiałów, dane dostępowe przekazane przez prowadzącego poza Git. MFA i zatwierdzone role. Brak tenantu nie blokuje offline testu, ale blokuje runtime.

## Zadania
1. (3 min) Odczytaj [Safety](../00_Safety.md) i [Role Matrix](../architecture/Role_Matrix.md). Potwierdź przypisany tenant, alias i rolę; nie zapisuj rzeczywistych danych w Git.
2. (4 min) Wykonaj polecenia z [Environment](../00_Environment.md). Zanotuj wersje; brak modułu zgłoś prowadzącemu, nie instaluj bez uzgodnienia.
3. (3 min) Uruchom z katalogu repo:
```powershell
.\docs\training\55238_modern_edition\validation\Test-Phase02Syntax.ps1
.\docs\training\55238_modern_edition\validation\Test-Phase03A.ps1
```
Oczekiwane: składnia 12/12 i kompletność fundamentu. Nie jest to dowód działania cmdletów.
4. (3 min) Otwórz przypisany adres labu w przeglądarce, potwierdź konto i MFA; osobny profil dla A/B. Nie testuj zasobów poza przypisanym zakresem. Brak dostępu: BLOCKED, eskalacja.
5. (2 min) Uzupełnij [Evidence](../templates/Evidence.md) poza Git. Prowadzący potwierdza go/no-go dla poszczególnych labów.

## Kontrole
T01: wersje i offline testy. T02: właściwy tenant i konto. T03: negatywna kontrola proceduralna – odrzuć proponowany URL produkcyjny (bez logowania). T04: brak sekretów w raporcie. PASS preflight wymaga zgodności T01–T04; brak dostępu oznacza BLOCKED runtime i pozwala na ścieżkę offline/tabletop.

## Cleanup
Wyloguj niepotrzebne sesje, zachowaj przypisane profile do zajęć; brak zmian w tenantcie. Nie usuwaj zasobów.
