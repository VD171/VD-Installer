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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · Čeština · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Struktura souborů

```
module/                         # kořen flashovatelného modulu (module.prop v kořeni zipu)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # flash hook: prořezání podle ABI, kontrola .sha256, výchozí konfigurace, aktivace bez restartu
├── service.sh                  # boot: kontrola aktualizace VDLU bez flashování (oddělená, bez efektu bez feedu)
├── uninstall.sh                # úklid přechodného stavu (zachovává konfiguraci)
├── update.json                 # verze + zipUrl pro aktualizátor v aplikaci
├── META-INF/.../update-binary  # instalační stub KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # přibalená kontrola integrity při flashování (přeruší při neshodě)
├── scripts/
│   ├── common.sh               # sdílená knihovna: ABI/PATH, obaly pm/dumpsys/fw, JSON+jq, ABX xml_edit
│   ├── helper.sh               # JSON smlouva WebUI (slovesa, dlouhé operace se odpojí + opid)
│   └── worker.sh               # oddělený instalační engine (4 režimy, přepínač ověřovače, podvržení zdroje instalace, session API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # sdílený shell WebUI (motiv, měřítko, písma)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select s motivem
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # widget samoaktualizace VDLU
│   ├── lang/en.js + <code>.json    # řetězce ve 22 jazycích
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [sestaveno pomocí CI, 4 ABI]
└── vdlu/                       # přibalený engine VDLiveUpdate (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # tyto příručky (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 jazyků
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Stav za běhu žije v `/data/adb/vdinstaller/` (konfigurace, logy, staging), mimo adresář modulu, takže
přežívá aktualizace.

## Kde začít

- Pro pochopení enginu si přečtěte `scripts/common.sh` a poté `scripts/worker.sh`.
- Pro pochopení rozhraní si přečtěte `webroot/index.html` a `webroot/scripts.js`.
- Pro automatizaci si přečtěte [AI-AGENTS](AI-AGENTS.md) (JSON smlouva `helper.sh`).
- Pro to, jak to do sebe zapadá, si přečtěte [ARCHITECTURE](ARCHITECTURE.md).

## Dokumentace

- [USER-GUIDE](USER-GUIDE.md), instalace, režimy, možnosti, řešení problémů.
- [ARCHITECTURE](ARCHITECTURE.md), jak do sebe zapadají WebUI, helper a worker.
- [BINARIES](BINARIES.md), přibalené binárky, provenience a audit.
- [AI-AGENTS](AI-AGENTS.md), headless JSON smlouva.

<!-- doc-footer -->

---

> _Tato dokumentace byla vytvořena pomocí Claude (Anthropic) a spravuje ji VD171. Opravy a vylepšení jsou vítány, viz [CONTRIBUTING.md](CONTRIBUTING.md)._
