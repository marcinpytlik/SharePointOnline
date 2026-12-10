# Phase 03N – Student Lab Assets

Z katalogu repozytorium, w PowerShell 7.4+:

```powershell
$out = Join-Path $env:LOCALAPPDATA ('SQLManiak\55238\Assets-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out
.\docs\training\55238_modern_edition\student\assets\Generate-LabAssets.ps1 -OutputDirectory $out
```

Generator bez Office, modułów i internetu tworzy 8 minimalnych DOCX, 1 XLSX oraz 2 TXT (11 plików). Nie nadpisuje plików, nie łączy się z tenantem. Pliki otwórz w Word/Excel i sprawdź przed uploadem. W razie błędu użyj nowego prywatnego katalogu; generator nie gwarantuje transakcyjności całej paczki. XLSX to arkusz danych (nie gotowa tabela do importu Lists); jeśli potrzebujesz tabeli, zaznacz A1:C5 w Excel i Ctrl+T z nagłówkami. Do LAB04 dodawaj pojedyncze wnioski, nie importuj hurtowo do aktywnego flow.

| Plik | Przeznaczenie |
|---|---|
| Test.txt | LAB02 ACL |
| M03Share.txt | LAB03 OneDrive A |
| M06Public.docx, M06Restricted.docx | LAB05/06 HR |
| M05ITPolicy.docx | LAB05 IT |
| CAP-IT-Policy.docx, CAP-IT-Restricted.docx | Capstone IT |
| M08Audit.docx | LAB08 audit |
| M08DlpPositive.docx, M08DlpNegative.docx | LAB08 DLP simulation |
| PurchaseRequests.xlsx | LAB04 źródło czterech testów |

Dokumenty nie ustawiają ACL, metadanych ani klasyfikatora. Marker DLP wymaga zatwierdzonego warunku; nie używa prawdziwych danych osobowych. [Flow](powerautomate/Build-Flow.md), [SPFx](spfx/README.md), [preparation](../../instructor/architecture/Phase03N_Provisioning.md). Runtime NOT RUN.