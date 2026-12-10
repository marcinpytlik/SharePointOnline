# LAB09 – Offline tabletop

40 min bez logowania. [Baseline](../data/LAB09_Baseline.json), [Current](../data/LAB09_Current.json), [Drift](../data/LAB09_DriftCases.csv), [Health](../data/LAB09_HealthCases.csv), [Recovery](../data/LAB09_RecoveryCases.csv), [Incident](../data/LAB09_IncidentCases.csv).

1. 5 min: role, zakres i warunki STOP.
2. 5 min: odczytaj kontrakt JSON, odróżnij zatwierdzony baseline od snapshot.
3. 5 min: wykonaj rzeczywiste lokalne porównanie; na kopiach poza Git sprawdź odrzucenie innego hosta i brakującego pola. Nie zmieniaj fixtures.
4. 5 min: oblicz quota ratio i oceń UNKNOWN.
5. 10 min: porównaj SHA256 V1/V2, skopiuj V1 do tymczasowego pliku i porównaj hash (symulacja odzyskania, nie SharePoint restore).
6. 5 min: incident, cel RPO/RTO, obserwacja i ograniczenia.
7. 5 min: Evidence i cleanup lokalnej kopii.

```powershell
$root = '.\docs\training\55238_modern_edition'
& (Join-Path $root 'scripts/Compare-M09TenantBaseline.ps1') -BaselinePath (Join-Path $root 'student/data/LAB09_Baseline.json') -CurrentPath (Join-Path $root 'student/data/LAB09_Current.json')
Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root 'student/data/LAB09_Recovery_V1.txt'),(Join-Path $root 'student/data/LAB09_Recovery_V2.txt')
```
Nie nawiązuj połączenia do hosta z fixture; jest symbolicznym identyfikatorem. Nie uruchamiaj Get-M09TenantBaseline ani DHC. Runtime NOT RUN/BLOCKED, ocena koncepcyjna oddzielnie.
