# Rejestr zasobów i zależności

Nazwy zgodne z Instructor Edition; host/GUID przekazywane prywatnie. Skrypty mają jawne ograniczenia nazw witryn. Nie dodawaj sufiksu do adresu oczekiwanego przez skrypt bez przeglądu kodu. Wspólny tenant: jedna grupa wykonuje zmiany na konkretnym zasobie naraz; inne obserwują lub korzystają z odrębnych tenantów. Nie zakładaj izolacji grup przez samą nazwę.

| Zasób | Lab | Owner | Zachowaj do |
|---|---|---|---|
| LAB55238-M02-Portal, LAB55238-M02-HR | LAB02 | prowadzący/site owner | koniec LAB02 lub Capstone wg decyzji |
| LAB55238-M02-IT | LAB02 | prowadzący/site owner | koniec LAB02 lub Capstone wg decyzji |
| LAB55238-M02-ACL | LAB02 | owner | koniec LAB02 |
| disposable non-group/non-hub site M02 | demo prowadzącego M02 | prowadzący | restore i weryfikacja |
| testowe konta i provisionowane OneDrive A/B | LAB03 | prowadzący | koniec kursu |
| LAB55238-M03-Profiles / strona i przygotowany targeted link | LAB03 | site owner | koniec LAB03; nie usuwać cudzych zasobów |
| M03Share.txt w OneDrive A | LAB03 | LAB-A | po cofnięciu linku i weryfikacji A/B |
| LAB55238-M04-Purchases / PurchaseRequests, PurchaseDecisionLog | LAB04 | maker/owner | Capstone |
| dedykowany flow LAB04, testowe połączenia i approvals | LAB04 | maker/approver | rozliczyć uruchomienia, wyłączyć po LAB04; ponownie zatwierdzić przed Capstone |
| LAB55238-M05-HR, LAB55238-M05-IT / LabDocuments | LAB05 | owner | LAB06; zachować do Capstone jeśli używane |
| LAB55238-M05 term group, Departments, LAB55238-M05-Policy | LAB05 | prowadzący | Capstone jeśli używane / cleanup zależności |
| M06Public.docx, M06Restricted.docx w HR / LabDocuments | LAB05–LAB06 | owner | Capstone jeśli używane; zachować ACL A/B i Reference |
| lokalne mapowanie LAB55238M06Reference i zatwierdzony wolny RefinableStringXX | LAB06 | prowadzący | po Capstone jeśli używane; przywrócić baseline tylko jeśli zmieniono w labie |
| M05ITPolicy.docx w IT / LabDocuments | LAB05 | owner | koniec LAB06 / cleanup zależności |
| LAB55238-M07-Apps / site catalog, testowa strona i aplikacja | LAB07 | prowadzący | cleanup wyłącznie testowej aplikacji po LAB07 |
| pakiety SPFx V1/V2, opcjonalny V3 | LAB07 | prowadzący | źródło komponentu i instrukcja Phase03N; pakiety NOT PROVIDED, zbudować i zweryfikować przed runtime |
| LAB55238-M08-Compliance, M08Audit.docx, M08DlpPositive.docx, M08DlpNegative.docx | LAB08 | compliance/owner | koniec kursu zgodnie z polityką; pliki generowane lokalnie przez Phase03N |
| zatwierdzona izolowana symulacja DLP i klasyfikator | LAB08 | compliance | NOT PROVIDED; read-only, cleanup tylko po zatwierdzeniu |
| LAB55238-M09-Ops / syntetyczna biblioteka i M09Recovery.txt | LAB09 | owner | recovery validation; bez hold konfliktu |
| zatwierdzony baseline M09 i dowody odzyskiwania | LAB09 | prowadzący | Capstone; rzeczywiste pliki prywatnie poza Git |
| LAB55238-Portal, LAB55238-IT, opcjonalny LAB55238-Projects | Capstone | owner | final review |
| ITDocumentation, CAP-IT-Policy.docx, chroniony dokument IT, ITRequests | Capstone | owner | przygotować, zweryfikować ACL i oddać ownerowi |
| przygotowane zasoby M04/M05/M06/M08/M09 i dowody | Capstone | odpowiedni owner | ponownie zatwierdzić zakres; nie odtwarzać usuniętych zasobów bez zgody |

Prowadzący uzupełnia lokalnie: rzeczywisty locator, owner, termin utworzenia, zależności, approval, cleanup status. Zasoby o zasięgu tenantowym (Term Store, gallery, hub, app/API consent, Purview) wymagają osobnego zatwierdzenia. Rejestr nie jest skryptem provisioning.

[Phase03N – generator i materiały](../assets/README.md).