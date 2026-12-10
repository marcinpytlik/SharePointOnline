# LAB05 – Taxonomy & Managed Metadata

Phase 03F | Day 2 | 35 min | DRAFT; runtime NOT RUN.
Powiązanie: [M05](../../instructor/modules/M05_Taxonomy_ManagedMetadata.md), [Term Store](../../instructor/demonstrations/DEMO-M05-01_TermStore.md), [Content Types](../../instructor/demonstrations/DEMO-M05-02_ContentTypes.md), [Propagation](../../instructor/demonstrations/DEMO-M05-03_Propagation.md).

## Cel i wymagania
Contoso potrzebuje wspólnego schematu dokumentów HR/IT. LAB00–LAB04, dedykowany tenant, przygotowane LAB55238-M05-HR oraz LAB55238-M05-IT z LabDocuments, grupa terminów LAB55238-M05 z unikatowym sufiksem, Closed Departments, opublikowany typ LAB55238-M05-Policy (parent Document), dodany do obu bibliotek. Prowadzący potwierdza role Term Store i SharePoint Administrator, ownera bibliotek, zwykłe konto A/B oraz zatwierdzoną aplikację Entra do odczytu PnP. PS7 zgodny z wersją PnP. Publikacja i zmiany globalne wyłącznie przez prowadzącego; nie korzystaj z istniejących produkcyjnych zestawów terminów. [Safety](../00_Safety.md). Przygotowanie publikacji i indeksowania poza 35 min. Jeżeli zasoby nie są gotowe, tabletop; nie wymuszaj propagacji.

## 1. Preflight – 5 min
Sprawdź tenant, witryny, biblioteki, role, aktualny typ i stan publikacji. Zapisz identyfikator grupy/zestawu terminów, ContentTypeId, Field GUID i rzeczywiste internal names lokalnie. Sprawdź ACL: A ma dostęp do przygotowanych dokumentów M06Public.docx i M06Restricted.docx, B do publicznego, ale nie do restricted; nazwa Public nie oznacza dostępu anonimowego. STOP przy nieznanym zasobie, danych rzeczywistych lub dodatkowych grantach. T01: baseline.

## 2. Term Store – 5 min
Content services > Term store: prowadzący pokazuje grupę lab, Departments (Closed) i terminy HR, IT, Finance zgodnie z [DepartmentTerms](../data/DepartmentTerms.csv). Porównaj role administratora/contributor i zwykłego użytkownika. Zweryfikuj, że użytkownik może wybrać istniejący termin, ale nie ma prawa dodawać terminów do zamkniętego zestawu. Nie próbuj omijać ACL. Nie zmieniaj języków ani nie usuwaj terminów. T02: model, identyfikatory, polityka i negatywna kontrola.

## 3. Managed Metadata – 5 min
Sprawdź przygotowany kontrakt [MetadataContract](../data/LAB05_MetadataContract.csv). LAB55238 Department: pojedyncza wartość Managed Metadata, związana z konkretnym TermSetId; LAB55238 Reference: opcjonalny tekst, nazwa wewnętrzna zweryfikowana w tenantcie. Odczytaj wartość HR i identyfikator terminu; w IT sprawdź termin IT. WssId jest lokalny, nie porównuj go między witrynami jako globalnego identyfikatora. Nie utożsamiaj taxonomy z Purview sensitivity/retention label. T03: typ, GUID i wartość.

## 4. Content Type Gallery – 10 min
Prowadzący pokazuje typ LAB55238-M05-Policy, parent Document, kolumny i status Published. W obu LabDocuments sprawdź, czy typ jest rzeczywiście dodany do biblioteki. Utwórz lub użyj przygotowanego syntetycznego dokumentu, ustaw właściwy typ, Department i Reference zgodnie z [DocumentFixtures](../data/LAB05_DocumentFixtures.csv). Nie zmieniaj ACL dokumentów M06. Jeżeli dokumenty są przygotowane do indeksowania, zachowaj ich metadane; każda zmiana wymaga ponownego potwierdzenia indeksu przed LAB06. W świeżej sesji PS7, wyłącznie z zatwierdzonym ClientId:
```powershell
$clientId = Read-Host 'Approved lab Entra client GUID'
$ctId = Read-Host 'Approved central content type ID'
$hrUrl = Read-Host 'Approved LAB55238-M05-HR URL'
.\docs\training\55238_modern_edition\scripts\Get-M05ContentTypeSchema.ps1 -SiteUrl $hrUrl -ClientId $clientId -Library LabDocuments -ContentTypeId $ctId
```
Powtórz dla IT w osobnym procesie. Porównaj Scope, ContentTypeId, FieldId, InternalName, TypeAsString, Required, TermSetId. Site/list ID mogą być potomkami centralnego ID; skrypt oczekuje jednego dokładnego site ID i jednego pasującego list ID. Brak lub niejednoznaczność oznacza diagnostykę, nie dowód braku publikacji. TermSetId może nie zostać odczytany przez skrypt: potwierdź w GUI. Nie zwiększaj uprawnień, sprawdź zgodność PnP. T04: zastosowanie i odczyt.

## 5. Propagacja – 5 min
Przeanalizuj [PropagationMatrix](../data/LAB05_PropagationMatrix.csv). Prowadzący może dodać nowe opcjonalne pole tekstowe wyłącznie w zatwierdzonym typie lab i republish; podstawowy wariant używa wcześniej przygotowanych obserwacji v1/v2. Porównaj Site i Library w HR/IT, identyfikatory i wymagane pola. Oczekuj zachowania dotychczasowych pól/wartości. Brak nowej kolumny bezpośrednio po publikacji nie jest automatycznie awarią. Zweryfikuj publish status, faktyczne zastosowanie typu i czas UTC. Pending propagacji oznacza NOT RUN dla końcowego testu. Nie kopiuj SchemaXml ani nie wymuszaj globalnego push. T05: porównanie; T06: negatywna kontrola – sama nazwa pola lub lokalny WssId nie wystarcza do potwierdzenia tożsamości.

## 6. Cleanup i dowody – 5 min
Zachowaj HR/IT, Term Set, Content Type i oba dokumenty HR do LAB06. Nie usuwaj typu, kolumn ani terminów w użyciu, nie unpublish w ramach LAB05. Zapisz identyfikatory i wyniki lokalnie bez danych klientów. Po LAB06 prowadzący ustali kolejność usunięcia zależności; unpublish nie cofa automatycznie zmian w istniejących kopiach. E01: dowody UTC; C01: zatwierdzone pozostawienie zasobów. [Evidence](../templates/Evidence.md), [Runbook M05](../../instructor/troubleshooting/M05_Runbook.md).

## Alternatywa offline
[LAB05 tabletop](../scenarios/LAB05_Offline.md). Dane syntetyczne, runtime NOT RUN/BLOCKED; osobna ocena koncepcyjna.

## Kryteria
| Test | Dowód | Pkt |
|---|---|---:|
| T01 | baseline i bezpieczeństwo | 20 |
| T02 | Term Store i kontrola ról | 15 |
| T03 | Managed Metadata i GUID | 10 |
| T04 | Content Type i schemat bibliotek | 10 |
| T05 | propagacja i dowody | 15 |
| T06 | negatywna kontrola tożsamości | 10 |
| E01 | dowody | 10 |
| C01 | cleanup / zachowanie zasobów | 10 |

75/100 i obowiązkowa bramka bezpieczeństwa. Odczyty przygotowane lub symulowane nie są dowodem nowej propagacji runtime.

## Źródła
Odziedziczone z M05, ponowna weryfikacja przed delivery: https://learn.microsoft.com/sharepoint/set-up-new-term-set ; https://learn.microsoft.com/sharepoint/publish-content-type ; https://learn.microsoft.com/en-us/sharepoint/add-columns-content-type .


## Instrukcja wykonawcza krok po kroku – Phase 03M

Nazwy GUI są angielskie; przy różnicach interfejsu użyj odpowiednika zatwierdzonego przez prowadzącego. Poniższe kroki uszczegóławiają zadania powyżej, nie dodają czasu ani praw. Runtime NOT RUN.

### Exercise 1 – Term Store (T01–T02)
1. Otwórz SharePoint admin center > Content services > Term store. Prowadzący wybiera grupę LAB55238-M05 z przydzielonym sufiksem, następnie Departments.
2. Sprawdź tryb Closed (submission policy), terminy HR, IT, Finance, identyfikator zestawu i przypisane role. Nie dodawaj terminów.
3. W profilu A otwórz HR > LabDocuments, sprawdź oba dokumenty; w B sprawdź publiczny i odmowę restricted. Nie używaj konta administratora.
**Expected result:** zatwierdzony Term Set i poprawny baseline A/B.

### Exercise 2 – Typ zawartości i metadane (T03–T04)
1. Prowadzący: SharePoint admin center > Content services > Content type gallery > LAB55238-M05-Policy. Sprawdź parent Document, kolumny LAB55238 Department i LAB55238 Reference oraz status publikacji.
2. Otwórz HR > LabDocuments > Settings > Library settings > More library settings (jeśli potrzebne). Sprawdź sekcję Content Types i kolumny; jeśli niewidoczna, odczytaj Advanced settings, nie zmieniaj ustawień bez zgody.
3. Otwórz panel Details dokumentu M06Public.docx > Edit all; sprawdź Content Type, Department=HR, Reference=LAB-M06-PUBLIC. Powtórz M06Restricted.docx, Reference=LAB-M06-RESTRICTED, oraz IT/M05ITPolicy.docx, Department=IT, Reference=LAB-M05-IT. Nie zmieniaj wcześniej zindeksowanych dokumentów bez zatwierdzenia.
4. Jeśli prowadzący wyznaczył nowy syntetyczny plik do testu, wybierz typ LAB55238-M05-Policy, w polu Department otwórz selektor terminów i wybierz HR albo IT, wpisz zatwierdzony Reference, zapisz. Sprawdź, że zwykły użytkownik nie może dodać terminu do Closed Departments.
5. W świeżym PS7 wykonaj blok Get-M05ContentTypeSchema z sekcji 4, następnie powtórz dla IT. Zapisz FieldId, TypeAsString, Required, TermSetId i rzeczywiste internal names.
**Expected result:** typ rzeczywiście zastosowany w obu bibliotekach; identyfikatory i wartości udokumentowane.

### Exercise 3 – Propagacja i cleanup (T05–T06/E01/C01)
1. Otwórz LAB05_PropagationMatrix.csv; porównaj stan v1/v2 dla Site i Library w obu witrynach. Sprawdź pole ReviewNote (opcjonalny tekst) w przygotowanej obserwacji v2.
2. Jeżeli prowadzący zatwierdził osobne demo publikacji, w Content type gallery wybiera typ lab, dodaje opcjonalne pole ReviewNote i używa Publish/Republish; sprawdza stan bez wymuszania push. Podstawowy lab pozostaje odczytowy.
3. W bibliotekach sprawdź, czy stare pola i wartości pozostały; brak nowego pola oznacza oczekiwanie na propagację, nie automatyczną awarię. Porównaj GUID zamiast nazw/WssId.
4. Zapisz Evidence i pozostaw terminy, typ oraz dokumenty do LAB06. Zamknij sesje; nie usuwaj zależności.
**Expected result:** macierz propagacji z UTC i statusami, żadnej niezatwierdzonej zmiany.
