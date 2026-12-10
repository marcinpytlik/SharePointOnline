# DEMO-M07-03 – Aktualizacja i wycofanie

13 min. Preflight: v1 z M07-01, v2 tego samego solution ID, wyższa wersja, sprawdzony manifest, kopia źródła i aktywów v1, plan powrotu i zgoda. Brak danych rzeczywistych. Bez pakietów BLOCKED.

1. Zapisz stan v1, hash, dostępność i zainstalowaną wersję. Sprawdź stronę testową.
2. Załaduj v2 do lokalnego katalogu; w modelu instalacji wykonaj upgrade testowej aplikacji. Nie przełączaj tenant-wide.
3. Porównaj wynik skryptu i GUI, przetestuj stronę jako zwykły użytkownik. Zapisz wersję i wynik.
4. Tabletop błędu v2: przygotuj forward rollback (kod v1 z wyższą wersją), sprawdź kompatybilność konfiguracji i danych; wykonanie tylko jeśli dodatkowy pakiet jest dostępny i zweryfikowany, inaczej NOT RUN.
5. Cleanup: usuń instancje ze strony, wycofaj rejestracje rozszerzeń jeśli występują, odinstaluj testową aplikację i usuń jej pakiet po sprawdzeniu zależności. Nie odwołuj współdzielonych zgód i nie kasuj całego katalogu. Potwierdź brak instancji i brak niezamierzonych zmian.

NOT RUN. Źródło: https://learn.microsoft.com/en-us/sharepoint/dev/apis/alm-api-for-spfx-add-ins
