# Cleanup i przekazanie środowiska

Przed cleanup sprawdź rejestr zasobów, ownera, zależności, zatwierdzenie i retencję. Nie usuwaj zasobów prowadzącego ani innej grupy. Zapisz stan końcowy i dowody.

| Kolejność | Działanie | Warunek |
|---|---|---|
| 1 | Zatrzymaj dopływ syntetycznych wniosków | uzgodnione zakończenie testów |
| 2 | Rozlicz approvals i wyłącz testowy flow | brak oczekujących operacji |
| 3 | Usuń instancje testowego SPFx, następnie aplikację/pakiet | tylko własny zakres; bez cofania globalnego consent |
| 4 | Usuń testowe dane zgodnie z polityką | bez trwałego kasowania |
| 5 | Odłącz testową nawigację/hub i usuń zależności | prowadzący potwierdza scope |
| 6 | Wycofaj testowe typy/terminy po usunięciu zależności | prowadzący; nie usuwać używanych terminów |
| 7 | Przegląd tymczasowych dostępów | tylko zatwierdzone granty |
| 8 | Usuń zatwierdzone zasoby labu lub przekaż ownerowi | hold/retencja mają pierwszeństwo |

Nie usuwaj OneDrive ani kont, nie zwalniaj hold, nie czyść drugiego kosza. M05/M06 zasoby pozostają do Capstone, jeśli projekt korzysta z nich; prowadzący zatwierdza odroczenie cleanup i zachowanie ACL, metadanych i mapowania. Wspólne zasoby zachowaj do Capstone. Status per zasób: CLEANED, RETAINED, BLOCKED lub NOT RUN. Zakończ sesje administracyjne; dowody lokalne wg polityki organizatora.
