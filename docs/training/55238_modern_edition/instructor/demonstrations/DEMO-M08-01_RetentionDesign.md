# DEMO-M08-01 – Retention design i Preservation Hold Library

15 min. Tabletop, bez tworzenia lub aktywacji polityk. Dedykowany tenant; odczyt istniejących testowych polityk tylko jeśli dostępne i zatwierdzone.

1. Przedstaw syntetyczny dokument HR z wymaganiem szkoleniowym zachowania przez 7 lat i polityką usuwania po 3 latach. Nie traktuj okresu jako porady prawnej.
2. W portalu Purview pokaż zakres retention policy, label i opcje początku okresu, bez zapisywania zmian. Rozróżnij etykietę w kontenerze od etykiety dokumentu.
3. Na diagramie prześledź zapis, modyfikację, usunięcie z widoku użytkownika i ewentualne zachowanie kopii w PHL. Zestaw to z koszem i backupem.
4. Przypadek awarii: site quota rośnie, usunięcie witryny jest blokowane. Sprawdź planowo polityki, hold, stan zakresu i storage; eskaluj do Compliance, nie usuwaj PHL.
5. Udokumentuj decyzję: właściciel, okres, podstawa początku, zakres, hold, licencja, plan weryfikacji. Nie konfiguruj Preservation Lock ani regulatory record.

Rollback: brak zmian. Dowód: macierz decyzji, status tabletop; nie dowód runtime. NOT RUN.
Źródła: https://learn.microsoft.com/en-us/purview/retention ; https://learn.microsoft.com/en-us/purview/retention-policies-sharepoint
