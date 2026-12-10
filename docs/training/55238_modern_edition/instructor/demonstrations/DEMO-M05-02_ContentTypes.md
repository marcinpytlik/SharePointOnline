# DEMO-M05-02 – Site Columns & Content Type Gallery

10 min. Dedykowany tenant, przygotowany Closed Departments z M05-01, SharePoint Administrator. Utwórz wyłącznie nowy typ LAB55238-M05-Policy; publikacja ma zakres tenantowy, dlatego nie wykonuj jej w produkcji.

1. Admin center > Content services > Content type gallery > Create content type; wybierz Document jako parent i osobną grupę LAB55238-M05.
2. W typie dodaj nową kolumnę Managed Metadata LAB55238 Department z unikatową nazwą wewnętrzną, powiąż z Departments; ustaw opcjonalną. Dodaj opcjonalne pole tekstowe LAB55238 Reference. Jeśli GUI nie oferuje konfiguracji powiązania w jednym kroku, utwórz site column w ContentTypeHub i dodaj istniejącą kolumnę do typu.
3. Zapisz ContentTypeId, Field GUID, internal names, term set GUID i oczekiwane typy. Zapisz definicję, wybierz Publish.
4. Na testowej bibliotece w HR dodaj opublikowany typ przez dostępny mechanizm Add content type; włącz zarządzanie typami zawartości jeśli wymagane. Wybierz typ przy tworzeniu syntetycznego dokumentu, ustaw termin HR.
5. Sprawdź, czy typ i kolumna są dostępne oraz czy filtr działa. Jeśli publikacja jeszcze nie dotarła, odnotuj NOT RUN i wykorzystaj wcześniej przygotowany typ o tym samym modelu, ale nie utożsamiaj go z nowym typem.

Rollback: nie usuwaj kolumn z danymi. Po zakończeniu modułu usuń wyłącznie zależności testowe zgodnie z zatwierdzonym planem, potem unpublish; istniejące kopie mogą pozostać. Zachowaj zasoby do M05-03.
NOT RUN. Źródła: https://learn.microsoft.com/sharepoint/publish-content-type ; https://learn.microsoft.com/en-us/sharepoint/add-columns-content-type
