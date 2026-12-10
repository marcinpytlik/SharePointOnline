# DEMO-M08-02 – Microsoft Purview Audit

15 min. Dedykowany tenant, uprawnienie do wyszukiwania Audit, ExchangeOnlineManagement zgodny z hostem, wcześniej utworzony syntetyczny plik M08Audit.docx w LAB55238-M08-Compliance. Zwykłe konto testowe wykonało upload, access i modyfikację przed zajęciami. Zapisz czas UTC, bez danych osobowych w Git.

1. W Purview Audit wybierz krótki zakres UTC, operacje plikowe i lokalizację testową. Sprawdź wynik znanego zdarzenia; różne rodzaje dostępu mogą być agregowane lub rejestrowane inaczej.
2. Uruchom w świeżym procesie PowerShell Get-M08AuditSummary.ps1 z jawnym UPN i Organization domeną tenantu, URL witryny oraz czasem od/do (maks. 24 h). Skrypt ogranicza operacje i ObjectIds, sprawdza lokalizację po stronie klienta; może pominąć warianty formatu i zdarzenia niewracające z API.
3. Porównaj agregaty operacji z GUI. Brak trafienia oznacz NOT RUN/BLOCKED do czasu potwierdzenia ingest i zakresu; nie utożsamiaj z brakiem aktywności.
4. Zapisz liczbę zdarzeń, czas i status. Nie eksportuj surowego AuditData, UPN ani adresów IP.

Rollback: brak zmian, zamknięcie sesji. NOT RUN.
Źródła: https://learn.microsoft.com/en-us/purview/audit-search ; https://learn.microsoft.com/powershell/module/exchange/search-unifiedauditlog
