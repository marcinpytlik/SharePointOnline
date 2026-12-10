# M07 – SharePoint Framework & Application Management

Status: IMPLEMENTED / DRAFT; runtime NOT RUN. 110 min: 35 wykład, 35 demo, 40 praktyka. Przegląd źródeł Microsoft i PnP: 2026-12-10.

## Cele i preflight
Uczestnik odróżnia pakiet, wdrożenie, instalację i zgodę API; ocenia zakres i ryzyko komponentu; porównuje dostępne i zainstalowane wersje; projektuje migrację ACS i kontrolowany rollback.
Dedykowany tenant, witryna LAB55238-M07-Apps, przygotowany site collection app catalog, SharePoint Administrator do konfiguracji katalogu, uprawniony właściciel katalogu i witryny. Osobna rola do zgód Entra zgodnie z żądanym API. PnP w obsługiwanej wersji PS7, własna zatwierdzona aplikacja Entra, minimalne uprawnienia do odczytu katalogu. Dwa zweryfikowane pakiety szkoleniowe tego samego rozwiązania (v1/v2), bez zewnętrznych usług, sekretów, uprawnień API i automatycznych rozszerzeń. Pakiety nie są dostarczone w tej fazie; przygotowanie i przegląd są warunkiem wykonania demo, inaczej BLOCKED i tabletop.

## 1. SPFx (5 min)
SPFx to wspierany model rozszerzania interfejsu SharePoint. Kod klienta wykonuje się w przeglądarce użytkownika. Nie jest izolowanym zaufanym backendem; może wykonywać operacje w kontekście użytkownika. Sekret zapisany w JavaScript nie jest sekretem. Wersję SPFx, Node i narzędzia dobierz według oficjalnej macierzy zgodności dla konkretnego projektu, nie według najnowszego Node.

## 2. Web Parts i Extensions (5 min)
Web Part jest komponentem strony; Application Customizer rozszerza interfejs, Field Customizer prezentację pola, ListView Command Set polecenia listy. Form Customizer obsługuje formularze w odpowiednim scenariuszu. Rozszerzenie może oddziaływać na wiele użytkowników i stron; zakres aktywacji jest osobną decyzją. Nie zakładaj, że usunięcie pakietu automatycznie usunie konfigurację rozszerzenia lub instancje web parts.

## 3. App Catalog (5 min)
Tenant App Catalog służy do centralnej dystrybucji; site collection app catalog ogranicza dostępność pakietu do kolekcji. Wymaga istniejącego tenant app catalog i właściwego provisioningu. Upload, deploy/enable, instalacja oraz użycie komponentu to odrębne etapy. skipFeatureDeployment umożliwia centralną dostępność bez instalacji na każdej witrynie; nie jest to izolacja uprawnień. Tenant Wide Extensions mogą aktywować rozszerzenia szeroko, zależnie od konfiguracji pakietu. W labie wyłącznie site scope, bez automatycznej aktywacji.
```mermaid
flowchart TD
 B[Build i sppkg] --> R[Security review]
 R --> C[App catalog - site lub tenant]
 C --> D[Deploy / enable]
 D --> I[Install lub centralna dostępność]
 I --> W[Web part / extension]
 R --> P[Osobna decyzja API consent]
 P -. delegated access .-> W
```

## 4. API Permissions i Entra (10 min)
webApiPermissionRequests deklaruje wymagane zasoby i zakresy; nie stanowi udzielonej zgody. MSGraphClient i AadHttpClient korzystają z mechanizmu delegowanego SPFx; użytkownik oraz polityki nadal ograniczają dostęp. Współdzielony principal SharePoint Online Client Extensibility oznacza, że zatwierdzone zakresy mogą być używane przez inne komponenty korzystające z tego samego principal. Odrzucenie wniosku nie blokuje automatycznie wdrożenia pakietu. Odwołanie zgody może wpłynąć na inne rozwiązania. Nie zatwierdzaj szerokich uprawnień na potrzeby demonstracji.
Sites.Selected dla odrębnej aplikacji wymaga consent oraz jawnego nadania dostępu do zasobu; sam scope nie daje dostępu. Rozróżnij API Graph i SharePoint oraz delegated/application. Nie przedstawiaj Sites.Selected jako automatycznej izolacji pojedynczego web partu w współdzielonym modelu SPFx.
Dodatkowo: Microsoft dokumentuje SharePointTenantSettings.ReadWrite.All na zasobie SharePoint dla określonych operacji zapisu app-only w tenant App Catalog; nie jest to uniwersalne uprawnienie do wszystkich API. W tym kursie nie nadajemy go, nie wykonujemy app-only write.

## 5. ALM (5 min)
DEV → TEST → PROD: kontrola źródła, zależności, identyfikatora rozwiązania, wersji, SHA256 pakietu, CDN/assets, testów i akceptacji. Aktualizacja katalogu i upgrade instancji to osobne czynności w modelu wymagającym instalacji; centralnie wdrożone rozwiązania mają inny cykl. Rollback preferuje ponowne zbudowanie poprzedniej sprawdzonej wersji kodu z wyższą wersją pakietu, po sprawdzeniu zgodności danych i zależności; nie zakładaj możliwości downgrade. Zachowaj aktywa CDN potrzebne do powrotu.

## 6. Governance i migracja (5 min)
SharePoint Add-ins i Azure ACS w SPO zakończyły działanie 2 kwietnia 2026. Odnowienie sekretu ACS nie przywraca działania. REST, CSOM i SPFx nie zostały przez to wycofane. Migracja wymaga inwentaryzacji funkcji, danych, integracji, consent i testów; nie istnieje uniwersalny zamiennik 1:1. Patrz [macierz migracji](../architecture/M07_Legacy_Migration.md).

## Demonstracje (35 min)
- [App Catalog](../demonstrations/DEMO-M07-01_AppCatalog.md) – 12 min.
- [API Permissions](../demonstrations/DEMO-M07-02_ApiPermissions.md) – 10 min.
- [Lifecycle](../demonstrations/DEMO-M07-03_Lifecycle.md) – 13 min.

## Praktyka (40 min)
15 min: review pakietu i decyzja go/no-go. 10 min: analiza hipotetycznych żądań User.Read i Sites.Read.All oraz granic delegated/app-only. 15 min: plan aktualizacji, rollback i migracja provider-hosted add-in. Dowód: decyzja, właściciel, zakres, wersja, hash i wynik testów; bez sekretów.

## Pytania kontrolne
Czy wdrożenie pakietu oznacza consent API? Czy site catalog ogranicza zakres tokenu? Dlaczego cofnięcie zgody może wpłynąć na inne komponenty? Dlaczego rollback kodu nie odtwarza danych? Czy ACS można przywrócić odnowieniem sekretu?

## Źródła
- https://learn.microsoft.com/sharepoint/dev/sp-add-ins/add-ins-and-azure-acs-retirements-faq
- https://learn.microsoft.com/en-us/sharepoint/dev/general-development/site-collection-app-catalog
- https://learn.microsoft.com/sharepoint/dev/spfx/tenant-scoped-deployment
- https://learn.microsoft.com/en-us/sharepoint/dev/spfx/web-parts/guidance/governance-considerations
- https://learn.microsoft.com/en-us/sharepoint/api-access
- https://learn.microsoft.com/en-us/sharepoint/dev/spfx/use-aadhttpclient
- https://learn.microsoft.com/sharepoint/dev/sp-add-ins-modernize/understanding-rsc-for-msgraph-and-sharepoint-online
- https://learn.microsoft.com/sharepoint/dev/spfx/tenant-app-catalog-app-only-permissions
- https://learn.microsoft.com/en-us/sharepoint/dev/apis/alm-api-for-spfx-add-ins
- https://pnp.github.io/powershell/cmdlets/Get-PnPApp.html
- [Runbook](../troubleshooting/M07_Runbook.md)
