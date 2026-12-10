# LAB01 – Offline tabletop

30 min zamiast ścieżki runtime. Użyj wyłącznie syntetycznych raportów [Service Health](../data/LAB01_ServiceHealth.csv) i [Inventory](../data/LAB01_SiteInventory.csv). Nie loguj się do usług.

- 5 min: przypisz role do trzech zadań LAB01.
- 5 min: wybierz centra administracyjne dla awarii, zmian planowanych, inwentaryzacji i logowania.
- 5 min: odczytaj status SharePoint Online. Ustal, czy stan usługi sam wystarczy do zamknięcia zgłoszenia.
- 10 min: zaimportuj raport, oblicz sumy i wyjaśnij różnicę między storage usage i quota:
```powershell
$root = '.\docs\training\55238_modern_edition\student\data'
$health = Import-Csv (Join-Path $root 'LAB01_ServiceHealth.csv')
$inventory = Import-Csv (Join-Path $root 'LAB01_SiteInventory.csv')
$health | Format-Table
$inventory | Format-Table
$inventory | Measure-Object SiteCount -Sum
$inventory | Measure-Object StorageUsageMB -Sum
```
Zaprojektuj negatywną kontrolę niepoprawnego URL; nie łącz się z żadnym tenantem.
- 5 min: INC-LAB01: A otwiera portal, B otrzymuje odmowę. Zaproponuj hipotezy, kolejność diagnostyki i właściciela kolejnych działań. Wypełnij Evidence poza Git.

Raporty symulują stan, nie pochodzą z rzeczywistej usługi. Nie zawierają odpowiedzi do oceniania. Ocenę koncepcyjną zapisuje prowadzący osobno, testy tenantowe NOT RUN/BLOCKED. Brak cleanup tenantowego.
