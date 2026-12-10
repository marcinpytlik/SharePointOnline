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
