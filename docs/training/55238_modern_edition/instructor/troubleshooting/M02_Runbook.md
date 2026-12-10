# M02 – Runbook

| Objaw | Hipoteza | Dowód / działanie | Weryfikacja |
|---|---|---|---|
| Hub niewidoczny | brak skojarzenia, propagacja | Active sites, Get-SPOHubSite | GUI po propagacji |
| Użytkownik widzi link, nie otwiera witryny | nawigacja nie jest ACL | bezpośredni URL, grupy, polityki | test dwoma kontami |
| Dostęp po odebraniu grupy | inne nadanie lub link | Manage access, Check permissions, członkostwo | ponowny test użytkownika |
| Sharing wyszarzony | tenant/site/Entra/label | odczyt obu poziomów i ograniczeń | bez rozszerzania polityki |
| Różne wartości SharingCapability | odczyt zbiorczy domyślny | Get-SPOSite -Identity | porównanie GUI |
| Nie można usunąć witryny | hold, hub, root, group | sprawdź zależności i retencję | eskalacja, bez obchodzenia |
| Restore nie jest widoczne od razu | propagacja lub kolizja adresu | Deleted sites, Active sites, stan usługi | odczyt i test dostępu |

Nie rozwiązuj problemów przez dodawanie Global Administrator, resetowanie wszystkich ACL lub włączanie Anyone. Nie publikuj raportów z nazwami użytkowników. 
Źródła: https://learn.microsoft.com/en-us/troubleshoot/sharepoint/sharing-and-permissions/sharing-options-grayed-out-when-sharing-from-sharepoint-online-or-onedrive ; https://learn.microsoft.com/en-us/sharepoint/restore-deleted-site-collection
