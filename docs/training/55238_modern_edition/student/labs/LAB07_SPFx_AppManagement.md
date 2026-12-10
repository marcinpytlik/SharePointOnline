# LAB07 – SharePoint Framework & App Management

Phase 03H | Day 2 | 40 min | DRAFT; runtime NOT RUN.
Powiązanie: [M07](../../instructor/modules/M07_SPFx_AppManagement.md), [App Catalog](../../instructor/demonstrations/DEMO-M07-01_AppCatalog.md), [API Permissions](../../instructor/demonstrations/DEMO-M07-02_ApiPermissions.md), [Lifecycle](../../instructor/demonstrations/DEMO-M07-03_Lifecycle.md).

## Cel i wymagania
Contoso wdraża bezpieczny web part informacyjny. Dedykowany tenant, LAB55238-M07-Apps, przygotowany site collection app catalog, zwykłe konto A, uprawniony owner katalogu i witryny, zatwierdzony ClientId PnP i kompatybilny PS7. Dwa zweryfikowane pakiety tego samego rozwiązania (v1/v2); trzeci pakiet forward rollback opcjonalny. Pakiety, źródła i rzeczywiste hashe nie są dostarczone; bez nich runtime BLOCKED i [tabletop](../scenarios/LAB07_Offline.md). Prowadzący odpowiada za preflight i zatwierdzenie. [Safety](../00_Safety.md). Bez nowych API grants, tenant-wide deployment, automatycznych extensions, sekretów i zewnętrznych usług.

## 1. Preflight – 5 min
Sprawdź tenant, site, katalog, role, stan aplikacji i testowej strony. Zweryfikuj źródło, solution ID, component ID, wersje, manifest, dependencies, assets, review i zatwierdzony SHA256 pakietu:
```powershell
$package = Read-Host 'Approved local package path'
Get-FileHash -LiteralPath $package -Algorithm SHA256
```
Porównaj hash z niezależnym zatwierdzonym manifestem wydania; hash nie dowodzi bezpieczeństwa. STOP przy nieznanym źródle, niezgodności lub braku rollbacku. [PackageContract](../data/LAB07_PackageContract.csv) to symboliczny kontrakt, nie manifest wydania. T01: baseline.

## 2. App Catalog – 5 min
Rozróżnij tenant catalog i site collection catalog; katalog lokalny ogranicza dystrybucję, nie zakres tokenu. Upload, deploy, install i dodanie web partu do strony są odrębne. Nie twórz katalogu ani nie zmieniaj tenant-wide settings w ramach labu. T02: mapa odpowiedzialności.

## 3. Wdrożenie – 10 min
Prowadzący w lokalnym katalogu załadowuje zatwierdzony v1 i włącza wyłącznie w zakresie labu. Sprawdź skipFeatureDeployment=false i brak żądań API w źródle. Zainstaluj aplikację w labie, dodaj web part do dedykowanej strony, potwierdź renderowanie jako A. Nie zatwierdzaj szerokiego zakresu. W świeżym procesie PS7:
```powershell
$siteUrl = Read-Host 'Approved LAB55238-M07-Apps URL'
$clientId = Read-Host 'Approved lab Entra client GUID'
.\docs\training\55238_modern_edition\scripts\Get-M07AppCatalogInventory.ps1 -SiteUrl $siteUrl -ClientId $clientId -Scope Site
```
Porównaj AppId, CatalogVersion, InstalledVersion, Deployed z GUI. Pusty raport nie dowodzi braku katalogu. Nie używaj Scope Tenant. T03: v1 i kontrola użytkownika.

## 4. API Permissions – 5 min
Read-only / tabletop. [ApiReview](../data/LAB07_ApiReview.csv): no requests, hipotetyczne User.Read, Sites.Read.All oraz osobna aplikacja z Sites.Selected. Żądanie w webApiPermissionRequests nie jest zgodą. Współdzielony principal SPFx może korzystać z wcześniej zatwierdzonych zakresów; lokalny katalog nie izoluje tokenu. Sites.Selected wymaga consent oraz jawnego grantu do zasobu dla odrębnej aplikacji. Nie wykonuj consent/revoke. T04: uzasadniona decyzja go/no-go.

## 5. Upgrade – 5 min
Sprawdź v2: ten sam solution ID i component ID, wyższa wersja, zgodność danych i konfiguracji, nowy hash. Załaduj v2 lokalnie, wykonaj upgrade zainstalowanej aplikacji, sprawdź wersję i renderowanie. W razie opóźnienia NOT RUN, nie deklaruj sukcesu na podstawie samego upload. T05: porównanie GUI i raportu.

## 6. Forward rollback – 5 min
Tabletop obowiązkowy: v2 ma regresję, przygotuj poprzedni sprawdzony kod v1 jako pakiet z wersją wyższą niż v2 (1.2.0.0), zachowując identyfikatory i dostępne aktywa. Sprawdź kompatybilność konfiguracji, danych i zależności; przy niezgodności STOP. Nie zakładaj downgrade ani odtworzenia danych przez rollback kodu. Wykonanie tylko w osobnym zatwierdzonym oknie z rzeczywistym pakietem v3; w labie koncepcyjnie. [LifecycleMatrix](../data/LAB07_LifecycleMatrix.csv), [LegacyMigration](../data/LAB07_LegacyMigration.csv). T06: plan i kryteria akceptacji.

## 7. Dowody i cleanup – 5 min
Usuń wyłącznie testową instancję web partu ze strony, odinstaluj aplikację testową, po sprawdzeniu zależności usuń jej pakiet. Nie usuwaj katalogu ani współdzielonych grants. Jeżeli zasoby współdzielone lub stan niepewny, BLOCKED i zatwierdzony plan. Porównaj stan końcowy z baseline, zapisz UTC, wersje, hash i wyniki lokalnie. E01/C01. [Evidence](../templates/Evidence.md), [Runbook M07](../../instructor/troubleshooting/M07_Runbook.md).

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | zakres katalogu | 10 |
| T03 | wdrożenie i renderowanie | 15 |
| T04 | API review | 10 |
| T05 | upgrade i weryfikacja | 15 |
| T06 | plan rollback | 10 |
| E01 | dowody | 10 |
| C01 | cleanup | 10 |

75/100, bramka bezpieczeństwa obowiązkowa. T04/T06 koncepcyjne; fixture nie dowodzi runtime. Źródła odziedziczone z M07 wymagają ponownej weryfikacji przed delivery.
