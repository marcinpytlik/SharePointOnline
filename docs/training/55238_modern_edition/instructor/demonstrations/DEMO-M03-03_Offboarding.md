# DEMO-M03-03 – Offboarding pracownika (tabletop)

10 min. Symulacja na danych syntetycznych, bez zmian kont, licencji, hold, billing i uprawnień. Przykład: pracownik odchodzi, dokumenty projektu znajdują się w OneDrive, część objęta hold, właściciel biznesowy wskazany.

| Krok | Odpowiedzialny | Dowód / bramka |
|---|---|---|
| Potwierdzenie odejścia i czasu blokady | HR / Security | zatwierdzone zgłoszenie |
| Blokada dostępu i odwołanie sesji | Entra admin | weryfikacja logowania, stan tokenów |
| Identyfikacja OneDrive i klasyfikacja danych | SPO admin / Compliance | właściwy zasób, hold, retencja |
| Decyzja o czasowym dostępie | właściciel danych / Security | zakres, okres, zgoda, audyt |
| Przekazanie dokumentów do witryny zespołu | owner / SPO admin | liczba, próbki, metadane, wersje, ACL |
| Decyzja o licencji i usunięciu konta | IT / Compliance | daty, retencja, unlicensed billing/storage |
| Kontrola po przekazaniu | SPO admin | odebrane tymczasowe dostępy, potwierdzony owner |
| Zamknięcie | HR / IT | dowody, terminy dalszej kontroli |

Nie opóźniaj blokady logowania tylko po to, aby skopiować dokumenty. Kopiowanie nie może naruszać hold ani polityk; nie gwarantuje zachowania wersji i ACL. Nie wykonuj trwałego usunięcia, nie zmieniaj retencji. Przejrzyj koncepcyjnie 30 dni retencji po usunięciu konta, 93 dni domyślnego punktu archive/kosza konta bez licencji, oraz dodatkowy cykl 365 nieopłaconych dni dla odpowiednich kont po 1 lipca 2026. Potwierdź aktualny harmonogram dla konkretnego tenantu.

Dowód: wypełniona tabela decyzji i ryzyk; brak rzeczywistych operacji. NOT RUN (tabletop). Źródła: https://learn.microsoft.com/en-us/sharepoint/retention-and-deletion ; https://learn.microsoft.com/en-us/sharepoint/unlicensed-onedrive-accounts ; https://learn.microsoft.com/sharepoint/standard-storage-unlicensed-onedrive-accounts
