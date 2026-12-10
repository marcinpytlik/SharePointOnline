# M06 – Microsoft Search: Architecture & Administration

Status: IMPLEMENTED / DRAFT; runtime NOT RUN. 90 min: 35 wykład, 25 demo, 30 praktyka. Źródła Microsoft i PnP przejrzane 2026-12-10.

## Cele i preflight
Uczestnik rozróżnia crawling, mapowanie i indeks; buduje zapytania KeyQL; porównuje dostęp bezpośredni i wyniki dwóch kont; diagnozuje opóźnienie indeksowania. Dedykowany tenant, witryna LAB55238-M05-HR z M05, biblioteka LabDocuments, opcjonalne pole tekstowe LAB55238 Reference oraz pole taxonomy Departments. Przygotuj dokumenty o unikatowych nazwach M06Public.docx i M06Restricted.docx, syntetyczne treści, konto A z dostępem do obu i B tylko do pierwszego. Zweryfikuj ACL przed indeksowaniem. PnP w obsługiwanej wersji PS7, własny ClientId, wcześniej zatwierdzone delegowane uprawnienia odczytu SharePoint. Nie używaj konta administratora do testu security trimming.

## 1. Architektura (5 min)
Zapis dokumentu i aktualizacja indeksu są odrębnymi zdarzeniami. SharePoint Online sam zarządza harmonogramem crawlingu i przetwarzania. Administrator może zgłosić reindex, ale nie uruchamia fizycznego full crawl na własnym serwerze. Wyszukiwanie nie jest zapytaniem SQL do bieżących danych.
```mermaid
flowchart TD
 D[Dokument i metadata] --> C[Crawling i content processing]
 C --> P[Crawled properties]
 P --> M[Managed properties / schema]
 M --> I[Search index]
 U[Zapytanie w kontekście użytkownika] --> Q[Query processing]
 I --> Q
 Q --> R[Ranking i security trimming]
 R --> V[Wyniki]
```
Diagram logiczny, nie opis fizycznej implementacji.

## 2. Crawled i Managed Properties (10 min)
Crawled property reprezentuje właściwość wykrytą podczas przetwarzania; managed property stanowi kontrakt wyszukiwania. Nie wszystkie wykryte właściwości trafiają do indeksu w użytecznej formie. Mapowanie może łączyć kilka źródeł, a kolejność i sposób agregacji mają znaczenie. Nie zgaduj nazw crawled properties na podstawie display name. Sprawdź internal name i faktyczne mapowanie. W przypadku taxonomy etykieta, GUID i reprezentacja indeksowa mogą się różnić. Nie zakładaj, że wyszukiwanie po etykiecie oznacza dokładny filtr po identyfikatorze terminu.

| Atrybut managed property | Znaczenie |
|---|---|
| Searchable | zawartość może uczestniczyć w wyszukiwaniu pełnotekstowym |
| Queryable | można użyć ograniczenia właściwości w zapytaniu |
| Retrievable | właściwość może zostać zwrócona w wyniku |
| Refinable | może służyć do zawężania wyników w obsługiwanym interfejsie |
| Sortable | może służyć do sortowania |

Możliwości różnią się między typami i istniejącymi właściwościami. W SPO nie można dowolnie konfigurować nowych właściwości ze wszystkimi atrybutami; w razie potrzeby wybierz istniejącą, nieużywaną RefinableStringXX i alias. Nie nadpisuj mapowań innych procesów.

## 3. Search Schema (5 min)
Rozróżnij schemat tenantowy i kolekcji witryn; preferuj zakres labowej kolekcji, jeśli wspierany dla danego scenariusza. Po uzupełnieniu pola na dokumencie poczekaj na wykrycie właściwości, wykonaj mapowanie, następnie zgłoś reindex biblioteki. Nie oczekuj natychmiastowej aktualizacji i nie zgłaszaj wielokrotnie reindex całego tenantu. Udokumentuj nazwę, alias, zakres, mapowanie i datę UTC.

## 4. KeyQL (5 min)
Microsoft używa nazwy Keyword Query Language (KeyQL), historycznie KQL. Nie jest to Kusto Query Language. Przykłady wyłącznie w dedykowanym labie; placeholder TENANT zastąp rzeczywistym hostem.
```text
Path:"https://TENANT.sharepoint.com/sites/LAB55238-M05-HR/" AND IsDocument:1
Path:"https://TENANT.sharepoint.com/sites/LAB55238-M05-HR/" AND FileType:docx
Path:"https://TENANT.sharepoint.com/sites/LAB55238-M05-HR/" AND FileName:"M06Public.docx"
Path:"https://TENANT.sharepoint.com/sites/LAB55238-M05-HR/" AND LAB55238M06Reference:"REFM06"
```
Ostatni przykład działa dopiero po utworzeniu odpowiedniego aliasu, mapowaniu i indeksowaniu. Dwukropek nie jest odpowiednikiem SQL equality dla wszystkich właściwości; stosuj operatory zgodne z typem i semantyką KeyQL. AND/OR/NOT oraz frazy w cudzysłowie. Nie wstawiaj dowolnych danych użytkownika do query bez walidacji.

## 5. Security Trimming (5 min)
Wyniki delegated search zależą od tożsamości i dostępnych uprawnień. Dwa konta mogą otrzymać różne wyniki tego samego zapytania. Nie jest to błąd rankingu. Audience targeting nie jest ACL. Brak wyniku nie dowodzi braku dostępu: sprawdź bezpośredni URL, ustawienia indeksowania, zakres zapytania i opóźnienie. Zmiany ACL mogą wymagać propagacji; nie uznawaj search za samodzielny test autoryzacji.

## 6. API i administracja (5 min)
Microsoft Search w M365, SharePoint Search REST i Graph POST /search/query to różne powierzchnie wyszukiwania; obsługiwane typy, właściwości i ranking mogą się różnić. Graph driveItem search nie jest tym samym co Microsoft Search API. Delegated vs application permissions mają odmienne granice i wymagania; nie używamy app-only w testach użytkownika. Klasyczne query rules/result sources nie zawsze wpływają na nowoczesne doświadczenie. Modern search verticals i bookmarks omawiaj jako opcjonalną konfigurację, po weryfikacji dostępności. Nie wdrażaj klasycznych search web parts jako domyślnego modelu.

## Demonstracje (25 min)
- [Search i KeyQL](../demonstrations/DEMO-M06-01_Search_KeyQL.md) – 8 min.
- [Schema i reindex](../demonstrations/DEMO-M06-02_SearchSchema.md) – 9 min.
- [Security trimming](../demonstrations/DEMO-M06-03_SecurityTrimming.md) – 8 min.
Przygotuj indeksowane dane wcześniej; asynchroniczne kroki mogą wymagać odrębnego okna walidacji.

## Praktyka (30 min)
10 min: zapytania po Path/FileType/FileName; 10 min: identyfikacja właściwości i mapowania pola z M05; 10 min: macierz ACL i search dla A/B, diagnoza braku wyniku. Nie oznaczaj PASS przy braku pozytywnej kontroli.

## Pytania kontrolne
Dlaczego zapis nie oznacza natychmiastowego wyniku? Czy Queryable oznacza Retrievable? Czy reindex przebudowuje indeks natychmiast? Dlaczego dwa konta widzą różne wyniki? Jak odróżnić brak dostępu od braku indeksowania?

## Źródła
- https://learn.microsoft.com/en-us/sharepoint/manage-search-schema
- https://learn.microsoft.com/en-us/sharepoint/crawled-and-managed-properties-overview
- https://learn.microsoft.com/en-us/sharepoint/crawl-site-content
- https://learn.microsoft.com/en-us/sharepoint/dev/general-development/keyword-query-language-kql-syntax-reference
- https://learn.microsoft.com/en-us/graph/api/resources/search-api-overview?view=graph-rest-1.0
- https://learn.microsoft.com/en-us/graph/search-concept-files
- https://pnp.github.io/powershell/cmdlets/Submit-PnPSearchQuery.html
- [Runbook M06](../troubleshooting/M06_Runbook.md)
