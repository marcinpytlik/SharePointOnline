# M03 – Runbook

| Objaw | Hipoteza | Dowód / działanie | Weryfikacja |
|---|---|---|---|
| Profil nieaktualny | źródło atrybutu lub propagacja | porównaj Entra i SPO, czas zmiany, źródło hybrydowe | ponowny odczyt |
| Użytkownik nie widzi linku | targeting, grupa, propagacja | odrębna sesja, membership | widoczność i niezależny test ACL |
| OneDrive niedostępny | provisioning, licencja, CA, lock/archive | admin center, stan konta, polityka, Service Health | właściwe konto i URL |
| Graph 403 | rola lub scope | Get-MgContext, zgody i rola raportowa | minimalny dostęp |
| Raport różni się od GUI | data, okres, zakres | porównaj refresh date i jednostki | ten sam okres |
| Sync client pokazuje konflikt | plik, ścieżka, konto, sieć | status klienta i test web; zabezpiecz lokalne niezapisane zmiany | synchronizacja próbki |
| OneDrive byłego pracownika read-only/archive | stan licencji i billing | raport unlicensed accounts, data, retencja | zatwierdzona ścieżka odzyskania |
| Usunięcie blokowane | retention/hold | compliance review | bez obchodzenia blokady |

Nie resetuj klienta synchronizacji przed zabezpieczeniem lokalnych zmian. Nie dodawaj admina do osobistego OneDrive bez zatwierdzenia. Raporty szczegółowe mogą zawierać dane osobowe, nie publikuj ich w Git.
