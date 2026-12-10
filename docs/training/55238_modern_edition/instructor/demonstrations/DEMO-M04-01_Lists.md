# DEMO-M04-01 – Kontrakt danych Microsoft Lists

10 min. Dedykowana witryna LAB55238-M04-Purchases, przygotowana lista PurchaseRequests z syntetycznymi danymi. Owner/maker i konto czytelnika. Przepływ wyłączony do zakończenia przygotowania, brak produkcyjnych adresatów.

1. List settings: Title, Amount (Currency, PLN), RequestStatus (Choice: New, Pending, Approved, Rejected, Error), DecisionUtc (Date and Time), DecisionComment (multiple lines), opcjonalnie ProcessKey (single line text, indeks/unikat po ocenie modelu). Ustal nazwy wewnętrzne, nie zakładaj zgodności z display name.
2. Ustaw wymagane pola i regułę walidacji kwoty dodatniej; approver pochodzi z zaufanej konfiguracji, nie edytowalnego pola użytkownika. Zweryfikuj, że walidacja w flow jest niezależna od formularza.
3. Pokaż widok filtrowany i indeks odpowiedniej kolumny. Wyjaśnij próg widoku 5000 bez sztucznego generowania tysięcy wpisów.
4. Uruchom skrypt Get-M04ListSchema.ps1 w osobnej sesji i porównaj typy oraz internal names z GUI. Test czytelnika: dostęp zgodny z ACL, niezależnie od ukrycia pól.
5. Udokumentuj kontrakt i zachowaj listę do kolejnego demo. Nie zmieniaj nazw ani typów kolumn istniejącego procesu.

Rollback: usuwanie tylko nowych zasobów labu po zakończeniu modułu; nie usuwać listy z działającym flow. Dowody: schemat, test dostępu i walidacji. NOT RUN.
