# LAB09 – Operational Administration & Disaster Recovery

Phase 03J | Day 3 | 40 min | DRAFT; runtime NOT RUN.
Powiązanie: [M09](../../instructor/modules/M09_OperationalAdministration.md), [Baseline](../../instructor/demonstrations/DEMO-M09-01_Baseline.md), [Restore](../../instructor/demonstrations/DEMO-M09-02_Restore.md), [DHC](../../instructor/demonstrations/DEMO-M09-03_DailyHealthCheck.md), [LAB08](LAB08_Purview_InformationGovernance.md).

## Cel i wymagania
Contoso monitoruje konfigurację, quota i gotowość recovery. Dedykowany tenant, LAB55238-M09-Ops, przygotowana biblioteka z wersjonowaniem, zatwierdzony SharePoint Administrator, Windows PowerShell 5.1 lub PS7 z kompatybilnością SPO, aktualny SPO Management Shell z UseSystemBrowser. Prowadzący zapewnia zatwierdzony baseline i właściciela biblioteki, osobny zwykły użytkownik do kontroli dostępu. Wyłącznie syntetyczny M09Recovery.txt, bez hold/retencji blokujących ćwiczenie. [Safety](../00_Safety.md). Nie zmieniaj tenant settings, quota, lock state, polityk, wersji zbiorczo ani całej biblioteki. Nie opróżniaj kosza. Brak bezpiecznego zasobu oznacza tabletop.

## 1. Preflight – 5 min
Potwierdź host, tenant, site, role, baseline owner, zgodę na test pliku oraz wolne miejsce lokalne. Zweryfikuj, że plik nie istnieje przed utworzeniem albo jest dedykowany bieżącemu testowi i nie zawiera danych rzeczywistych. Sprawdź brak konfliktu polityk z prowadzącym. STOP przy nieznanym zakresie. T01: baseline bezpieczeństwa.

## 2. Tenant Configuration Baseline – 5 min
W świeżym procesie Windows, z zatwierdzonym admin URL i istniejącym prywatnym katalogiem poza Git:
```powershell
$scripts = '.\docs\training\55238_modern_edition\scripts'
$admin = Read-Host 'Approved lab tenant admin URL'
$evidence = Read-Host 'Existing private evidence directory outside Git'
$current = Join-Path $evidence ('M09-current-' + [guid]::NewGuid().ToString() + '.json')
& (Join-Path $scripts 'Get-M09TenantBaseline.ps1') -TenantAdminUrl $admin -OutputPath $current
```
Zapisz SchemaVersion, TenantAdminHost, CapturedUtc i pięć ustawień. Nowy snapshot nie jest automatycznie zatwierdzonym baseline. Nie zapisuj rzeczywistych snapshotów w publicznym Git. T02: kontrakt i odczyt.

## 3. Configuration Drift – 5 min
```powershell
$baseline = Read-Host 'Approved baseline JSON path outside Git'
& (Join-Path $scripts 'Compare-M09TenantBaseline.ps1') -BaselinePath $baseline -CurrentPath $current
```
Porównuj zgodny schemat i tenant; DRIFT nie oznacza automatycznie incydentu, MATCH nie dowodzi compliance. Wariant offline: [baseline](../data/LAB09_Baseline.json), [current](../data/LAB09_Current.json), [drift cases](../data/LAB09_DriftCases.csv). Nie zmieniaj realnego tenantu w celu uzyskania driftu. Nie zatwierdzaj automatycznie nowego baseline. T03: porównanie i negatywna kontrola.

## 4. Daily Health Check – 5 min
W świeżym procesie, zatwierdzone wartości wprowadź ponownie:
```powershell
$admin = Read-Host 'Approved lab tenant admin URL'
$site = Read-Host 'Approved LAB55238-M09-Ops URL'
$baseline = Read-Host 'Approved baseline JSON path outside Git'
.\docs\training\55238_modern_edition\scripts\Get-M09DailyHealthCheck.ps1 -TenantAdminUrl $admin -SiteUrl $site -BaselinePath $baseline
```
Configuration PASS/WARN/UNKNOWN; SiteQuotaRatio >=90 FAIL, >=80 WARN, poniżej 80 PASS; brak poprawnych danych UNKNOWN. Progi szkoleniowe, nie domyślne Microsoft. LockState Unlock PASS, znane blokady WARN, nieznane UNKNOWN. Przy SiteRead UNKNOWN nie zakładaj poprawności brakujących kontroli. ServiceHealth i RecoveryReadiness pozostają UNKNOWN w skrypcie; uzupełnij osobno dowodami M01 i zatwierdzonego restore. [Health cases](../data/LAB09_HealthCases.csv). Nie naprawiaj automatycznie. T04: interpretacja.

## 5. Version History & Recovery – 10 min
Prowadzący potwierdza zgodę i gotowość. Użyj [V1](../data/LAB09_Recovery_V1.txt) i [V2](../data/LAB09_Recovery_V2.txt). Wgraj V1 pod nazwą M09Recovery.txt, pobierz i zapisz SHA256 oraz UTC. Zaktualizuj ten sam plik do V2; pobierz i potwierdź inną treść/hash oraz istnienie wersji V1. Przywróć V1 z version history, pobierz i porównaj SHA256 z pierwszym pobraniem. Jeżeli przywrócenie nie działa, STOP; nie przechodź do usunięcia. Następnie usuń wyłącznie dedykowany plik i przywróć z first-stage recycle bin. Potwierdź nazwę, treść/hash i dostęp właściwego użytkownika. Nie używaj permanent delete, bulk restore ani restore site. [Recovery cases](../data/LAB09_RecoveryCases.csv). T05: oba odzyskania i dowody, brak czasu/wersji -> NOT RUN, nie PASS.

## 6. Incident / RPO / RTO – 5 min
[Incident cases](../data/LAB09_IncidentCases.csv). Oceń wpływ, UTC, korelację zmian i usług, ownera, hipotezę i next action. PHL/hold eskaluj do Compliance; nie zwalniaj hold. Ustal docelowe RPO/RTO przed testem. Zmierz czas od rozpoczęcia symulowanego incydentu do potwierdzonego przywrócenia funkcji; różnica czasu ostatniej wymaganej wersji i odzyskanej wersji to obserwacja utraty danych w czasie. Celowo odtwarzana V1 nie dowodzi RPO=0 dla V2. Wynik ćwiczenia nie jest SLA. T06: decyzja i pomiary.

## 7. Dowody i cleanup – 5 min
Zapisz UTC, alias zasobu, statusy, różnice, hash, czasy i ograniczenia lokalnie. Zamknij sesje; syntetyczny plik pozostaw lub usuń wyłącznie zgodnie z zatwierdzonym planem, bez trwałego usunięcia. Nie zmieniaj konfiguracji dla zaliczenia. E01/C01. [Evidence](../templates/Evidence.md), [Runbook M09](../../instructor/troubleshooting/M09_Runbook.md).

## Alternatywa offline
[LAB09 tabletop](../scenarios/LAB09_Offline.md). Porównanie JSON i hash można wykonać lokalnie; nie są dowodem tenant runtime. Ocena osobna.

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | snapshot | 10 |
| T03 | drift | 10 |
| T04 | DHC | 10 |
| T05 | recovery | 25 |
| T06 | incident / RPO/RTO | 5 |
| E01 | dowody | 10 |
| C01 | cleanup | 10 |

75/100, bramka bezpieczeństwa obowiązkowa. Źródła odziedziczone z M09 wymagają weryfikacji przed delivery.


## Instrukcja wykonawcza krok po kroku – Phase 03M

Nazwy GUI są angielskie; przy różnicach interfejsu użyj odpowiednika zatwierdzonego przez prowadzącego. Poniższe kroki uszczegóławiają zadania powyżej, nie dodają czasu ani praw. Runtime NOT RUN.

### Exercise 1 – Baseline i Daily Health Check (T01–T04)
1. Otwórz zatwierdzone LAB55238-M09-Ops. Owner sprawdza bibliotekę, ustawienia wersjonowania i brak konfliktu hold. Potwierdź zgodę na test M09Recovery.txt.
2. W świeżym PowerShell na Windows uruchom blok sekcji 2. Wskaż istniejący prywatny katalog i zatwierdzony admin URL; zapisz ścieżkę wygenerowanego JSON w zmiennej current. Wyświetl `Get-Content -LiteralPath $current -Raw` wyłącznie lokalnie.
3. Wykonaj blok sekcji 3 z niezależnie zatwierdzonym baseline. Zapisz MATCH/DRIFT i właściciela decyzji. Offline użyj obu JSON z data, nie zmieniaj tenantu dla uzyskania driftu.
4. W świeżym procesie wykonaj blok Get-M09DailyHealthCheck z sekcji 4. Podaj ponownie zatwierdzone wartości; porównaj quota z progami 80/90, LockState i UNKNOWN. Nie naprawiaj automatycznie.
**Expected result:** raport porównania i DHC; ServiceHealth/RecoveryReadiness pozostają UNKNOWN bez osobnych dowodów.

### Exercise 2 – Przywróć wersję pliku (T05)
1. Skopiuj lokalnie LAB09_Recovery_V1.txt do prywatnego katalogu pod nazwą M09Recovery.txt. W zatwierdzonej bibliotece wybierz Upload > Files, wskaż plik V1. Nie nadpisuj nieznanego istniejącego pliku.
2. Zaznacz plik > Download. W prywatnym katalogu oblicz hash: `Get-FileHash -LiteralPath (Read-Host 'Downloaded V1 path') -Algorithm SHA256`. Zapisz SHA256 i UTC.
3. W innym lokalnym katalogu skopiuj LAB09_Recovery_V2.txt jako M09Recovery.txt. Upload > Files > wybierz V2 > Replace (wyłącznie własny test). Pobierz nową wersję i oblicz hash; oczekuj innego niż V1.
4. W bibliotece przy M09Recovery.txt wybierz ... > Version history. Odszukaj wersję odpowiadającą V1 według czasu i wcześniejszej obserwacji, wybierz Restore i potwierdź. Nie wybieraj Delete.
5. Pobierz bieżący plik, oblicz SHA256 i porównaj z V1. Sprawdź odczyt przez zatwierdzonego zwykłego użytkownika. Jeśli hash niezgodny, STOP przed testem kosza.
**Expected result:** odzyskana treść V1, zgodny hash i dostęp.

### Exercise 3 – Przywróć plik z kosza (T05–T06)
1. Zmierz UTC startu testu, zaznacz tylko własny M09Recovery.txt > Delete > potwierdź zwykłe usunięcie.
2. W witrynie wybierz Recycle bin (lub Site contents > Recycle bin), znajdź dokładny plik i ścieżkę, zaznacz jeden wiersz > Restore. Nie opróżniaj kosza.
3. Otwórz bibliotekę, pobierz odzyskany plik, porównaj hash z V1, sprawdź dostęp zwykłego użytkownika i zapisz UTC końca.
4. Wyznacz zaobserwowany czas odzyskania; w LAB09_IncidentCases.csv rozdziel RPO/RTO od SLA i opisz utratę V2 przy świadomym odtworzeniu V1.
**Expected result:** dwa niezależne testy recovery; brak zgodnego hasha lub dostępu = brak PASS.

### Exercise 4 – Cleanup (E01/C01)
1. Zapisz różnice, hash, pomiary, statusy i właściciela dalszych działań w Evidence. Nie publikuj snapshotów.
2. Pozostaw lub usuń wyłącznie własny syntetyczny plik zgodnie z uzgodnionym planem; nie usuwaj wersji zbiorczo ani trwale. Zamknij sesje.
**Expected result:** raport odbioru i uzgodniony stan końcowy.
