# LAB05 – Offline tabletop

35 min bez logowania. [Terms](../data/DepartmentTerms.csv), [Metadata Contract](../data/LAB05_MetadataContract.csv), [Propagation Matrix](../data/LAB05_PropagationMatrix.csv), [Document Fixtures](../data/LAB05_DocumentFixtures.csv).
1. 5 min: role, zakres i warunki STOP.
2. 5 min: Closed Departments, HR/IT/Finance; rozróżnij Contributor i użytkownika wybierającego termin.
3. 5 min: kontrakt pól, TermSetId i FieldId; WssId lokalny. Wyjaśnij różnicę między etykietą a identyfikatorem.
4. 10 min: zaprojektuj centralny typ Document -> Policy, przypisanie do bibliotek HR/IT, wartości dokumentów. Ustal co porównywać w site/list type.
5. 5 min: przeanalizuj macierz v1/v2; rozważ hipotetyczny Pending w IT przed zakończeniem propagacji; zaplanuj niezależny odczyt i negatywną kontrolę zgodności nazw. Nie wnioskuj o faktycznej propagacji z danych syntetycznych.
6. 5 min: Evidence, zachowanie zasobów do LAB06 i plan cleanup po zakończeniu zależności.

```powershell
$root = '.\docs\training\55238_modern_edition\student\data'
Import-Csv (Join-Path $root 'LAB05_MetadataContract.csv') | Format-Table
Import-Csv (Join-Path $root 'LAB05_PropagationMatrix.csv') | Format-Table
Import-Csv (Join-Path $root 'LAB05_DocumentFixtures.csv') | Format-Table
```

Nie uruchamiaj PnP ani publikacji. Symboliczne klucze w fixture nie są rzeczywistymi GUID ani internal names. Macierz zawiera oczekiwania projektu, nie zrzut tenantu. Runtime NOT RUN/BLOCKED, ocena koncepcyjna oddzielnie.
