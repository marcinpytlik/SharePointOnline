# Safety rules – obowiązkowe

1. Tylko dedykowany tenant i przypisane zasoby, nie produkcja. Prefiks LAB55238 nie jest granicą bezpieczeństwa.
2. Odczyt przed zapisem; każda zmiana ma zatwierdzony zakres, właściciela, stan początkowy i plan cleanup.
3. Najmniejsza rola i zgoda; nie dodawaj Global Admin, nie obchodź MFA/CA, DLP, ACL ani hold.
4. Żadnych rzeczywistych danych osobowych, dokumentów klientów, sekretów, tokenów i surowego audytu w Git. Używaj syntetycznych identyfikatorów.
5. Operacje tenantowe, consent, zmiana polityk, publikacja globalna, licencje i role tylko przez prowadzącego w uzgodnionym oknie. Studenci nie uruchamiają skryptów legacy.
6. Regulatory records, Preservation Lock, trwałe usuwanie, masowy restore, trim wersji, wyłączanie retencji i hold: nie wykonujemy.
7. DLP tylko zatwierdzona izolowana symulacja lub tabletop; brak enforcement. Nie wysyłaj powiadomień poza lab.
8. Test negatywny: zwykłe konto bez praw; nie wykonuj nieautoryzowanych prób na innych zasobach.
9. Nieznany tenant, nieoczekiwany scope, błąd uprawnień, realne dane, brak możliwości rollback: STOP, zapisz status, eskaluj.
10. Cleanup nie może naruszać polityki; zasoby zależne od następnego labu zachowaj.

Naruszenie granicy bezpieczeństwa blokuje zaliczenie niezależnie od punktów. Symulacja i runtime mają odrębne wyniki.
