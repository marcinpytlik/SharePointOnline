# M04 – Matryca governance i licencji

Stan: 2026-12-10. To lista kontroli, nie gwarancja dostępności SKU.

| Obszar | Bramka przed wdrożeniem |
|---|---|
| SharePoint / Approvals | sprawdź klasyfikację konektorów, role, uprawnienia listy, wymagania środowiska |
| Premium / custom | sprawdź licencję użytkownika lub procesu i kontekst wywołania |
| Service principal owner | wspierany typ flow, application user, licencja i zgodność uwierzytelniania konektora |
| Solutions | Dataverse, role, połączenia i environment variables |
| Classic data policies | wszystkie polityki obejmujące środowisko, grupy danych, ograniczenia blokowania |
| ACP | dostępność, allowlist, tryb egzekwowania i wpływ na istniejące zasoby |
| Graph | delegated Sites.Read.All jest szerokim scope; wymaga wcześniej zatwierdzonej zgody w dedykowanym tenantcie |
| Power BI | licencja publikacji/odbiorcy, workspace/capacity, źródło i odświeżanie |

Dla każdego konektora: nazwa, klasyfikacja, środowisko, właściciel, tożsamość połączenia, zasób docelowy, zakres danych, licencja, decyzja i data przeglądu. Nie wpisuj sekretów. W produkcji oceniaj dostęp ograniczony do konkretnego zasobu, jeżeli dany model/API go wspiera; nie przenoś automatycznie zgód labowych.
Źródła: https://learn.microsoft.com/en-us/power-platform/admin/power-automate-licensing/faqs ; https://learn.microsoft.com/en-us/power-platform/admin/advanced-connector-policies ; https://learn.microsoft.com/en-us/power-platform/admin/dlp-connector-classification
