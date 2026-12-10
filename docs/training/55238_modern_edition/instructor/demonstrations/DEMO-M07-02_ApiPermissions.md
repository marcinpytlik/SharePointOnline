# DEMO-M07-02 – API Permissions

10 min. Read-only i tabletop. SharePoint admin center > API access, rola umożliwiająca odczyt. Nie zatwierdzaj ani nie odwołuj rzeczywistych zgód.

1. Odczytaj istniejące requests/grants bez eksportu danych tenantu. Rozróżnij resource, delegated scope i principal.
2. Przykład manifestu do analizy (nie wdrażać): webApiPermissionRequests: [{resource: "Microsoft Graph", scope: "User.Read"}]. Porównaj z hipotetycznym Sites.Read.All; uzasadnij konieczność każdego scope. Nie zakładaj, że User.Read jest automatycznie niezbędny.
3. Wyjaśnij wspólny principal i różnicę między zakresem katalogu oraz zakresem consent. Odrzucony request nie oznacza zablokowanego wdrożenia pakietu.
4. Narysuj odrębną aplikację backendową z Sites.Selected: consent, jawne nadanie do konkretnej witryny, test dozwolonego i niedozwolonego zasobu. Nie twórz grantów w tej demonstracji.
5. Zapisz decyzję go/no-go oraz ryzyko cofnięcia współdzielonego scope.

Rollback: brak zmian. NOT RUN. Źródła: https://learn.microsoft.com/en-us/sharepoint/api-access ; https://learn.microsoft.com/sharepoint/dev/sp-add-ins-modernize/understanding-rsc-for-msgraph-and-sharepoint-online
