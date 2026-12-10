# Phase 02A – Acceptance

Baseline: efc68f7 (Phase 01). Cel: fundament metodyczny, nie pełne wykłady.

| ID | Kryterium | Sposób odbioru |
|---|---|---|
| A01 | Istnieje indeks Instructor Edition | odczyt README |
| A02 | Budżet 420 min każdego dnia | sumowanie tabeli Delivery_Plan |
| A03 | Architektura logiczna i granice bezpieczeństwa | przegląd Reference_Architecture |
| A04 | Szablony modułu i demo zawierają preflight, dowód i rollback | przegląd templates |
| A05 | M01–M09 mają przypisane fazy i kryteria | Traceability |
| A06 | Licencje i źródła wymagają jawnej weryfikacji | Verification_Standard |
| A07 | Brak poufnych materiałów w publicznym repo | przegląd diff |
| A08 | Brak modyfikacji istniejących skryptów i laboratoriów | git diff --stat efc68f7...HEAD |
| A09 | Indeks kursu wskazuje Instructor Edition | odczyt README kursu |

## Statusy
PASS – udokumentowany wynik; FAIL – niespełnione kryterium; BLOCKED – zależność uniemożliwia test; NOT RUN – brak wykonania. Wszystkie kryteria pozostają do formalnego potwierdzenia lokalnego. Brak testów tenantowych w tej fazie jest zamierzony.

## Polecenia odbioru
```powershell
git fetch origin
git pull --ff-only
git status
git diff --stat efc68f7...HEAD
Get-ChildItem .\docs\training\55238_modern_edition\instructor -Recurse -File
```

Następny etap: 02B – Microsoft 365 i administracja SPO. Bez merge do main przed zakończeniem uzgodnionego cyklu.
