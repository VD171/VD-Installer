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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · Nederlands · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Bestandsstructuur

```
module/                         # root van de flashbare module (module.prop in de hoofdmap van de zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # flash-hook: snoeien per ABI, .sha256-gate, configuratie aanmaken, activering zonder herstart
├── service.sh                  # boot: VDLU flashless-updatecontrole (losgekoppeld, no-op zonder feed)
├── uninstall.sh                # opschonen van de tijdelijke staat (behoudt de configuratie)
├── update.json                 # versie + zipUrl voor de in-app-updater
├── META-INF/.../update-binary  # KernelSU/APatch/Magisk installer-stub
├── .vd/sha256-gate.sh          # meegeleverde integriteits-gate tijdens het flashen (breekt af bij een mismatch)
├── scripts/
│   ├── common.sh               # gedeelde bibliotheek: ABI/PATH, pm/dumpsys/fw-wrappers, JSON+jq, ABX xml_edit
│   ├── helper.sh               # WebUI JSON-contract (verbs, lange bewerkingen worden losgekoppeld + opid)
│   └── worker.sh               # losgekoppelde installatie-engine (4 modi, verifier-schakelaar, installatiebron-spoof, sessie-API)
├── webroot/                    # de WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # gedeelde WebUI-shell (thema, schaal, lettertypen)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select met thema
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # VDLU-zelfupdate-widget
│   ├── lang/en.js + <code>.json    # strings voor 22 talen
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [gebouwd door CI, 4 ABI's]
└── vdlu/                       # meegeleverde VDLiveUpdate-engine (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # deze gidsen (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 talen
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Runtime-staat leeft in `/data/adb/vdinstaller/` (config, logs, staging), buiten de modulemap, zodat het
updates overleeft.

## Waar te beginnen

- Lees `scripts/common.sh` en daarna `scripts/worker.sh` om de engine te begrijpen.
- Lees `webroot/index.html` en `webroot/scripts.js` om de UI te begrijpen.
- Lees [AI-AGENTS](AI-AGENTS.md) (het `helper.sh`-JSON-contract) om het te automatiseren.
- Lees [ARCHITECTURE](ARCHITECTURE.md) voor hoe het in elkaar past.

## Documentatie

- [USER-GUIDE](USER-GUIDE.md), installeren, de modi, opties, probleemoplossing.
- [ARCHITECTURE](ARCHITECTURE.md), hoe de WebUI, helper en worker in elkaar passen.
- [BINARIES](BINARIES.md), gebundelde binaries, herkomst en audit.
- [AI-AGENTS](AI-AGENTS.md), het headless JSON-contract.

<!-- doc-footer -->

---

> _Deze documentatie is gegenereerd met Claude (Anthropic) en wordt onderhouden door VD171. Correcties en verbeteringen zijn welkom, zie [CONTRIBUTING.md](CONTRIBUTING.md)._
