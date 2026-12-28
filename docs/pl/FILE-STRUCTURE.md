<!--
  ======================================================================
   VD INSTALLER  ::  frictionless root sideload installer
   Install sideload APKs as root (single/batch/split), no friction: KernelSU/APatch/Magisk WebUI.

   Copyright (C) 2026  VD171
   SPDX-License-Identifier: AGPL-3.0-or-later

   Free software under the GNU AGPL v3 or later. NETWORK COPYLEFT: run a
   modified version, even as a service, and you MUST offer its source.

   Site           : https://vd171.ru
   Site           : https://vd.priv8.ru
   Site           : https://vd171.github.io/VD-Modules/
   Source         : https://github.com/VD171/VD-Installer
   GitHub         : @VD171 https://github.com/VD171
   XDA-Developers : @VD171 https://xdaforums.com/m/vd171.4699873/
   XDA thread     : https://xdaforums.com/t/VD-Installer.4809504/
   Telegram       : @VD_Priv8 https://t.me/VD_Priv8
   Channel        : @Priv8_VD https://t.me/Priv8_VD
   Discord        : @VD.Priv8 https://discord.com/users/1296831918989639721
   E-mail         : vd.priv8@pm.me
  ======================================================================
-->

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · Polski · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Struktura plików

```
module/                         # katalog główny modułu do flashowania (module.prop w katalogu głównym zipa)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # hook flashowania: usuwanie zbędnych ABI, bramka .sha256, wstępna konfiguracja, aktywacja bez restartu
├── service.sh                  # boot: sprawdzenie aktualizacji VDLU bez flashowania (odłączone, no-op bez feedu)
├── uninstall.sh                # czyszczenie stanu przejściowego (zachowuje config)
├── update.json                 # wersja + zipUrl dla aktualizatora w aplikacji
├── META-INF/.../update-binary  # stub instalatora KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # dołączona bramka integralności podczas flashowania (przerywa przy niezgodności)
├── scripts/
│   ├── common.sh               # współdzielona biblioteka: ABI/PATH, wrappery pm/dumpsys/fw, JSON+jq, ABX xml_edit
│   ├── helper.sh               # kontrakt JSON WebUI (czasowniki, długie operacje odłączają się + opid)
│   └── worker.sh               # odłączony silnik instalacji (4 tryby, przełącznik weryfikatora, podmiana źródła instalacji, API sesji)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # współdzielona powłoka WebUI (motyw, skala, czcionki)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select z motywem
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # widget samoaktualizacji VDLU
│   ├── lang/en.js + <code>.json    # ciągi znaków dla 22 języków
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [zbudowane przez CI, 4 ABI]
└── vdlu/                       # dołączony silnik VDLiveUpdate (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # te przewodniki (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 języki
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Stan czasu działania znajduje się w `/data/adb/vdinstaller/` (konfiguracja, logi, pliki tymczasowe), poza
katalogiem modułu, więc przeżywa aktualizacje.

## Od czego zacząć

- Aby zrozumieć silnik, przeczytaj `scripts/common.sh`, a potem `scripts/worker.sh`.
- Aby zrozumieć interfejs, przeczytaj `webroot/index.html` i `webroot/scripts.js`.
- Aby to zautomatyzować, przeczytaj [AI-AGENTS](AI-AGENTS.md) (kontrakt JSON `helper.sh`).
- Aby zobaczyć, jak to się składa w całość, przeczytaj [ARCHITECTURE](ARCHITECTURE.md).

## Dokumentacja

- [USER-GUIDE](USER-GUIDE.md), instalacja, tryby, opcje, rozwiązywanie problemów.
- [ARCHITECTURE](ARCHITECTURE.md), jak WebUI, helper i worker składają się w całość.
- [BINARIES](BINARIES.md), dołączone binaria, pochodzenie i audyt.
- [AI-AGENTS](AI-AGENTS.md), bezgłowy kontrakt JSON.

<!-- doc-footer -->

---

> _Ta dokumentacja została wygenerowana za pomocą Claude (Anthropic) i jest utrzymywana przez VD171. Poprawki i ulepszenia są mile widziane, zobacz [CONTRIBUTING.md](CONTRIBUTING.md)._
