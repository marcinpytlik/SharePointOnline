# M05 – Runbook

| Objaw | Hipoteza | Dowód i działanie | Test |
|---|---|---|---|
| Brak możliwości edycji term set | rola lub scope | Term Store roles, grupa i zestaw | minimalna rola |
| Nie można dodać terminu | Closed lub brak uprawnień | submission policy i konfiguracja kolumny | zatwierdzony termin |
| Identyczna etykieta, inny termin | inny GUID / język | porównaj GUID i term set | wybór właściwego terminu |
| Typ nie pojawia się w bibliotece | publikacja, brak pobrania, propagacja | Gallery, Add content type, stan biblioteki | ponowny odczyt |
| Pole nie dotarło po republish | opóźnienie lub inny typ | porównaj ID typu i FieldLinks | odczyt po propagacji |
| Typ lokalny o tej samej nazwie | odrębna definicja | porównaj ID, nie samą nazwę | kontrolowana migracja |
| TermSetId pusty w raporcie | pole nie-taxonomy lub brak wartości w XML | sprawdź TypeAsString i konfigurację w GUI; nie wnioskuj o braku powiązania tylko z raportu | niezależny odczyt |
| PnP nie łączy | ClientId, host, CA, consent | wersja modułu, rejestracja i logi Entra | świeża sesja |

Nie kasuj centralnych typów ani terminów w celu naprawienia propagacji. Nie kopiuj XML w ciemno. Rejestruj czas UTC, identyfikator i status, bez danych klientów.
