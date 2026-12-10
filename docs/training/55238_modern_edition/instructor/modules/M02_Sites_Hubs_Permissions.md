# M02 – Sites, Hub Sites & Permissions

Status: DRAFT / IMPLEMENTED, runtime NOT RUN. Czas: 165 min (65 wykład, 45 demo, 55 praktyka). Źródła dotyczące sharingu, hubów i odzyskiwania sprawdzone 2026-12-10. Publiczny materiał autorski.

## Cele
Uczestnik dobiera typ witryny; projektuje płaską architekturę; rozróżnia członkostwo grupy M365, ACL witryny i skojarzenie z hubem; diagnozuje sharing; odtwarza laboratoryjną witrynę.

## Preflight
Osobny tenant komercyjny, SharePoint Administrator, właściciel i dwa konta testowe (member i visitor bez dostępu do wybranej witryny), MFA. Gość wyłącznie jeżeli zatwierdzony i wspierany licencyjnie. Nie zmieniamy polityk całego tenantu. SPO Shell na Windows; PS7 z importem zgodności jak w M01. Wszystkie witryny LAB55238-M02 mają być nowymi zasobami testowymi, nigdy istniejącym portalem produkcyjnym.

## 1. Flat architecture (10 min)
Klasyczne podwitryny tworzą hierarchię adresów i często dziedziczenia. Płaska struktura niezależnych site collections umożliwia osobne cykle życia, właścicieli, polityki i skojarzenia. Nie oznacza braku logicznej hierarchii: nawigacja, hubs i wyszukiwanie łączą witryny. Migracja podwitryn wymaga oceny adresów, linków, ACL, metadanych i integracji, a nie mechanicznego spłaszczenia.

## 2. Typy witryn (10 min)
| Typ | Cel | Model dostępu |
|---|---|---|
| Communication | Publikacja informacji wielu odbiorcom | właściciele, redaktorzy, odwiedzający |
| Team z grupą M365 | Współpraca zespołu | członkostwo grupy, dodatkowe ACL SPO wymagają kontroli |
| Team bez grupy | współpraca bez pełnego zestawu usług grupy | grupy SharePoint i uprawnienia lokalne |
| Witryna kanału prywatnego/udostępnionego | pliki kanału Teams | członkostwo zarządzane z Teams |

Grupa Microsoft 365 wiąże zasoby różnych usług; bezpośredni dostęp do pliku SharePoint nie daje automatycznie członkostwa w grupie. Nie zmieniaj niezależnie członkostwa witryn kanałowych.

## 3. Hub, Home Site, nawigacja (15 min)
Home Site jest rolą witryny w intranecie; hub grupuje powiązane witryny, branding, nawigację i kontekst wyszukiwania. Nie są to synonimy. Jedna witryna może pełnić obie role. Global Navigation SharePoint App Bar i nawigacja hubów to różne mechanizmy; konfiguracja Home Site może mieć wpływ ogólnoorganizacyjny i pozostaje koncepcyjna w tym module. Hub-to-hub rozszerza organizację wyszukiwania, nie tworzy hierarchii ACL.

```mermaid
flowchart TD
 H[Portal - Communication Site / Hub] -. association .-> I[IT Team Site]
 H -. association .-> R[HR Communication Site]
 I --> D[Dokumenty IT]
 R --> P[Procedury HR]
 A[IT Members] --> I
 B[HR Visitors] --> R
 V[Portal Visitors] --> H
```
Skojarzenie z hubem domyślnie nie zmienia ACL. Opcjonalna synchronizacja odwiedzających może nadać dodatkowy dostęp do skojarzonych witryn; wymaga świadomej decyzji i testów. W demo pozostaje wyłączona. Audience targeting nie jest zabezpieczeniem.

## 4. Uprawnienia i dziedziczenie (15 min)
Role Owners, Members, Visitors opisują typowy model; poziomy Full Control, Edit, Read zależą od przypisania. Grupy Entra i M365 oraz grupy SharePoint nie są tym samym. Biblioteka, folder i element mogą mieć unikatowe uprawnienia. Przerwanie dziedziczenia zwykle kopiuje bieżące przypisania w GUI; samo przerwanie nie odbiera dostępu. Przywrócenie dziedziczenia usuwa lokalne przypisania; przed zmianą udokumentuj stan. Dostęp jest sumą stosownych nadań, z zastrzeżeniem dodatkowych polityk dostępu. Limited Access umożliwia dotarcie do udostępnionego zasobu i nie oznacza ogólnego prawa odczytu. Nie usuwaj go mechanicznie.
Przykład: użytkownik ma dostęp przez grupę i link; usunięcie tylko bezpośredniego przypisania nie wystarczy. Preferuj granice witryn/bibliotek zamiast tysięcy unikatowych ACL. Sprawdzaj faktyczny dostęp w odrębnej sesji użytkownika.

## 5. External Sharing (10 min)
Od najbardziej restrykcyjnego: Disabled (tylko organizacja), ExistingExternalUserSharingOnly (istniejący goście), ExternalUserSharingOnly (nowi i istniejący goście), ExternalUserAndGuestSharing (Anyone, jeżeli dostępne). Poziom tenantowy jest sufitem, witryna może być bardziej restrykcyjna. Dodatkowe ograniczenia mogą wynikać z Entra B2B, domen, etykiety, CA, członkostwa i polityk. Default link type jest domyślną propozycją, nie dowodem efektywnego dostępu. Link Anyone może umożliwiać anonimowy dostęp do pliku/folderu, nie oznacza anonimowego członkostwa witryny. Preferuj Specific people w scenariuszu partnera; nie włączaj Anyone dla ćwiczenia.
Dane odczytuj per site (Get-SPOSite -Identity), ponieważ Limit/Filter mogą zwrócić wartości domyślne niektórych właściwości, w tym SharingCapability.

## 6. Lifecycle (5 min)
Wniosek, właściciel, klasyfikacja, provisioning, przegląd aktywności, archiwizacja/lock, decyzja o usunięciu, odzyskanie. Usunięta witryna SPO jest zwykle zachowana 93 dni; powiązane zasoby grupy M365 mają odrębny cykl odzyskiwania (typowo 30 dni). Retencja/hold może blokować usunięcie. Nie omijaj blokad. Demo wykorzystuje oddzielną pustą Communication Site bez grupy, hubu i powiązań Teams; bez permanent delete.

## Demonstracje (45 min)
- [DEMO-M02-01](../demonstrations/DEMO-M02-01_Hub.md) – 15 min.
- [DEMO-M02-02](../demonstrations/DEMO-M02-02_Permissions.md) – 15 min.
- [DEMO-M02-03](../demonstrations/DEMO-M02-03_Restore.md) – 15 min.
Witryny i konta przygotuj przed zajęciami. Propagacja może wykraczać poza budżet; nie deklaruj PASS bez dowodu.

## Praktyka (55 min)
20 min: projekt HR/IT/Finance z odrębnymi ACL i właścicielami. 20 min: odczyt polityk trzech witryn, test dostępu i analiza różnic. 15 min: zaprojektuj lifecycle i decyzję o odzyskiwaniu. Uczestnik uzasadnia, dlaczego samo ukrycie linku lub skojarzenie z hubem nie zabezpiecza danych.

## Scenariusz korporacyjny
Portal ogólnofirmowy publikuje procedury; HR ma ograniczoną bibliotekę wynagrodzeń, IT współpracuje w Teams, partner korzysta z osobnej witryny o ograniczonym sharingu. Rozdziel granice bezpieczeństwa od nawigacji. Dla każdej witryny określ dwóch właścicieli, odbiorców, klasyfikację, dopuszczalne udostępnianie, termin przeglądu i odzyskiwanie.

## Pytania kontrolne
Czy hub nadaje dostęp? Jak odróżnić członkostwo M365 od ACL? Co się stanie po przywróceniu dziedziczenia? Dlaczego polityka tenantowa i lokalna nie wystarczą do ustalenia dostępu konkretnej osoby? Jakie zasoby grupy mogą mieć inny cykl odzyskiwania?

## Materiały repo
- [Checklista Hub Site](../../../../checklists/Checklista_Hub_Site_SharePoint_Online.md)
- [Portal korporacyjny](../../../../modules/corporate_portal_deployment/README.md)
- [Runbook M02](../troubleshooting/M02_Runbook.md)
Istniejąca paczka portalu ma tryb planowania i wdrożenia; nie uruchamiamy jej z Apply w tym module. Jej kod i aktualność nie są jeszcze zwalidowane w Phase 02C.

## Źródła
- https://learn.microsoft.com/en-us/sharepoint/planning-hub-sites
- https://learn.microsoft.com/en-us/sharepoint/create-hub-site
- https://learn.microsoft.com/sharepoint/modern-experience-sharing-permissions
- https://learn.microsoft.com/en-us/sharepoint/external-sharing-overview
- https://learn.microsoft.com/en-us/sharepoint/change-external-sharing-site
- https://learn.microsoft.com/en-us/sharepoint/restore-deleted-site-collection
- https://learn.microsoft.com/powershell/module/sharepoint-online/get-sposite
