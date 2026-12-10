# DEMO-M02-01 – Hub i portal

15 min; kontrolowane zmiany wyłącznie w dedykowanym tenantcie. Preflight: przygotowane nowe Communication Site LAB55238-M02-Portal i LAB55238-M02-HR; konto A ma dostęp do portalu, ale nie HR; właściciel HR dostęp ma. Zapisz URL, istniejące skojarzenie i uprawnienia. Obie witryny bez synchronizacji hub permissions.

1. Admin center > Active sites > wybierz portal > Hub > Register as hub site. Nazwij LAB55238-M02; ogranicz osoby uprawnione do skojarzeń.
2. W Active sites wybierz HR > Hub > Associate with a hub; wybierz testowy hub.
3. Dodaj link HR do nawigacji huba z konta właściciela, bez nadawania dostępu.
4. Sprawdź skojarzenie w GUI i przez Get-SPOHubSite -Identity <URL-HR> (odczyt, sesja SPO z M01). Zweryfikuj nawigację po propagacji.
5. Otwórz bezpośredni URL HR kontem A i właścicielem w osobnych profilach przeglądarki. A ma odmowę, właściciel ma dostęp. Jeśli A uzyska dostęp, zbadaj istniejące ACL, grupy i synchronizację; nie zaliczaj.
6. Home Site i Global Navigation omawiaj na diagramie, bez zmian globalnych. Wykorzystaj checklistę portalu.

Rollback: usuń dodany link, odłącz HR przez Active sites > Hub, wyrejestruj wyłącznie testowy hub po sprawdzeniu wszystkich skojarzeń. Sprawdź ponownie ACL. Jeżeli zasoby pozostają na kolejny lab, odnotuj świadome odroczenie rollbacku.
Dowody: stan skojarzenia, wyniki dwóch kont, czas UTC. NOT RUN.
Źródła: https://learn.microsoft.com/en-us/sharepoint/create-hub-site ; https://learn.microsoft.com/en-us/sharepoint/planning-hub-sites

Przed LAB02: demonstracja ma odrębny baseline (A bez dostępu HR). Prowadzący zatwierdza i weryfikuje baseline studenta zgodnie z LAB02 (A dostęp HR, B odmowa), nie przenosi wyników demo jako dowodu labu. Get-SPOHubSite obsługuje lookup skojarzonej witryny wg https://learn.microsoft.com/en-us/powershell/module/microsoft.online.sharepoint.powershell/get-spohubsite ; opcjonalnie porównaj HubSiteId z Get-SPOSite.
