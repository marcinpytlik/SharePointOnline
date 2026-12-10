# Przygotowanie środowiska

## Tydzień przed – prowadzący
Dedykowany tenant szkoleniowy (nie produkcja, nie tylko prefiks), zatwierdzone licencje dla uczestników i funkcji, osobne konta testowe A/B, role przypisane przez administratora. Przygotować witryny zgodnie z Resource Registry, testowe OneDrive, grupy, Power Platform environment, testowe dane indeksowane, opcjonalne SPFx v1/v2 i symulacje Purview. Nie gwarantujemy trial ani funkcji premium. Współdzielony tenant wymaga serializacji operacji globalnych i oddzielnych grup roboczych; nie przyznawać wszystkim Global Admin.

## Stanowisko
Windows dla SPO Shell; Windows PowerShell 5.1 lub PS7 z Windows compatibility zgodnie z modułem. PnP: PS7 w wersji obsługiwanej przez zainstalowany PnP, własna rejestracja Entra, zatwierdzony ClientId. Graph/EXO: wspierany host i osobne procesy. Przeglądarka z niezależnymi profilami A/B, MFA, dostęp sieciowy. Nie instalować aktualizacji modułów w ciemno przed zajęciami; prowadzący ustala wersje.

```powershell
$PSVersionTable
Get-Module -ListAvailable Microsoft.Online.SharePoint.PowerShell,PnP.PowerShell,Microsoft.Graph.Authentication,Microsoft.Graph.Reports,ExchangeOnlineManagement |
    Select-Object Name,Version
git --version
```

Brak modułu jest BLOCKED dla odpowiedniego ćwiczenia, nie dla każdego labu. Nie zapisuj tokenów, haseł ani identyfikatorów rzeczywistego tenantu w repo.

## Przed pierwszym logowaniem
Prowadzący przekazuje poza Git adres tenantu, GUID, ClientId, konta i przypisany zakres. Uczestnik sprawdza adres w przeglądarce i potwierdza tożsamość. Nie wyłącza MFA/CA, nie akceptuje dodatkowych zgód. Własne pliki dowodowe przechowuje poza repozytorium.

Powiązania: [ogólny setup](../00_Lab_Setup.md), [standard licencyjny](../instructor/licensing/Verification_Standard.md), [LAB00](labs/LAB00_Preflight.md).
