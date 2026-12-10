# CAPSTONE – Contoso Enterprise IT Portal

Phase 03K | Day 3 | 90 min | DRAFT; runtime NOT RUN.
[Zakres pierwotny](../../10_Capstone.md), [wymagania](../data/CAPSTONE_Requirements.csv), [testy](../data/CAPSTONE_TestMatrix.csv), [rubryka](../assessment/Capstone_Rubric.md), [handover](../templates/Capstone_Handover.md).

## Scenariusz i warunki
Contoso potrzebuje portalu IT, dokumentacji, rejestru zgłoszeń i kontrolowanego procesu akceptacji zakupów. LAB00–LAB09 są prerekwizytami. Dedykowany tenant, przygotowane zasoby i dowody z poprzednich labów, role zgodne z [Role Matrix](../architecture/Role_Matrix.md). Prowadzący zatwierdza zakres, licencje, tożsamości i wszystkie zmiany. Projekt jest integracją, nie provisioningiem od zera. Przygotowanie publikacji, indeksu, flow i zdarzeń audytowych przed zajęciami; jeśli niedostępne, zatwierdzony tabletop z osobną oceną, runtime BLOCKED/NOT RUN. Nie zmieniaj tenant settings, consent, hold, retencji, enforcement DLP ani nie wykonuj trwałego usunięcia. [Safety](../00_Safety.md).

## 1. Analiza i preflight – 10 min
Przeczytaj wymagania B01–B16 i rejestr zasobów. Wskaż role, granice uprawnień, właścicieli, zależności, zgodę na zmiany i rzeczywisty stan przygotowania. Zweryfikuj, że istniejące dowody nadal dotyczą tej samej tożsamości, zasobu i konfiguracji; po zmianie powtórz zależne kontrole. STOP przy nieznanym zakresie, danych rzeczywistych, braku zgody lub konflikcie hold. Nie przyznawaj PASS na podstawie samych fixtures.

## 2. Witryny i dostęp – 15 min
B01–B03, C01–C04. Przygotowane LAB55238-Portal (Communication Site), LAB55238-IT i opcjonalnie LAB55238-Projects (Team Sites). Prowadzący może zatwierdzić istniejący labowy hub i asocjację; bez synchronizacji uprawnień. Owner przygotowuje nawigację do IT i zatwierdzonych zasobów labowych. Zwykłe konta A/B: sprawdź bezpośredni dostęp do dedykowanego chronionego dokumentu w IT (A ALLOW, B DENY) i odrębnie widoczność linku. Nie rozszerzaj ACL na podstawie nawigacji. Z LAB03 przedstaw plan przekazania OneDrive bez zmian konta/licencji. [LAB02](LAB02_Sites_Hubs_Permissions.md), [LAB03](LAB03_UserProfiles_OneDrive.md).

## 3. Biblioteka dokumentacji – 15 min
B04–B05, C05–C06. W przygotowanej IT / ITDocumentation potwierdź wersjonowanie oraz zastosowanie opublikowanego LAB55238-M05-Policy (parent Document), pole Department z Closed Departments i pole Reference. Użyj dedykowanego syntetycznego dokumentu CAP-IT-Policy.docx, termin IT, reference CAP-IT-POLICY. Potwierdź rzeczywiste GUID pól i typu, nie zakładaj zgodności po nazwie. Jeżeli typ nie dotarł, nie wymuszaj propagacji. Zachowaj osobne dowody LAB05; skrypt M05 ma ograniczenie adresu i biblioteki, nie uruchamiaj go wobec CAPSTONE. [LAB05](LAB05_Taxonomy_ManagedMetadata.md).

## 4. Automatyzacja – 15 min
B06–B08, C07–C13/C26. W IT przygotowana lista ITRequests: Title, Category (Choice), RequestStatus (Choice); zweryfikuj ACL, utwórz wyłącznie nowy syntetyczny ticket. Portal linkuje istniejący proces zakupowy w LAB55238-M04-Purchases/PurchaseRequests, nie uruchamiaj flow na ITRequests. Właściciel potwierdza stan flow, rozliczenie poprzednich runów, połączenia i testowego approvera; ponowne włączenie tylko po zatwierdzeniu. Wykorzystaj cztery testy LAB04 (300, 1000, 2500 Approve, 5000 Reject) lub aktualne dowody wcześniejszego wykonania po potwierdzeniu braku zmian. Nie resubmituj zakończonych wniosków; jeśli powtarzasz test, użyj nowych ID. Pending nie jest końcowym PASS. Timeout, replay i awaria logu tabletop. [LAB04](LAB04_DataIntegration_Automation.md).

## 5. Microsoft Search – 10 min
B09–B10, C14–C18/C27–C30. W portalu link do przygotowanej witryny HR z LAB05/06, bez nadawania dostępu przez link. Użyj tego samego zakresu i zwykłych kont A/B, potwierdź bezpośredni ACL obu dokumentów oraz pozytywne kontrole, wykonaj zapytania FileName i alias Reference z LAB06. Nie używaj skryptu M06 wobec portalu (guard HR). Brak indeksu, obcięcie wyników lub brak kontroli pozytywnej -> NOT RUN dla wniosku negatywnego. B widzi chroniony wynik -> STOP i eskalacja. [LAB06](LAB06_MicrosoftSearch.md).

## 6. Governance i bezpieczeństwo – 10 min
B11–B13, C19–C21. Przedstaw SPFx package review, wersje i forward rollback, bez pakietu nie instaluj i nie nadawaj consent. Retention/labels/hold/DLP projektuj koncepcyjnie, bez aktywacji; rozróżnij Power Platform DLP. Audit: znane zdarzenie z LAB08 i ograniczony agregat z zatwierdzonym oknem; brak dowodów = NOT RUN/BLOCKED. Nie eksportuj surowego audytu. [LAB07](LAB07_SPFx_AppManagement.md), [LAB08](LAB08_Purview_InformationGovernance.md).

## 7. Operacje i Recovery – 10 min
B14–B16, C22–C24. Niezależny Service Health z LAB01, porównanie zatwierdzonego baseline z aktualnym snapshotem, DHC wyłącznie dla LAB55238-M09-Ops; nie używaj tego skryptu do portalu. Przeanalizuj drift, quota i UNKNOWN, aktualny dowód restore wersji i kosza z LAB09 (hash i dostęp). Jeśli stan się zmienił, zaplanuj/wykonaj zatwierdzony ponowny test w ramach czasu albo NOT RUN. RPO/RTO to cele, nie SLA. Nie naprawiaj automatycznie. [LAB01](LAB01_Microsoft365_Administration.md), [LAB09](LAB09_OperationalAdministration.md).

## 8. Odbiór i handover – 5 min
C25. Uzupełnij [Handover](../templates/Capstone_Handover.md) i macierz testów lokalnie, rozdziel status runtime od tabletop. Zapisz role, zakres, zależności, wyniki, ograniczenia i decyzje. Rozlicz approvals, zmiany ACL, zależności, stan zasobów wg [Cleanup](../00_Cleanup.md); pozostawienie wymaga ownera i terminu. Nie usuwaj współdzielonych zasobów lub danych pod hold.

## Zaliczenie
100 pkt: witryny 20, metadane 20, automatyzacja 20, search 15, governance/operacje 25. Próg 75 i bramka bezpieczeństwa. Punkty per wymaganie w CSV, bez podwójnego liczenia przypadków. Tabletop wymagany dla B03/B08/B11/B12; zastępczy tabletop dla niedostępnego runtime oceniany osobno i nie daje pełnego odbioru runtime. [Rubryka](../assessment/Capstone_Rubric.md), [alternatywa offline](../scenarios/CAPSTONE_Offline.md).


## Instrukcja wykonawcza krok po kroku – Phase 03M

Nazwy GUI są angielskie; przy różnicach interfejsu użyj odpowiednika zatwierdzonego przez prowadzącego. Poniższe kroki uszczegóławiają zadania powyżej, nie dodają czasu ani praw. Runtime NOT RUN.

### Exercise 1 – Portal i ACL (B01–B03, C01–C04)
1. Otwórz CAPSTONE_Requirements.csv i CAPSTONE_TestMatrix.csv; skopiuj je do prywatnego katalogu dowodowego. Wpisz przydzielony zakres, ownera i UTC.
2. Owner otwiera LAB55238-Portal, potwierdza Communication Site, następnie LAB55238-IT i opcjonalnie Projects. W portalu wybierz Edit przy nawigacji > Add link > nazwa IT > zatwierdzony URL IT > Save, jeśli brak i zmiana zatwierdzona. Nie włączaj synchronizacji uprawnień.
3. W profilach A/B otwórz dedykowany chroniony dokument IT. Zapisz A ALLOW, B DENY tylko jeśli rzeczywiście zaobserwowano. Oddziel widoczność linku od bezpośredniego dostępu.
4. W raporcie przedstaw plan przekazania OneDrive z LAB03, bez operacji na kontach.
**Expected result:** C01–C04 z dowodami, bez rozszerzenia ACL.

### Exercise 2 – Dokumentacja (B04–B05, C05–C06)
1. W IT > ITDocumentation > Library settings sprawdź Versioning settings oraz Content Types. Potwierdź LAB55238-M05-Policy i powiązania pól na podstawie zatwierdzonych GUID, nie samej nazwy.
2. Otwórz dedykowany CAP-IT-Policy.docx lub załaduj przygotowany plik po zgodzie. W Details > Edit all wybierz typ Policy, Department IT, Reference CAP-IT-POLICY; zapisz wyłącznie własny dokument.
3. Ponownie otwórz Details i Version history, odnotuj wartości i wersję. Jeżeli typ nie dotarł, NOT RUN; nie uruchamiaj skryptu M05 dla portalu.
**Expected result:** rzeczywiście zastosowany typ, metadane i dowód wersjonowania.

### Exercise 3 – Rejestr i zakupy (B06–B08, C07–C13/C26)
1. Otwórz IT > ITRequests > List settings. Potwierdź Title, Category Choice, RequestStatus Choice i ACL. Odczytaj faktyczne dostępne wartości Choice.
2. Kliknij New; Title CAP-IT-TICKET z unikatowym sufiksem, Category i RequestStatus wybierz z zatwierdzonych wartości (nie dodawaj nowych opcji). Save. Zweryfikuj wpis i brak edycji przez czytelnika.
3. Owner dodaje lub weryfikuje link do istniejącej PurchaseRequests w LAB55238-M04-Purchases. Nie wiąż flow z ITRequests.
4. Wykonaj lub wykorzystaj aktualne dowody czterech testów LAB04 po sprawdzeniu niezmienionego środowiska; kwoty 300, 1000, 2500 Approve, 5000 Reject. Nowe testy tylko z nowymi ID i zgodą maker.
5. W tabletop opisz timeout, replay i awarię logu, zachowanie decyzji i ownera uzgodnienia.
**Expected result:** kontrakt listy, cztery decyzje, trzy osobne scenariusze koncepcyjne.

### Exercise 4 – Search (B09–B10, C14–C18/C27–C30)
1. W A/B powtórz cztery bezpośrednie kontrole M06Public/Restricted w HR. Wpisz wyniki C27–C30.
2. W zatwierdzonym zakresie HR wykonaj Q03–Q06 z LAB06_QueryCases.csv; użyj faktycznego hosta. Zapisz C14 i C15–C18, exact hits i UTC. Nie uruchamiaj skryptu M06 wobec portalu.
3. Jeśli brakuje pozytywnych kontroli lub wynik jest obcięty, NOT RUN dla wniosku negatywnego. Jeśli B widzi restricted, STOP.
**Expected result:** kontrola bezpośrednia oraz wyszukiwanie, bez mieszania dwóch rodzajów dowodów.

### Exercise 5 – Governance i operacje (B11–B16, C19–C24)
1. Otwórz LAB07_PackageContract i ApiReview; wpisz decyzję no unapproved consent, wersje i forward rollback. Nie instaluj brakującego pakietu.
2. Otwórz LAB08_RetentionCases i GovernanceCases; zapisz decyzje bez aktywacji. Użyj aktualnego dowodu znanego zdarzenia Audit z LAB08, potwierdź okno i scope.
3. Odczytaj niezależny Service Health z LAB01, porównanie baseline i DHC z LAB09 dla M09-Ops. Zapisz drift, quota i UNKNOWN; nie rozszerzaj zakresu skryptów.
4. Sprawdź dowód dwóch odzyskań LAB09: hash, UTC i dostęp. Jeśli konfiguracja się zmieniła, zatwierdź ponowny test lub oznacz NOT RUN.
**Expected result:** C19–C24 z dowodami, tabletop oddzielnie od runtime.

### Exercise 6 – Handover i cleanup (C25)
1. W Capstone_Handover.md wpisz status każdego B01–B16 i C01–C30, link do prywatnego dowodu, właściciela i ograniczenia.
2. Oblicz punkty wyłącznie wg rubryki, bez podwójnego liczenia. Brak runtime nie zastępuje się PASS z tabletop.
3. Rozlicz approvals, linki, ACL i zasoby zgodnie z Cleanup oraz rejestrem; pozostawienie wymaga ownera i terminu. Nie usuwaj współdzielonych zasobów.
4. Przekaż raport prowadzącemu, zamknij sesje.
**Expected result:** 16 wymagań, 30 rozliczonych przypadków i jawny status odbioru.
