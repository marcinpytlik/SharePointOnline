# DEMO-M02-02 – ACL i External Sharing

15 min. Preflight: osobna testowa Communication Site LAB55238-M02-ACL, syntetyczna biblioteka LabDocuments i dokument Test.txt, owner, member, visitor. Visitor ma Read na witrynie; nie należy do grupy member ani owner. Brak innych linków do biblioteki. Udostępnianie zewnętrzne bez zmian globalnych.

1. Zapisz grupy i poziomy dostępu witryny oraz biblioteki; potwierdź dostęp visitor do dokumentu.
2. Library settings > Permissions for this document library > Stop Inheriting Permissions. Usuń wyłącznie przypisanie testowej grupy Visitors z biblioteki, zachowaj Owners. Nie usuwaj grupy z witryny.
3. Przetestuj bezpośredni URL dokumentu: owner/member mają dostęp, visitor powinien otrzymać odmowę. Sprawdź również, że visitor nadal ma dostęp do strony witryny.
4. Admin center > Active sites > ustawienia sharingu witryny: odczytaj konfigurację i porównaj z tenantem za pomocą Get-M02SitePolicy.ps1. Nie zmieniaj limitu tenantu. Jeśli zatwierdzony gość i istniejąca polityka pozwalają, pokaż Specific people na osobnym pliku testowym i usuń link po teście; w przeciwnym razie oznacz guest test BLOCKED.
5. Przywróć dziedziczenie tylko w bibliotece, której stan początkowy był dziedziczony. Potwierdź powrót dostępu visitor i brak pozostawionych linków.

Dowody: macierz owner/member/visitor przed, po i po rollbacku; raport polityki bez URL i nazw kont. Nie utożsamiaj raportu konfiguracji z efektywnym ACL. NOT RUN.
Źródła: https://learn.microsoft.com/sharepoint/modern-experience-sharing-permissions ; https://learn.microsoft.com/en-us/sharepoint/external-sharing-overview
