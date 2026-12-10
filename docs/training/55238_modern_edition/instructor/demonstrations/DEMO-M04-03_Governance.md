# DEMO-M04-03 – Governance, DLP/ACP i orphaned flows

10 min. Read-only + tabletop. Power Platform admin center, uprawniony administrator środowiska; bez zmiany tenantowych ani lokalnych polityk.

1. Wybierz dedykowane środowisko i testowy flow. Odczytaj owner/co-owners, connector, connection references (jeśli solution-aware), licencje oraz stan uruchomień. Nie publikuj kont ani connection IDs.
2. Odczytaj obowiązujące data policies. Wskaż Business, Non-business i Blocked, a jeśli dostępne także Advanced Connector Policies i tryb ich stosowania. Nie twórz polityki nawet w labie bez analizy wpływu.
3. Tabletop: SharePoint w Business, konektor X w Non-business, X zablokowany w drugiej polityce. Uczestnik wyznacza skutek dla kombinacji i ryzyka istniejącego flow; następnie omawia odpowiednik w allowlist ACP. Nie uruchamiaj transmisji danych.
4. Tabletop odejścia autora: właściciel biznesowy, nowy owner, rozróżnienie solution/non-solution, nowe zatwierdzone połączenie, mapowanie referencji, test, monitoring i kontrola oczekujących wniosków.
5. Zapisz decyzję go/no-go, zależności i licencje. Brak ACP lub uprawnień oznacz BLOCKED dla odczytu tej funkcji; symulacja nie zastępuje runtime.

Rollback: brak zmian konfiguracji. NOT RUN.
Źródła: https://learn.microsoft.com/en-us/power-platform/admin/advanced-connector-policies ; https://learn.microsoft.com/en-us/power-automate/change-cloud-flow-owner ; https://learn.microsoft.com/en-us/troubleshoot/power-platform/power-automate/flow-management/manage-orphan-flow-when-owner-leaves-org
