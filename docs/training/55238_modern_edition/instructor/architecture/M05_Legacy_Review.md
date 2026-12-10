# M05 – Przegląd istniejących skryptów (statyczny)

2026-12-10. Nie uruchomiono skryptów ani nie zmieniono ich kodu.

| Plik | Obserwacja | Decyzja |
|---|---|---|
| Deploy-CorporateTermStore.ps1 | -Apply warunkuje zmiany; wszystkie nowe zestawy otwarte; ClientId opcjonalny; SilentlyContinue przy odczycie | zachować, nie uruchamiać Apply w M05; w przyszłości jawny ClientId, per-set submission policy, rozróżnienie not found/access error |
| Add-RootSiteColumns-To-SubsitesLibraries.ps1 | klasyczne podwitryny; brak jawnego ClientId; brak plan-only; gdy nie podano bibliotek, wybiera wszystkie widoczne dokumentowe; porównanie tylko internal name; kopiowanie SchemaXml | legacy/migracja, nie rekomendować dla niezależnych site collections; przed ponownym użyciem jawny scope, dry-run, GUID i zależności taxonomy |

Brak jawnego ClientId nie dowodzi błędu runtime (PnP może mieć domyślną konfigurację aplikacji), ale osłabia powtarzalność. SilentlyContinue nie pozwala bezpiecznie uznać odmowy dostępu za brak obiektu. Kopia Field XML nie gwarantuje prawidłowych lokalnych zależności taxonomy ani publikacji typu zawartości.

Nowoczesna ścieżka: zamknięty słownik, centralny typ, publish, pobranie do konkretnej biblioteki, odczyt schematu i test dokumentu. Istniejące skrypty pozostają nienaruszone; osobny refactoring wymaga testów.
