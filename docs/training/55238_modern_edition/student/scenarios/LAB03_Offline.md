# LAB03 – Offline tabletop

35 min zamiast runtime. Bez logowania. [Storage](../data/LAB03_OneDriveStorage.csv), [Access Matrix](../data/LAB03_AccessMatrix.csv), [Offboarding](LAB03_Offboarding.md).

1. 5 min: określ role, zakres i warunki STOP.
2. 5 min: syntetyczne konto A ma Department IT w Entra i Finance w profilu SPO. Zaproponuj sprawdzenie źródła i czasu synchronizacji bez zmiany atrybutów.
3. 5 min: opisz provisioning, quota i Files On-Demand; odróżnij od backupu.
4. 5 min: przeanalizuj macierz targeting i sharing. B nie widzi linku nawigacji, ale ma ACL strony. Zaplanuj niezależne sesje i kontrolę cofnięcia sharingu.
5. 5 min: przelicz raport (format zbliżony do Graph CSV), wskaż najnowszy dzień i zmianę względem najstarszego. Nie sumuj dni.
```powershell
$root = '.\docs\training\55238_modern_edition\student\data'
Import-Csv (Join-Path $root 'LAB03_OneDriveStorage.csv') |
    Select-Object 'Report Date','Site Type',@{n='GiB';e={[math]::Round([long]$_.'Storage Used (Byte)' / 1GB,3)}}
```
6. 5 min: wybierz przypadek offboardingu i zaplanuj decyzje.
7. 5 min: Evidence i plan cleanup; oznacz runtime NOT RUN/BLOCKED.

Trzy próbki są wycinkiem syntetycznego raportu D30, nie kompletnym szeregiem. Ocena koncepcyjna oddzielnie. Brak zmian tenantowych.
