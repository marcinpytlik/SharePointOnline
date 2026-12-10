# DEMO-M05-03 – Publikowanie i diagnostyka

10 min. Dedykowany tenant, wcześniej opublikowany typ M05-02 i dwie biblioteki LabDocuments w HR/IT. Dodaj typ do obu bibliotek przed demonstracją. Własna aplikacja Entra, zatwierdzone uprawnienia odczytu PnP.

1. Zapisz centralny ContentTypeId oraz GUID kolumn; uruchom skrypt w świeżej sesji PS7 dla obu witryn:
```powershell
.\docs\training\55238_modern_edition\scripts\Get-M05ContentTypeSchema.ps1 -SiteUrl 'https://TENANT.sharepoint.com/sites/LAB55238-M05-HR' -ClientId '<GUID>' -Library 'LabDocuments' -ContentTypeId '<central content type ID>'
```
Zastąp wartości. Porównaj FieldLinks, site/list type IDs, identyfikatory i typy pól. ID lokalnej instancji może być potomkiem centralnego ID.
2. W galerii dodaj do testowego typu nowe opcjonalne pole tekstowe (nie zmieniaj istniejących typów). Republish. Zapisz czas UTC.
3. Powtórz odczyt po propagacji. Brak nowej kolumny nie jest automatycznie awarią; sprawdź publish status, faktyczne zastosowanie typu w bibliotece, język i uprawnienia. Nie kopiuj SchemaXml w celu wymuszenia synchronizacji.
4. Potwierdź użycie nowego pola i zachowanie wartości taxonomy w pliku testowym. W razie opóźnienia NOT RUN i dokończ w Phase 06.

Rollback: pozostaw opcjonalne pole w labie, jeżeli usunięcie grozi utratą danych; unpublish nie cofa zmian istniejących kopii. Plan cleanup dokumentuje kolejność zależności. Nie wymuszaj push do huba; omów jako opcjonalny mechanizm po weryfikacji licencji.
NOT RUN. Źródła: https://learn.microsoft.com/sharepoint/publish-content-type ; https://learn.microsoft.com/en-us/microsoft-365/documentprocessing/push-content-type-to-hub
