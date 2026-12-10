# DEMO-M08-03 – DLP simulation

10 min. Preferowany odczyt wyników wcześniej przygotowanej i zatwierdzonej symulacji w dedykowanym tenantcie. Jeżeli brak licencji, roli lub wyników, tabletop i status BLOCKED dla runtime. Nie uruchamiaj polityki globalnej.

1. Przygotuj dwa syntetyczne pliki: pozytywny zawierający znacznik LAB55238-M08-DLP-TEST, negatywny bez znacznika. Żadnych prawdziwych danych wrażliwych. Wcześniej zatwierdzony testowy klasyfikator/warunek zgodny z licencją.
2. Purview DLP: sprawdź, że polityka obejmuje wyłącznie dedykowaną witrynę, działa w simulation mode, bez policy tips/powiadomień użytkownika; sprawdź niezależne alert policies i integracje. Jeśli nie można potwierdzić izolacji, nie uruchamiaj.
3. Odczytaj wyniki po zakończeniu przetwarzania. Porównaj positive/negative i liczbę dopasowań; Items for review nie jest kompletnym eksportem wszystkich dopasowań.
4. Uczestnik proponuje korektę reguły, zakres i kryterium go/no-go. Nie przełączaj na enforcement. Symulacja nie dowodzi działania blokady.
5. Cleanup wyłącznie zatwierdzonej testowej polityki i klasyfikatora po sprawdzeniu zależności, jeśli utworzono je na potrzeby labu; inaczej brak zmian.

Dowody: stan symulacji, zakres i macierz wyników bez treści plików. NOT RUN.
Źródło: https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-get-started
