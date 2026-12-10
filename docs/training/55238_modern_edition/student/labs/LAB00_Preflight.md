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


## Instrukcja wykonawcza krok po kroku – Phase 03M

Nazwy GUI są angielskie; przy różnicach interfejsu użyj odpowiednika zatwierdzonego przez prowadzącego. Poniższe kroki uszczegóławiają zadania powyżej, nie dodają czasu ani praw. Runtime NOT RUN.

### Exercise 1 – Przygotuj stanowisko (T01, T02)
1. Otwórz PowerShell i przejdź do katalogu repozytorium SharePointOnline. Wpisz `git status` i `git log -1 --oneline`; nie modyfikuj plików kursu.
2. Wykonaj `$PSVersionTable` oraz `git --version`. Wykonaj polecenie Get-Module z Environment; zapisz nazwy i wersje, nie instaluj niczego samodzielnie.
3. Uruchom oba skrypty walidacji podane powyżej, kolejno. Jeżeli pierwszy zwróci wyjątek, zapisz komunikat i zakończ tę ścieżkę; nie ignoruj błędu.
4. W Edge wybierz ikonę profilu > Add profile; przygotuj oddzielne sesje A i B zgodnie z polityką prowadzącego. Nie włączaj synchronizacji prywatnego konta.
5. Otwórz zatwierdzony adres labu. Wybierz konto przypisane przez prowadzącego, wykonaj MFA, sprawdź ikonę konta i adres hosta. Powtórz dla B, jeśli przydzielono.
**Expected result:** poprawne testy offline i niezależnie potwierdzony kontekst runtime. Brak konta lub modułu oznacza BLOCKED dla zależnego zadania.

### Exercise 2 – Udokumentuj i zakończ (T03, T04)
1. Na kartce porównaj fikcyjny URL produkcyjny z zatwierdzonym adresem. Odrzuć go bez otwierania.
2. Skopiuj szablon Evidence do prywatnego katalogu poza repozytorium; wpisz LAB00, alias konta, UTC (polecenie `[datetime]::UtcNow.ToString('o')`), wersje i wyniki T01–T04.
3. Sprawdź, czy nie zapisałeś haseł, tokenów, rzeczywistych adresów i danych kont. Pokaż raport prowadzącemu.
4. Zamknij zbędne okna logowania i procesy; zachowaj wyłącznie zatwierdzone profile.
**Expected result:** decyzja go/no-go per lab, żadnej zmiany tenantu.
