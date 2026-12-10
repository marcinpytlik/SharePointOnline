# DEMO-M02-03 – Usunięcie i odzyskanie witryny

15 min plus możliwe oczekiwanie na propagację. Operacja zmienia stan usługi. Dozwolona tylko w osobnym tenantcie laboratoryjnym po jawnej zgodzie prowadzącego.

Preflight: nowa pusta Communication Site LAB55238-M02-Restore z unikatowym sufiksem. Nie jest root site, Home Site, hubem, witryną grupy M365 lub Teams, nie ma powiązań ani rzeczywistych danych. Zweryfikuj właściciela, dokładny URL i brak polityk blokujących usunięcie. Jeżeli nie można potwierdzić któregokolwiek warunku, BLOCKED; pokaż proces koncepcyjnie.

1. Active sites: wybierz dokładnie testową witrynę, ponownie sprawdź nazwę i URL, wykonaj Delete w GUI po potwierdzeniu.
2. Deleted sites: odszukaj dokładny URL. Odczyt w SPO Shell: Get-SPODeletedSite -Identity <URL-testowy>.
3. W Deleted sites wybierz Restore. Alternatywa tylko zamiast GUI: Restore-SPODeletedSite -Identity <URL-testowy> po sprawdzeniu tożsamości zasobu.
4. Sprawdź Active sites, bezpośredni URL i dostęp właściciela. Jeżeli propagacja trwa, zapisz NOT RUN dla nieukończonego testu i dokończ w oknie walidacji.
5. Pozostaw odtworzoną witrynę do późniejszego kontrolowanego cleanupu.

Nie wykonuj Remove-SPODeletedSite, nie wymuszaj usunięcia, nie modyfikuj retencji/hold. Odzyskanie jest rollbackiem demonstracji; nie jest gwarancją pełnego odtworzenia zasobów grupy. 93 dni dotyczy usuniętej witryny, nie wszystkich zasobów M365.
Dowody: stan Active/Deleted/Active, dostęp, czas UTC. NOT RUN.
Źródła: https://learn.microsoft.com/en-us/sharepoint/delete-site-collection ; https://learn.microsoft.com/en-us/sharepoint/restore-deleted-site-collection
