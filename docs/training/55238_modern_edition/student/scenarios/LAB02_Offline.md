# LAB02 – Offline tabletop

55 min zamiast runtime. Bez logowania i zmian. Dane [Access Matrix](../data/LAB02_AccessMatrix.csv) to oczekiwane wyniki scenariusza; [Sharing Cases](../data/LAB02_SharingCases.csv) to syntetyczna konfiguracja, nie raport z tenantu.

1. 5 min: ustal role i warunki STOP.
2. 10 min: zaprojektuj portal Communication Site i Team Site IT, wyjaśnij członkostwo.
3. 10 min: narysuj hub/HR/IT i nawigację przy wyłączonej synchronizacji uprawnień. Wyjaśnij dostęp bezpośrednim URL.
4. 10 min: opisz zmianę dziedziczenia LabDocuments i jej granice; zachowaj Owners i Members.
5. 5 min: odczytaj przypadki sharingu i wyznacz bardziej restrykcyjny z limitów tenant/site; nie wnioskuj o faktycznym dostępie gościa.
6. 10 min: przeanalizuj macierz A/B przed/po/rollback. Hipotetyczny B ma ALLOW po zmianie ACL – zaproponuj diagnostykę grup, linków i grantów, nie eskaluj praw.
7. 5 min: plan rollback, raport Evidence i status runtime NOT RUN/BLOCKED.

```powershell
$root = '.\docs\training\55238_modern_edition\student\data'
Import-Csv (Join-Path $root 'LAB02_AccessMatrix.csv') | Format-Table
Import-Csv (Join-Path $root 'LAB02_SharingCases.csv') | Format-Table
```

Nie wykonuj skryptu M02 bez zatwierdzonego tenantu. Brak zmian, cleanup lokalny. Ocena koncepcyjna osobno.
