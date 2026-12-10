# Architektura referencyjna – fikcyjny tenant Contoso Lab

Diagram logiczny, nie opis fizycznej infrastruktury Microsoft ani gwarancja granic licencyjnych.

```mermaid
flowchart TD
    U[Użytkownik / administrator] --> E[Microsoft Entra ID]
    E --> S[SharePoint Online]
    E --> O[OneDrive]
    E --> T[Teams / Microsoft 365 Groups]
    T --> S
    S --> H[Hub Site]
    H -. skojarzenie i nawigacja .-> C[Communication Site]
    H -. skojarzenie i nawigacja .-> W[Team Site]
    W --> L[Lists i biblioteki]
    C --> L2[Biblioteki publikacyjne]
    P[Power Platform] --> L
    G[Microsoft Graph / SPO Shell / PnP] --> S
    Q[Microsoft Purview] -. polityki i audyt .-> S
    Q -. polityki i audyt .-> O
    S --> M[Microsoft Search]
```

## Model odpowiedzialności

| Warstwa | Odpowiedzialność | Granica |
|---|---|---|
| Entra | Uwierzytelnienie, role, dostęp warunkowy | Rola administracyjna nie jest automatycznie członkostwem każdej witryny |
| SharePoint | Witryny, biblioteki, uprawnienia, sharing | Hub nie nadaje automatycznie dostępu do skojarzonych witryn |
| Teams / Groups | Współpraca i członkostwo | Kanały prywatne i udostępnione wymagają osobnej analizy witryn |
| Power Platform | Automatyzacja, połączenia, środowiska | Uprawnienia i DLP zależne od środowiska i konektora |
| Purview | Retencja, klasyfikacja, audyt | Funkcje i role zależą od licencji i konfiguracji |
| Search | Wyszukiwanie i security trimming | Indeksowanie nie jest synchroniczne |

## Nazewnictwo laboratorium
LAB55238-Portal, LAB55238-IT, LAB55238-Projects; konta testowe bez danych klientów. Każdy zasób ma właściciela, cel, datę przeglądu i plan usunięcia. Izolacja przez osobny tenant jest preferowana względem samego prefiksu nazw.

## Zasady bezpieczeństwa
Minimalne role, MFA, brak sekretów w Git, odczyt przed zapisem, test negatywny z konta bez dostępu, rollback lub jawny brak odwracalności. Uprawnienia aplikacji zatwierdza uprawniony administrator. Nie traktuj audience targeting jako ACL ani eksportu plików jako kompletnego backupu.
