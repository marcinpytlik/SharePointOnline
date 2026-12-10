# DEMO-M04-02 – Approval i odporność procesu

15 min demonstracji na wcześniej zbudowanym flow, plus testy asynchroniczne w praktyce. Bazuj na projekcie 55215, ale nie wdrażaj jego wersji demonstracyjnej w produkcji.

Preflight: syntetyczna lista, zatwierdzone połączenia SPO i Approvals, konta testowe, stały zatwierdzający z kontrolowanej konfiguracji. Sprawdź licencje i data policies. Powiadomienia zewnętrzne wyłączone. Zapisz stan flow i identyfikator testowego elementu.

1. Trigger When an item is created; nie używaj triggera on modified dla tej samej aktualizacji bez warunków zapobiegających pętli.
2. Scope Try: waliduj dodatnią kwotę, stan New i klucz procesu; <=1000 automatyczna decyzja wyłącznie zgodnie z regułą lab. Powyżej 1000 ustaw Pending i Start and wait for an approval z testowym approverem. Skonfiguruj krótki timeout demo (np. PT2M dla akcji oczekującej, jeżeli wspierany).
3. Zapisz decyzję, czas UTC i komentarz; zarejestruj wynik powiązany z elementem. Scope Catch skonfiguruj run-after dla failed/timed out, zapisz stan Error i diagnostykę bez sekretów. Brak odpowiedzi nie jest akceptacją. W przypadku timeout sprawdź oczekujące approval i procedurę anulowania.
4. Przetestuj 300, 1000, 2500 Approved i 5000 Rejected; pokaż też błąd lub timeout i run history. Nie deklaruj PASS, jeśli decyzja jeszcze oczekuje.
5. Omów deduplikację: stabilny klucz, unikatowy rejestr roszczenia/deczyji, kontrola współbieżności i warunkowe aktualizacje. Sam warunek Status=New nie zapewnia atomowości. Wzorzec produkcyjny wymaga obsługi awarii po utworzeniu approval, lecz przed zapisem identyfikatora; nie obiecuj exactly-once. W demo nie resubmituj zakończonych wniosków.

Rollback: zatrzymaj dopływ nowych testowych elementów, rozlicz oczekujące approvals, wyłącz wyłącznie testowy flow po zakończeniu, zachowaj dowody i usuń syntetyczne dane zgodnie z polityką. Wyłączenie triggera nie cofa zakończonych operacji.
NOT RUN. Źródło: https://learn.microsoft.com/en-us/power-automate/limits-and-config
