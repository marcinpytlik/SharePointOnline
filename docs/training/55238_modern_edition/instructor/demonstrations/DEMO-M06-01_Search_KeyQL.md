# DEMO-M06-01 – Search & KeyQL

8 min. Read-only. Witryna LAB55238-M05-HR, wcześniej zindeksowane M06Public.docx i M06Restricted.docx; konto A ma dostęp do obu. Upewnij się, że pliki są syntetyczne i mają unikatowe nazwy w witrynie.

1. Otwórz dokument bezpośrednio, potem wyszukaj go w GUI. Zapisz zakres, czas i konto testowe (alias A).
2. W świeżej sesji PS7 uruchom Get-M06SearchDiagnostics.ps1 z SiteUrl, ClientId i FileName M06Public.docx; powtórz dla M06Restricted.docx.
3. Omów Path, IsDocument, FileName, FileType. Przykłady KeyQL w wykładzie; nie zakładaj identycznych wyników GUI i API.
4. Porównaj liczbę dokładnych trafień w pobranej stronie z oczekiwanym dokumentem. Jeśli brak trafienia mimo dostępu, zbadaj indeks, scope i ustawienia search. Brak pozytywnej kontroli blokuje test M06-03.

Rollback: brak zmian; świeżą sesję zakończ po odczycie. NOT RUN.
Źródło: https://learn.microsoft.com/en-us/sharepoint/dev/general-development/keyword-query-language-kql-syntax-reference
