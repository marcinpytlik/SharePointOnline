# DEMO-M06-02 – Search Schema i reindex

9 min demonstracji plus asynchroniczna walidacja. Dedykowany tenant; biblioteka LabDocuments z M05, pole tekstowe LAB55238 Reference, dokument z wartością REFM06. Owner oraz admin odpowiedniego zakresu search schema.

1. Zapisz internal name i GUID pola; sprawdź, czy dokument jest indeksowany.
2. W search schema kolekcji witryn wyszukaj właściwą crawled property. Jeżeli jeszcze nie istnieje, oznacz BLOCKED i poczekaj na crawling; nie zgaduj nazwy.
3. Sprawdź istniejące mapowania. Tylko w labie, po potwierdzeniu wolnej RefinableStringXX i wolnego aliasu LAB55238M06Reference, zapisz stan początkowy i mapuj właściwość. Nie modyfikuj współdzielonego mapowania. Jeżeli brak bezpiecznej możliwości lokalnej konfiguracji, pokaż wcześniej przygotowany przykład.
4. Library settings > Advanced settings > Reindex Document Library. To żądanie, nie natychmiastowy crawl. Zapisz czas UTC, nie powtarzaj bez przyczyny.
5. Po propagacji sprawdź zapytanie z aliasem i REFM06. Pole taxonomy z M05 porównaj koncepcyjnie z prostym polem tekstowym; nie zakładaj identycznej reprezentacji indeksu.

Rollback: przywróć dokładnie zapisane mapowanie i alias wyłącznie w labie; jeśli potrzebny reindex po rollbacku, zgłoś jeden raz. Nie kasuj pola z danymi. NOT RUN.
Źródła: https://learn.microsoft.com/en-us/sharepoint/manage-search-schema ; https://learn.microsoft.com/en-us/sharepoint/crawl-site-content
