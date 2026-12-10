# M01 – Runbook diagnostyczny

| Objaw | Hipoteza | Dowód / działanie | Weryfikacja |
|---|---|---|---|
| Connect-SPOService nieznany | moduł niezaładowany | Get-Module -ListAvailable; Get-Command; sprawdź host | import i odczyt |
| Brak UseSystemBrowser | nieodpowiednie wydanie modułu | Get-Command .Parameters; kontrolowana aktualizacja | ponowne połączenie |
| Błąd logowania | MFA, CA, niewłaściwy tenant | logi Entra, kod i correlation ID, czas UTC | ponowne logowanie zgodne z polityką |
| Graph 401 | kontekst lub token | Get-MgContext (bez publikacji danych), poprawny endpoint | nowa sesja |
| Graph 403 | scope lub rola | porównaj delegated permission i rolę; nie dodawaj Global Admin automatycznie | odczyt minimalną rolą |
| PnP brak ClientId | brak własnej rejestracji | sprawdź aplikację, redirect URI i zgody | Get-PnPWeb w testowej witrynie |
| Witryna istnieje, użytkownik 403 | ACL, sharing, CA | test konta, właściciel, logi i polityki | test pozytywny i negatywny |
| 429/503 | throttling lub problem usługi | Retry-After, Service Health, zmniejsz równoległość | kontrolowane ponowienie; nie zapętlaj |

Nie traktuj kodu HTTP jako dowodu jednej przyczyny. Zbieraj minimalne informacje; nie publikuj tokenów, pełnych logów ani identyfikatorów klientów. Nie omijaj CA i nie wyłączaj MFA.

## Źródła
https://learn.microsoft.com/en-us/troubleshoot/sharepoint/administration/connect-sposervice-error
https://learn.microsoft.com/graph/throttling
https://pnp.github.io/powershell/articles/authentication.html
