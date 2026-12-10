# M01 – Microsoft 365 i administracja SharePoint Online

Status: DRAFT – przygotowany materiał techniczny, bez walidacji tenantowej. Przegląd źródeł dotyczących połączeń i Service Health: 2026-12-10. Czas: 105 minut (45 wykład, 30 demo, 30 praktyka). Publiczny przewodnik, bez poufnych odpowiedzi egzaminacyjnych.

## Cele
Uczestnik rozróżnia tenant, witrynę i bibliotekę; dobiera rolę do zadania; wybiera narzędzie administracyjne; odczytuje Service Health i inwentaryzację; rozróżnia błąd tożsamości od awarii usługi.

## Wymagania
Tenant laboratoryjny, SharePoint Administrator dla inventory, rola uprawniona do Service Health dla drugiego odczytu, MFA, Windows PowerShell 5.1 lub PowerShell 7 na Windows z mechanizmem zgodności dla SPO Shell. Graph Authentication w osobnej sesji PowerShell. PnP opcjonalnie: wersja PowerShell zgodna z wybranym wydaniem, własna rejestracja Entra, zatwierdzone minimalne uprawnienia. Brak kont produkcyjnych.

## 1. Architektura (10 min)
Tenant to granica organizacyjna usług Microsoft 365, powiązana z katalogiem Entra. SharePoint Online udostępnia witryny, biblioteki i listy; OneDrive wykorzystuje osobiste witryny użytkowników; Teams korzysta z SharePoint do przechowywania plików kanałów. Kanały prywatne i udostępnione mają odrębne witryny. Nie ma dostępu do serwera SQL, farmy ani systemu plików Microsoft. Administrator zarządza konfiguracją usługi, nie jej infrastrukturą fizyczną.

```mermaid
flowchart LR
 U[Użytkownik] --> E[Entra ID]
 E --> S[SharePoint Online]
 E --> O[OneDrive]
 T[Teams] --> S
 S --> W[Witryna]
 W --> L[Biblioteka / lista]
 A[Administrator] --> E
 A --> C[Admin Center / API]
 C --> S
```

Dyskusja: awaria klienta, utrata dostępu do witryny i awaria globalna to różne klasy incydentów. Nie zakładaj, że wszystkie żądania przechodzą przez jeden fizyczny komponent diagramu.

## 2. Centra administracyjne (10 min)
- admin.microsoft.com: stan usług, komunikaty, użytkownicy, licencje.
- entra.microsoft.com: role, aplikacje, logi logowania, Conditional Access zależnie od uprawnień i licencji.
- SharePoint admin center: Active sites, Deleted sites, polityki, storage, ustawienia.
- purview.microsoft.com: compliance i audyt; osobne uprawnienia i licencje.
Service Health opisuje stan usług w kontekście organizacji; Message Center informuje o planowanych zmianach i komunikatach. Brak incydentu w Service Health nie dowodzi poprawności lokalnej sieci ani uprawnień.

## 3. Role i tokeny (10 min)
Global Administrator nie jest domyślną rolą dla codziennej administracji. SharePoint Administrator zarządza usługą, ale nie jest automatycznie członkiem wszystkich witryn. Site owner zarządza zakresem witryny, nie tenantem. Service Support Administrator może być właściwy dla Service Health; zweryfikuj zadanie i dostęp. PIM jest opcjonalny i zależny od licencji.
Uwierzytelnianie potwierdza tożsamość, autoryzacja określa dostęp. Token ma odbiorcę, zakres i czas ważności. Token Graph nie jest zamiennikiem tokenu SharePoint. Delegated permissions działają w kontekście użytkownika; application permissions bez użytkownika wymagają odrębnej oceny i zgody. MFA i Conditional Access nie są przeszkodą do obejścia. Nie zapisuj tokenów ani haseł w repo.
 
## 4. Narzędzia (10 min)
| Narzędzie | Typowe zadanie | Granica |
|---|---|---|
| SPO Shell | Get-SPOSite, tenant settings | Windows; PS7 wymaga importu zgodności |
| Graph | Service Health, integracje | uprawnienia endpointu i rola użytkownika |
| PnP | biblioteki, listy, strony | community-supported; własny ClientId, uprawnienia zależne od cmdletu |
 
Przykład SPO w PS7 na Windows:
```powershell
Import-Module Microsoft.Online.SharePoint.PowerShell -UseWindowsPowerShell
Connect-SPOService -Url 'https://TENANT-admin.sharepoint.com' -UseSystemBrowser $true
Get-SPOSite -Limit All | Select-Object Template, StorageUsageCurrent
Disconnect-SPOService
```
W starszym module sprawdź dostępność parametru UseSystemBrowser i zaktualizuj moduł zamiast przechodzić na legacy auth.
PnP: Connect-PnPOnline -Url <testowa-witryna> -Interactive -ClientId <własny-GUID>; sprawdź permissions konkretnego cmdletu; nie rejestruj aplikacji z szerokimi zgodami tylko na potrzeby pokazu. Graph: patrz DEMO-M01-01. Instalacja modułów to oddzielna, zatwierdzona operacja.

## 5. Migracja i operacje (5 min)
Inwentaryzacja źródeł, klasyfikacja danych, mapowanie tożsamości i uprawnień, pilot, walidacja liczby plików i próbek dostępu, cutover, plan powrotu. Migration Manager lub SharePoint Migration Tool wybieramy zgodnie ze wspieranym źródłem. Kopia plików nie gwarantuje zachowania wersji, metadanych i ACL. W SaaS nie planujemy patchowania farmy; monitorujemy komunikaty i wpływ zmian.

## Demonstracje (30 min)
- [DEMO-M01-01](../demonstrations/DEMO-M01-01_ServiceHealth.md) – 15 min.
- [DEMO-M01-02](../demonstrations/DEMO-M01-02_Inventory.md) – 15 min.

## Praktyka (30 min)
10 min: dopasuj role do trzech zgłoszeń. 10 min: uruchom odczyt inventory lub przeanalizuj syntetyczny raport. 10 min: przeanalizuj przypadek: użytkownik nie otwiera witryny, administrator widzi ją w Active sites, Service Health nie zgłasza awarii. Zaproponuj kolejność testów (konto, URL, logowanie, ACL, polityka, klient). Nie eskaluj uprawnień bez ustalenia przyczyny.

## Scenariusz korporacyjny
Firma ma 2000 witryn i zgłoszenie o niedostępności portalu. Zespół pierwszej linii sprawdza zakres wpływu, stan usług i logowanie. Administrator SPO potwierdza istnienie i blokadę witryny, właściciel weryfikuje ACL. Zespół bezpieczeństwa ocenia Conditional Access. Każdy krok ma czas UTC i identyfikator zgłoszenia. Zmiany tylko po dowodzie i zatwierdzeniu.

## Troubleshooting
Patrz [runbook M01](../troubleshooting/M01_Runbook.md).

## Pytania kontrolne
1. Dlaczego rola SharePoint Administrator nie oznacza dostępu do każdej biblioteki?
2. Kiedy użyć Graph, a kiedy SPO Shell?
3. Dlaczego status Service Health nie wystarcza do zamknięcia incydentu?
4. Dlaczego ClientId PnP nie jest hasłem, ale nadal wymaga zatwierdzonej konfiguracji?
5. Jak sprawdzić, czy eksport danych nie zawiera danych osobowych?
Kryterium: poprawne rozróżnienie warstw, minimalne uprawnienia i dowód zamiast domysłów.

## Źródła
- https://learn.microsoft.com/powershell/sharepoint/sharepoint-online/connect-sharepoint-online
- https://learn.microsoft.com/powershell/module/sharepoint-online/connect-sposervice
- https://learn.microsoft.com/graph/api/serviceannouncement-list-healthoverviews?view=graph-rest-1.0
- https://pnp.github.io/powershell/articles/authentication.html
- https://pnp.github.io/powershell/articles/determinepermissions.html
- https://learn.microsoft.com/sharepoint/ (punkt startowy pozostałych tematów, wymaga przeglądu przed zajęciami)

Wynik wykonania demo: NOT RUN.
