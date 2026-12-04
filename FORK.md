# Handy s jazykovými zkratkami (fork)

Tenhle fork přidává do [Handy](https://github.com/cjpais/Handy) dvě zkratky, z nichž každá diktuje v pevně zvoleném jazyce. Nastavují se v **Nastavení → Obecné → Jazykové zkratky**: Jazyk 1 a Jazyk 2, každý s vlastní klávesovou zkratkou. Výchozí nastavení je angličtina na Ctrl+Alt+1 a čeština na Ctrl+Alt+2.

U diktátu spuštěného jazykovou zkratkou se jazyk nerozpoznává. Model (třeba Canary 1B v2) proto nedostane špatný jazyk a řeč nepřeloží. Hlavní zkratka se dál řídí globálním nastavením jazyka (Auto nebo zvolený jazyk).

## Instalace a aktualizace

- Instalátor pro Windows x64 je ve [vydáních tohoto forku](https://github.com/sidlos/Handy/releases/latest) (`Handy_*_x64-setup.exe`). Nainstaluje se místo oficiálního Handy a nastavení i modely zůstanou zachované.
- Instalátor není podepsaný certifikátem, takže Windows SmartScreen při první instalaci varuje: zvol „Další informace“ → „Přesto spustit“.
- Aktualizace stahuje aplikace z tohoto forku a podepisuje je klíč, který je uložený v secrets forku (`TAURI_SIGNING_PRIVATE_KEY`).
- Workflow `Fork: sync upstream and release` běží každý den. Když vyjde nové oficiální Handy, přenese na něj úpravu, sestaví instalátor a vydá ho jako verzi `<upstream>-1`. Aplikace ji pak nabídne jako běžnou aktualizaci.
- Když se úprava na novou verzi nedá přenést, workflow selže a založí issue **Fork release failed**. Aplikace do té doby zůstane na poslední funkční verzi.

## Ruční změny

- Změny aplikace se commitují do větve `language-shortcuts`. Před pushnutím se zvýší číslo za pomlčkou ve `src-tauri/tauri.conf.json` (např. `0.10.2-1` → `0.10.2-2`). Push spustí build a vydání.
- `.fork/base` obsahuje upstream verzi, na které fork stojí. Workflow ji aktualizuje sám.
- Soubory v `.github/workflows` se z upstreamu nepřenášejí, protože `GITHUB_TOKEN` je nesmí měnit. Pokud upstream změní build (`build.yml`), je potřeba ho převzít ručně.
