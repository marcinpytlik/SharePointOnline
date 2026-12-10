# M07 – Runbook

| Objaw | Hipoteza | Dowód / działanie | Test |
|---|---|---|---|
| Pakiet niewidoczny | niewłaściwy katalog lub scope | URL, katalog, status deploy | odczyt właściwego katalogu |
| Web part niedostępny | brak install lub deploy | wersje, manifest, zakres | nowa strona testowa |
| Błąd ładowania | CDN, assets, CSP, wersja | browser dev tools bez tokenów, hash i URL zasobu | kontrolowany test |
| Graph 403 | consent, ACL, token audience | API access, tożsamość i wymagany scope | minimalny dostęp |
| Nie działa ACS | retirement | typ uwierzytelniania i data | migracja Entra, nie odnowienie sekretu |
| Upgrade nie działa | ID/wersja/instancja | catalog vs installed version, ALM log | zatwierdzony pakiet |
| Wycofanie niekompletne | pozostałe instancje lub extension registration | strony, listy, Tenant Wide Extensions | kontrola zależności |

Nie rozszerzaj zgód globalnych w celu naprawienia pojedynczego web partu. Nie publikuj tokenów ani pakietów klienta. PnP jest community-supported; sprawdź wersję i dostępność cmdletów.
