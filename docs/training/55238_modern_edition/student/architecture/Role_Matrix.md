# Role i separacja obowiązków

| Alias | Odpowiedzialność | Granice |
|---|---|---|
| LAB-ADMIN | Prowadzący SharePoint Administrator | tylko tenant lab; nie jest automatycznie ownerem danych |
| LAB-OWNER | Właściciel przypisanej witryny | lokalne zasoby, nie tenant settings |
| LAB-A | zwykły członek / pozytywna kontrola | przypisany dostęp |
| LAB-B | zwykły czytelnik / negatywna kontrola | bez dostępu do chronionego dokumentu |
| LAB-MAKER | maker Power Platform | przypisane środowisko, zatwierdzone połączenia |
| LAB-APPROVER | testowy zatwierdzający | syntetyczne wnioski |
| LAB-COMPLIANCE | prowadzący z właściwą rolą Purview | odczyt i zatwierdzona symulacja |
| LAB-AUDIT | uprawniony czytelnik audytu | ograniczony zakres, bez eksportu surowych danych |
| LAB-APPADMIN | uprawniony administrator aplikacji | consent tylko przez osobę uprawnioną |

Alias to nie UPN ani rzeczywista nazwa grupy. Role mogą być rozdzielone na więcej kont. A/B muszą mieć odrębne sesje; nie testuj negatywnie na koncie admina. Funkcje wymagające licencji lub roli prowadzącego: tabletop jeśli brak dostępu. Zapisz status w Evidence, nie rozszerzaj własnych praw.
