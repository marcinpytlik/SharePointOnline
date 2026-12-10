# DEMO-M07-01 – App Catalog

12 min. Dedykowany tenant i wcześniej przygotowany site collection app catalog LAB55238-M07-Apps. Zweryfikowany pakiet v1, bez zgód API i tenant-wide extensions. Jeśli pakiet/katalog niedostępny: BLOCKED, wyłącznie tabletop.

1. Zapisz SHA256 (Get-FileHash -Algorithm SHA256), wersję, solution ID, źródło, właściciela, listę aktywów i wynik review. Hash nie dowodzi bezpieczeństwa.
2. Przejrzyj manifest i package-solution.json z zaufanego źródła; sprawdź zależności, webApiPermissionRequests, skipFeatureDeployment i rozszerzenia. Nie wykonuj nieznanego kodu.
3. W lokalnym Apps for SharePoint załaduj zatwierdzony sppkg i włącz wyłącznie w zakresie labu; jeśli interfejs sugeruje szerokie wdrożenie, zweryfikuj rzeczywisty zakres, nie zatwierdzaj tenant-wide.
4. Zainstaluj w labie, jeżeli wymagane; dodaj web part do nowej strony testowej. Sprawdź renderowanie jako zwykły użytkownik.
5. Odczytaj Get-M07AppCatalogInventory.ps1 ze Scope Site i porównaj identyfikatory oraz wersje z GUI.

Rollback: usuń instancję web partu ze strony testowej, odinstaluj wyłącznie testową aplikację, po kontroli zależności usuń jej pakiet. Jeśli przechodzisz do M07-03, odrocz cleanup jawnie. NOT RUN.
