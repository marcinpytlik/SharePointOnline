# M05 – Taxonomy & Managed Metadata

Status: IMPLEMENTED / DRAFT; runtime NOT RUN. 100 min: 35 wykład, 30 demo, 35 praktyka. Źródła Microsoft i PnP dotyczące taksonomii, publikacji i uwierzytelniania sprawdzone 2026-12-10.

## Cele i preflight
Uczestnik projektuje słownik kontrolowany, rozdziela role Term Store, identyfikuje kolumny i typy po GUID/ID, rozróżnia publikację od zastosowania w bibliotece i diagnozuje rozbieżności.
Dedykowany tenant, dwie niezależne witryny LAB55238-M05-HR oraz LAB55238-M05-IT, biblioteki LabDocuments, uprawniony Term Store Administrator do utworzenia grupy, Group Manager/Contributor w zakresie przypisanych zadań, SharePoint Administrator do galerii i właściciel witryny do biblioteki. Własny ClientId Entra dla PnP, minimalne zatwierdzone uprawnienia odczytu SharePoint; wspierany host PS7 zgodny z wydaniem modułu. Żadnej zmiany istniejących słowników produkcyjnych.

## 1. Taxonomy vs Folksonomy (5 min)
Taksonomia to kontrolowane pojęcia, hierarchie i relacje; folksonomia to oddolne słownictwo użytkowników, np. enterprise keywords. Słownik działów powinien mieć właściciela, zasady nazewnictwa, języki, definicje i przegląd. Nie koduj struktury ACL w nazwach terminów. Termin Confidential nie jest etykietą poufności Purview i sam nie chroni pliku.

## 2. Term Store (10 min)
Term Store zawiera grupy, zestawy i terminy; grupa to granica delegowania zarządzania, nie uprawnień dokumentów. Globalne i lokalne zestawy mają różne zakresy użycia. Term Store Administrator zarządza grupami; Group Manager deleguje i zarządza w grupie; Contributor edytuje w przyznanym zakresie. Oddziel rolę administratora usługi od właściciela biznesowego słownika.
Open term set pozwala dodawać nowe terminy zgodnie z konfiguracją kolumny i rolą; Closed ogranicza swobodne dodawanie. Dla Departments stosuj Closed. Termin ma GUID, etykiety preferowane i alternatywne zależne od języka; sama zmiana etykiety nie tworzy nowego pojęcia. Reuse/pin i merge mają inne konsekwencje niż zwykłe utworzenie terminu; przed zmianą oceń zależności.

## 3. Managed Metadata (5 min)
Kolumna taxonomy wskazuje określony term set (lub jego część). Wartość wyświetlana nie jest stabilnym identyfikatorem. GUID terminu pozwala rozróżnić identyczne etykiety. WssId jest identyfikatorem lokalnym kolekcji witryn; nie przenoś go jako globalnego klucza. Rozróżnij single/multi-value; zmiana typu może wpływać na filtry, integracje i dane. Kolumna Choice jest właściwa dla prostego lokalnego słownika, nie zawsze potrzebujesz Term Store.

## 4. Site Columns i Content Types (5 min)
Site column to wielokrotnie używana definicja pola. Content type agreguje pola, dziedziczy po typie nadrzędnym, może określać szablon i zachowanie. Typ dokumentu dziedziczy po Document (0x0101). Kolumna listy i typ zawartości listy są lokalnymi instancjami; nie utożsamiaj ich z centralną definicją. Porównuj Field.Id, InternalName, TypeAsString, powiązanie term set i FieldLinks. Nazwy wyświetlane mogą się różnić językowo.

## 5. Content Type Gallery (5 min)
Centralna galeria przechowuje definicje w ContentTypeHub (/sites/ContentTypeHub), który nie jest hubem nawigacyjnym. Publish udostępnia typ do wykorzystania; nie dodaje go automatycznie do każdej biblioteki. Nowoczesny model umożliwia pobranie typu w miejscu użycia; istnieje także push do hubów w obsługiwanym scenariuszu, z osobnymi wymaganiami licencyjnymi. Republish aktualizuje opublikowaną definicję, propagacja jest asynchroniczna. Unpublish nie usuwa automatycznie istniejących kopii ani danych. Nie modyfikuj wbudowanych typów.
```mermaid
flowchart TD
 T[Term Store / Departments] --> F[Site column - taxonomy]
 F --> C[Content Type Gallery]
 C -->|publish i pobranie| S1[HR site]
 C -->|publish i pobranie| S2[IT site]
 S1 --> L1[LabDocuments]
 S2 --> L2[LabDocuments]
```

## 6. Governance (5 min)
Właściciel biznesowy zatwierdza zmianę słownika, administrator sprawdza skutki i publikuje, właściciel biblioteki weryfikuje użycie. Zmiana etykiety, deprecjacja, scalenie, zmiana parent i usunięcie to różne operacje. Preferuj deprecjację zamiast usunięcia używanego terminu; sprawdź wpływ na tagging i historyczne wartości. Dodawanie wymaganej kolumny może naruszyć istniejący proces. Wdrożenie pilotowe, rejestr GUID, wersja definicji, test integracji i plan wycofania.

## Demonstracje (30 min)
- [Term Store](../demonstrations/DEMO-M05-01_TermStore.md) – 10 min.
- [Content Type Gallery](../demonstrations/DEMO-M05-02_ContentTypes.md) – 10 min.
- [Propagation](../demonstrations/DEMO-M05-03_Propagation.md) – 10 min.
Przygotuj publikację i zasoby wcześniej; nie obiecuj synchronizacji w czasie demo.

## Praktyka (35 min)
10 min: zaprojektuj Departments i Document Types, role i języki. 15 min: porównaj centralny typ z dwiema bibliotekami; zidentyfikuj GUID i rozbieżność. 10 min: plan dodania opcjonalnego pola do używanego typu, wpływ na integracje i rollback. Dowód: rejestr decyzji, identyfikatory syntetyczne, status propagacji.

## Pytania kontrolne
Dlaczego GUID jest ważniejszy od etykiety? Czy Term Group zabezpiecza dokumenty? Co różni hub nawigacyjny od ContentTypeHub? Czy Publish dodaje typ do każdej biblioteki? Czy Unpublish usuwa dane? Jak odróżnić opóźnienie synchronizacji od błędnej konfiguracji?

## Materiały repo
- [Portal korporacyjny](../../../../modules/corporate_portal_deployment/README.md)
- [Propagacja kolumn](../../../../modules/site_columns_propagation/README.md)
- [Przegląd istniejących skryptów](../architecture/M05_Legacy_Review.md)
- [Runbook](../troubleshooting/M05_Runbook.md)

## Źródła
- https://learn.microsoft.com/en-us/sharepoint/managed-metadata
- https://learn.microsoft.com/en-us/sharepoint/assign-roles-and-permissions-to-manage-term-sets
- https://learn.microsoft.com/sharepoint/set-up-new-term-set
- https://learn.microsoft.com/en-us/sharepoint/create-and-manage-terms
- https://learn.microsoft.com/sharepoint/publish-content-type
- https://learn.microsoft.com/en-us/sharepoint/add-columns-content-type
- https://learn.microsoft.com/en-us/microsoft-365/documentprocessing/push-content-type-to-hub
- https://pnp.github.io/powershell/articles/defaultclientid.html
- https://pnp.github.io/powershell/cmdlets/Get-PnPContentType.html
