# M08 – Runbook

| Objaw | Hipoteza | Dowód / działanie | Test |
|---|---|---|---|
| Etykieta niedostępna | publikacja, scope, licencja | label policy i klient | test uprawnionym kontem |
| Plik nieotwieralny | szyfrowanie lub ACL | klasyfikacja, prawa i tożsamość | kontrolowany dostęp |
| Site quota rośnie | wersje, kosz, PHL | storage metrics, zakres retention/hold | eskalacja Compliance |
| Nie można usunąć witryny | retention lub eDiscovery hold | policy lookup, sprawa i stan propagacji | decyzja właściciela polityki |
| DLP nie wykrywa | zakres, klasyfikator, propagacja | simulation results i kontrola pozytywna | syntetyczny plik |
| DLP blokuje poprawny proces | false positive, reguły nakładające się | reguła, wyjątki i alerty | zatwierdzony pilot |
| Audit pusty | opóźnienie, czas, scope, licencja | znane zdarzenie, GUI i rola | pozytywna kontrola |
| Audit 403 | RBAC | Audit Reader i zakres administracyjny | minimalna rola |
| eDiscovery nie pokazuje danych | uprawnienia sprawy, indeks, zakres | case membership i search diagnostics | autoryzowany test |

Nie zwalniaj hold i nie zmieniaj retencji w celu naprawienia quota. Nie usuwaj PHL. Nie publikuj AuditData ani treści wyników DLP. Dokumentuj UTC, zakres, dowody i decyzje.
