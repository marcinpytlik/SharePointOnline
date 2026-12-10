# M03 – User Profiles & OneDrive Administration

Status: IMPLEMENTED / DRAFT; runtime NOT RUN. 105 min: 40 wykład, 30 demo, 35 praktyka. Publiczny materiał autorski. Dokumentacja profili, raportów i retencji sprawdzona 2026-12-10.

## Cele
Rozróżnić tożsamość Entra, profil SPO i osobistą witrynę OneDrive; wyjaśnić opóźnienie synchronizacji; udowodnić różnicę między targeting i ACL; interpretować raport wykorzystania; zaprojektować offboarding z zachowaniem retencji.

## Preflight
Dedykowany tenant, dwa licencjonowane konta syntetyczne, grupa testowa Entra, witryna komunikacyjna, OneDrive wcześniej provisionowany, MFA. SharePoint Administrator do profili i ustawień usługi; odpowiednia rola raportowa (np. Reports Reader) i wcześniej zatwierdzony delegated Reports.Read.All do Graph. Nie używać danych byłych rzeczywistych pracowników. Żadnego usuwania kont, licencji, polityk retencji ani nadawania dostępu do produkcyjnego OneDrive.

## 1. Profil i synchronizacja (10 min)
Entra ID jest źródłem tożsamości. SharePoint directory store i User Profile Application otrzymują określone właściwości przez procesy synchronizacji; nie jest to dowolne mapowanie dodatkowych atrybutów ani synchronizacja natychmiastowa. W środowisku hybrydowym ustal źródło autorytatywne atrybutu (lokalne AD lub chmura). Zmiana w profilu SPO nie musi aktualizować Entra. Lokalne niestandardowe właściwości profilu są odrębnym mechanizmem. Profil użytkownika i konto OneDrive mają różne cykle życia.

```mermaid
flowchart LR
 AD[AD lokalne - opcjonalnie] --> E[Entra ID]
 E --> D[SharePoint directory store]
 D --> U[User Profile Application]
 E --> A[Uwierzytelnienie i grupy]
 A --> S[SharePoint / OneDrive]
 U -. właściwości profilu .-> S
```

Porównaj Department i Job title syntetycznego konta w Entra i Manage User Profiles; sprawdź źródło oraz czas odczytu. Nie wymuszaj synchronizacji całego tenantu.

## 2. Audience Targeting (5 min)
Nowoczesna nawigacja, strony i obsługiwane web parts mogą kierować treść do grup odbiorców. Nie jest to autoryzacja: użytkownik, który nie widzi linku, może nadal otworzyć URL, jeżeli ma ACL. Dynamic membership to osobna funkcja Entra i wymaga sprawdzenia licencji. Nie budujemy klasycznych kompilowanych audiences.

## 3. OneDrive: architektura i provisioning (5 min)
OneDrive for Business to osobista witryna SharePoint użytkownika, nie udział sieciowy. Dostęp zależy od licencji, provisioningu i polityk. Pierwsze otwarcie lub zatwierdzony pre-provisioning może utworzyć witrynę; nie konstruuj URL z UPN jako jedynego dowodu jej istnienia. Zmiana UPN może wpływać na adres i integracje. Dokumenty zespołowe powinny mieć właściciela biznesowego niezależnego od pracownika.

## 4. Storage i synchronizacja (5 min)
Limit zależy od planu i konfiguracji. Raporty Graph opisują okres i datę odświeżenia, a nie bieżący stan dysku. Wykorzystaj agregat getOneDriveUsageStorage v1.0, bez raportów per użytkownik. Files On-Demand rozróżnia pliki online-only, lokalnie dostępne i zawsze dostępne; lokalna kopia nie jest pełnym backupem. Usunięcia mogą propagować się na inne urządzenia. Konflikty badaj przez status klienta, konto, ścieżkę, sieć, limity i stan usługi.

## 5. Bezpieczeństwo (5 min)
Sharing tenantowy i lokalny, ACL, linki, Entra B2B oraz CA nakładają się. Kontrola dostępu nie wynika z widoczności nawigacji. Administrator SPO nie ma automatycznie prawa do czytania zawartości każdego OneDrive. Czasowy dostęp do danych wymaga zgody, celu, audytu i odebrania po zakończeniu. Nie korzystaj z Global Admin jako standardowej roli.

## 6. Offboarding i retencja (10 min)
Blokada logowania i odwołanie sesji zgodnie z procesem bezpieczeństwa (tokeny mogą nie wygasnąć natychmiast) to osobna decyzja od usunięcia konta i licencji. Przed usunięciem konta lub licencji ustal ownera danych, menedżera, retencję/hold, status rozliczeń i sposób przekazania danych. Domyślna retencja po usunięciu użytkownika to 30 dni, konfigurowalna od 30 do 3650 dni; nie mylić z 93 dniami kosza usuniętych witryn ani domyślnym punktem archiwizacji nielicencjonowanego OneDrive. Retencja Purview i hold mogą zmieniać przebieg usunięcia.

Nielicencjonowane konta: domyślnie dzień 60 read-only, dzień 93 archiwizacja lub kosz zależnie od stanu i retencji. Standard Storage może zmienić domyślny harmonogram. Dla kont, które utraciły licencję po 1 lipca 2026, dokumentacja wskazuje dodatkowe ryzyko usunięcia po 365 skumulowanych nieopłaconych dniach. Nie zakładaj jednolitej ścieżki; sprawdź aktualną dokumentację, datę utraty licencji, ustawienia billing/storage i raport unlicensed accounts. Nie podawaj cen bez ponownego potwierdzenia.

Odzyskiwanie pliku z kosza, przywracanie wersji, Restore your OneDrive i odtworzenie usuniętej witryny to odrębne operacje. Sprawdź zakres i dostępność; nie wykonuj przywrócenia całego dysku w ramach demonstracji.

## Demonstracje (30 min)
- [DEMO-M03-01](../demonstrations/DEMO-M03-01_Profiles_Targeting.md) – 10 min.
- [DEMO-M03-02](../demonstrations/DEMO-M03-02_OneDrive_Storage.md) – 10 min.
- [DEMO-M03-03](../demonstrations/DEMO-M03-03_Offboarding.md) – 10 min.

## Praktyka (35 min)
10 min: porównanie atrybutów i targeting; 10 min: interpretacja daty odświeżenia i jednostek raportu; 15 min: plan odejścia pracownika z danymi projektu i aktywnym hold. Ustal odpowiedzialność HR, security, compliance, SPO admin i właściciela biznesowego. Dowód: decyzja, właściciel, data, kryterium zakończenia.

## Pytania kontrolne
Czy usunięcie licencji usuwa konto? Czy ukryty link zabezpiecza dokument? Dlaczego raport wykorzystania może różnić się od bieżącego odczytu? Czy retencja oznacza aktywny dostęp? Dlaczego kopia plików nie jest pełnym backupem?

## Materiały repo
- [Checklista offboardingu](../../../../checklists/04_Offboarding_OneDrive.md) – punkt wyjścia, rozszerzony w DEMO-M03-03.
- [Runbook M03](../troubleshooting/M03_Runbook.md).
Istniejący scripts/01_inventory/10_Report-OneDriveUsageGraph.ps1 eksportuje raport szczegółowy z potencjalnymi danymi osobowymi. Nie uruchamiamy go w ramach zajęć; nowy raport jest agregowany.

## Źródła
- https://learn.microsoft.com/en-us/sharepoint/user-profile-sync
- https://learn.microsoft.com/en-us/sharepoint/manage-user-profiles
- https://learn.microsoft.com/en-us/sharepoint/add-and-edit-user-profile-properties
- https://learn.microsoft.com/en-us/sharepoint/retention-and-deletion
- https://learn.microsoft.com/en-us/sharepoint/unlicensed-onedrive-accounts
- https://learn.microsoft.com/sharepoint/standard-storage-unlicensed-onedrive-accounts
- https://learn.microsoft.com/en-us/graph/api/reportroot-getonedriveusagestorage?view=graph-rest-1.0
