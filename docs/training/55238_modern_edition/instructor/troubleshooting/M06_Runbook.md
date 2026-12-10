# M06 – Runbook

| Objaw | Hipoteza | Dowód / działanie | Test |
|---|---|---|---|
| Nowy dokument niewidoczny | crawl jeszcze nie nastąpił | bezpośredni URL, czas zapisu, ustawienia indeksowania | późniejszy odczyt |
| Brak crawled property | pole nieużyte lub niezindeksowane | internal name, niepusta wartość, search schema | odczyt po crawl |
| Alias nie działa | błędne mapowanie lub Queryable | zakres, mapping, typ właściwości | test ograniczenia po reindex |
| Właściwość nie wraca | Retrievable lub select properties | schema i API | odczyt żądanych właściwości |
| Wyniki A i B różne | ACL lub scope | bezpośredni dostęp i identyczne query | macierz pozytywna/negatywna |
| Brak trafienia obu kont | indeks lub query | pozytywna kontrola, Path i FileName | prostsze zapytanie |
| GUI i API różne | ranking, scope, deduplikacja | sprawdź parametry i powierzchnię | porównaj konkretne dokumenty |
| 401/403/429 | tożsamość, uprawnienia, throttling | logi, Retry-After, zatwierdzone zgody | kontrolowany test |

Nie uruchamiaj wielokrotnie reindex całej witryny, nie rozszerzaj ACL do diagnozowania search, nie publikuj fragmentów dokumentów ani tokenów. Zapisuj daty UTC i syntetyczne identyfikatory.
