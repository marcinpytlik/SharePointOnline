# LAB07 – Offline tabletop

40 min bez logowania, build ani instalacji. [Packages](../data/LAB07_PackageContract.csv), [Lifecycle](../data/LAB07_LifecycleMatrix.csv), [API Review](../data/LAB07_ApiReview.csv), [Legacy Migration](../data/LAB07_LegacyMigration.csv).
1. 5 min: review źródła, wersji, hash i zakresu; brak rzeczywistych pakietów oznacza BLOCKED.
2. 5 min: porównaj tenant i site catalog.
3. 10 min: zaplanuj upload/deploy/install/render i test zwykłego użytkownika.
4. 5 min: przeanalizuj żądania API i współdzielony principal; żadnych grantów.
5. 5 min: zaplanuj upgrade i odróżnij CatalogVersion od InstalledVersion.
6. 5 min: przeanalizuj regresję v2, forward rollback v3 i migrację legacy.
7. 5 min: Evidence i cleanup z kontrolą zależności.

Symboliczne ID i wersje są oczekiwaniami projektu; nie istnieją gotowe sppkg ani hashe. Nie instaluj przypadkowych pakietów. Ocena koncepcyjna oddzielnie, runtime NOT RUN/BLOCKED.
