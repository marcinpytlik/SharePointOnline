# Macierz pokrycia i plan Phase 02

| Faza | Moduł bazowy | Oczekiwane demonstracje | Kryterium techniczne | Stan |
|---|---|---|---|---|
| 02B | [M01](../../01_Module.md) | DEMO-M01-01 role/health, 02 inventory | odczyt tenantowy, bez danych osobowych | IMPLEMENTED – NOT RUN |
| 02C | [M02](../../02_Module.md) | DEMO-M02-01 sites/hub, 02 ACL/sharing, 03 restore | test dostępu i odzyskania | IMPLEMENTED – NOT RUN |
| 02D | [M03](../../03_Module.md) | DEMO-M03-01 profile, 02 OneDrive, 03 offboarding | targeting nie zmienia ACL; agregaty i tabletop | IMPLEMENTED – NOT RUN |
| 02E | [M04](../../04_Module.md) | DEMO-M04-01 list, 02 approval, 03 DLP | approve/reject i historia | IMPLEMENTED – NOT RUN |
| 02F | [M05](../../05_Module.md) | DEMO-M05-01 term store, 02 content type, 03 propagation | użycie metadanych i porównanie schematu | IMPLEMENTED – NOT RUN |
| 02G | [M06](../../06_Module.md) | DEMO-M06-01 search, 02 schema, 03 security trimming | security trimming i opóźnienie indeksu | IMPLEMENTED – NOT RUN |
| 02H | [M07](../../07_Module.md) | DEMO-M07-01 catalog, 02 permissions, 03 lifecycle | przegląd zakresu zgód i rollback | IMPLEMENTED – NOT RUN |
| 02I | [M08](../../08_Module.md) | DEMO-M08-01 retention design, 02 audit, 03 DLP simulation | brak zmian produkcyjnych, dowód audytu | IMPLEMENTED – NOT RUN |
| 02J | [M09](../../09_Module.md) | DEMO-M09-01 baseline, 02 versions/restore, 03 DHC | porównanie konfiguracji i odzyskanie | IMPLEMENTED – NOT RUN |
| 02K | Wszystkie | przegląd dokumentacji i zależności | kompletność, źródła, gotowość do testów | STATIC REVIEW PARTIAL – runtime NOT RUN |

Demonstracje M01–M09 istnieją. Parser M01–M08: 9/9 PASS lokalnie (raport użytkownika); M09 oczekuje; runtime NOT RUN. Testy runtime w Phase 06, a doraźne smoke testy przy tworzeniu materiałów, jeśli tenant jest dostępny.
