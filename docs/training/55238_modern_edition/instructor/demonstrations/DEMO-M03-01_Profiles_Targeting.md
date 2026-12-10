# DEMO-M03-01 – Profiles & Audience Targeting

10 min. Preflight: dwa testowe konta A/B, oba mają Read do testowej Communication Site i strony docelowej; A należy do grupy odbiorców, B nie. Właściciel witryny może edytować nawigację. SharePoint Administrator do odczytu profili.

1. Porównaj Department i Job title w Entra i SharePoint admin center > More features > User profiles > Manage User Profiles. Nie zmieniaj atrybutów; odnotuj rozbieżności i czas UTC.
2. Włącz audience targeting w nawigacji testowej, jeśli wcześniej wyłączony; dodaj nowy link do syntetycznej strony i skieruj do grupy A. Zapisz stan początkowy.
3. Po propagacji otwórz witrynę w dwóch odrębnych sesjach. A widzi link, B nie. Oba konta otwierają bezpośredni URL strony, bo ACL nie został zmieniony.
4. Usuń link, przywróć ustawienie targeting tylko jeśli zostało zmienione w demo. Potwierdź dostęp bezpośredni obu kont.

Wynik: macierz widoczności i dostępu; brak propagacji oznacza NOT RUN lub BLOCKED, nie PASS. Nie publikuj profili. Źródła: https://learn.microsoft.com/en-us/sharepoint/manage-user-profiles ; https://learn.microsoft.com/en-us/sharepoint/user-profile-sync
