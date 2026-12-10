# Phase 03O – dystrybucja Student Edition

Prowadzący generuje ZIP-y na własnym komputerze (PowerShell 7.4+, bez Office i bez połączenia z tenantem). Student nie klonuje repozytorium i nie uruchamia generatora.

Z katalogu repozytorium:

```powershell
$out = Join-Path $env:LOCALAPPDATA ('SQLManiak\55238\StudentPackages-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out
$generator = '.\docs\training\55238_modern_edition\student\distribution\New-StudentLabPackages.ps1'
& $generator -OutputDirectory $out
Get-ChildItem -LiteralPath $out
```

Dla pojedynczego LAB01 (użyj nowego katalogu lub katalogu bez LAB01_Student.zip):
```powershell
& $generator -OutputDirectory $out -Lab LAB01
```

Każdy ZIP ma na głównym poziomie 00_START_HERE.md, 01_Lab_Manual.md, 02_Student_Assignment.md, 03_Student_Report.md, 04_Troubleshooting.md, 05_Cleanup.md, reguły bezpieczeństwa i środowisko. Zależne materiały studenckie i skrypty są dołączane na podstawie odwołań; syntetyczne pliki Office/TXT generowane per potrzeba. LAB00 ma wariant bez Git i testów repozytorium. Polecenia uruchamia się z katalogu rozpakowanego ZIP. Raport ma identyfikatory testów danego labu.

Rozdaj tylko odpowiedni ZIP (np. LAB01_Student.zip) przez Teams/LMS i podaj zatwierdzone dane labu prywatnym kanałem. Student zaczyna od 00_START_HERE.md. Nie udostępniaj rzeczywistych sekretów, kont ani materiałów z kluczami odpowiedzi. Generator nie pakuje Instructor Edition, Toolkit ani walidatorów. Samo publiczne repozytorium nadal jest publiczne; rozdzielenie ZIP nie jest kontrolą dostępu do repozytorium.

LAB07 nadal wymaga zatwierdzonych, osobno zbudowanych pakietów SPFx. LAB04 wymaga przygotowanego flow; LAB05/06 indeksu i metadanych; LAB08 zatwierdzonej symulacji/klasyfikatora. Capstone integruje przygotowane zasoby. ZIP nie provisionuje tenantu, nie zastępuje wymaganych ról i nie zmienia statusu runtime. Zawsze dostępny wariant offline, z wyjątkiem LAB00, który ma własny preflight lokalny.

[Walidacja](../../validation/Test-Phase03O.ps1). Nie nadpisuj istniejących ZIP. Generator sprawdza lokalne linki przed publikacją, ale nie gwarantuje transakcyjności przeniesienia wszystkich archiwów przy awarii dysku. Używaj prywatnego katalogu poza Git, bez równoległych modyfikacji.
