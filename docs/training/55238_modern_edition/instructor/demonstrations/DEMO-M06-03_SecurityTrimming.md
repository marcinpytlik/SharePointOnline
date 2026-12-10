# DEMO-M06-03 – Security Trimming

8 min. Dwa zwykłe konta testowe A/B, osobne sesje przeglądarki i osobne procesy PS7. A ma dostęp do M06Public.docx i M06Restricted.docx; B tylko do M06Public.docx. ACL ustaw przed indeksowaniem, sprawdź brak dodatkowych linków i członkostwa. Oba pliki w tej samej labowej witrynie. Nie testuj app-only.

| Konto | Bezpośredni Public | Search Public | Bezpośredni Restricted | Search Restricted |
|---|---|---|---|---|
| A | dostęp | trafienie | dostęp | trafienie |
| B | dostęp | trafienie | odmowa | brak trafienia |

1. Sprawdź bezpośredni dostęp obu kont do obu dokumentów.
2. W każdej świeżej sesji wykonaj identyczny skrypt dla obu nazw plików. Potwierdź wybrane konto w interaktywnym logowaniu; nie zapisuj danych tożsamości w repo.
3. Porównaj wyniki z macierzą; pozytywne kontrole A/B muszą działać. Brak trafienia B przy braku trafienia A nie dowodzi security trimming.
4. Jeśli B widzi chroniony wynik, traktuj jako incydent diagnostyczny, sprawdź konto, ACL, linki, aktualność indeksu i eskaluj; nie publikuj wyników zawierających chronione dane.

Rollback: brak zmian w ramach odczytu; przygotowane ACL pozostają do kontrolowanego cleanupu. NOT RUN.
