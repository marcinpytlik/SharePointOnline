# M04 – Runbook

| Objaw | Hipoteza | Dowód / działanie | Test |
|---|---|---|---|
| Brak run | flow off, trigger condition, połączenie | stan flow, trigger history, syntetyczny element | jeden nowy run |
| 401/403 | wygasłe połączenie, ACL, polityka | identyfikacja tożsamości akcji i dostępu; zatwierdzona naprawa | test najmniejszym zakresem |
| 429/503 | limity lub usługa | run history, retry, limity i Service Health | kontrolowane ponowienie bez duplikatów |
| Invalid column | schema drift | internal name, typ, choice, porównanie schematu | syntetyczna aktualizacja |
| Approval Pending | oczekuje, błędny approver lub timeout | run i rekord approval; sprawdź adresata | decyzja lub kontrolowany timeout |
| Duplikat decyzji | retry/resubmit/race | korelacja item/run/decision; wstrzymaj replay | test stabilnego klucza |
| DLP violation | polityki nakładające się / ACP | przegląd polityk, klasyfikacji, trybu | zatwierdzony zgodny projekt |
| Orphaned flow | brak ownera lub połączenie byłego pracownika | typ flow, owner, references, licencja | nowy owner i syntetyczny run |
| Import solution nie działa | brak zależności, połączenia lub listy | log importu, mapowanie, provisioning | test w TEST |

Nie resetuj połączeń całego środowiska, nie obchodź DLP, nie ponawiaj masowo runów bez uzgodnienia stanu biznesowego. Zabezpiecz dowody przed edycją. Źródła: https://learn.microsoft.com/en-us/power-automate/guidance/coding-guidelines/understand-limits ; https://learn.microsoft.com/en-us/power-platform/admin/dlp-impact-policies-apps-flows
