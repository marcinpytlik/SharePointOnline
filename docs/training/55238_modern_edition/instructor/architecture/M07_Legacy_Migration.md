# M07 – Macierz migracji (2026-12-10)

| Legacy | Kierunek docelowy | Test / ryzyko |
|---|---|---|
| SharePoint-hosted Add-in | SPFx web part/extension | migracja danych app web, UX, ACL |
| Provider-hosted Add-in | SPFx + backend/API Entra | token audience, API, dane i hosting |
| ACS app-only | Entra application identity, certyfikat lub wspierana managed identity | zakres API, Sites.Selected i jawne granty |
| AppRegNew / AppInv | Entra app registration i consent | nie przenosić automatycznie dawnych szerokich praw |
| Klasyczny custom UI | SPFx / wspierane funkcje modern | kompatybilność i dostępność |

Add-ins i ACS zakończyły działanie w SPO 2 kwietnia 2026. Odnowienie sekretu nie przywraca funkcji. Nie dotyczy automatycznie wszystkich scenariuszy SharePoint Server. REST/CSOM/SPFx pozostają odrębnymi technologiami.

Proces: inventory → właściciel i zależności → eksport danych wspieranym sposobem → projekt tożsamości → pilot → test ACL i integracji → cutover → usunięcie starego dostępu po akceptacji. Nie obiecuj odzyskania niedostępnych app webs. Nie uruchamiaj starych mechanizmów auth.
Źródło: https://learn.microsoft.com/sharepoint/dev/sp-add-ins/add-ins-and-azure-acs-retirements-faq
