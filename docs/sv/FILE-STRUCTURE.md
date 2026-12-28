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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · Svenska · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Filstruktur

```
module/                         # flashbar modulrot (module.prop överst i zip-filen)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # flash-hook: gallring per ABI, .sha256-kontroll, initiering av config, aktivering utan omstart
├── service.sh                  # uppstart: VDLU-kontroll av flashlös uppdatering (frikopplad, gör inget utan ett flöde)
├── uninstall.sh                # rensning av tillfälligt tillstånd (behåller config)
├── update.json                 # version + zipUrl för uppdateraren i appen
├── META-INF/.../update-binary  # installerarstubb för KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # medföljande integritetskontroll vid flash (avbryter vid avvikelse)
├── scripts/
│   ├── common.sh               # delat bibliotek: ABI/PATH, pm/dumpsys/fw-omslag, JSON+jq, ABX xml_edit
│   ├── helper.sh               # JSON-kontrakt för WebUI (verb, långa operationer frikopplas + opid)
│   └── worker.sh               # frikopplad installationsmotor (4 lägen, verifierarväxel, förfalskning av installationskälla, session API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # delat WebUI-skal (tema, skala, typsnitt)
│   ├── cs-dropdown.js cs-dropdown.css                       # temaanpassad custom-select
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # VDLU-widget för självuppdatering
│   ├── lang/en.js + <code>.json    # strängar på 22 språk
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [byggt av CI, 4 ABI:er]
└── vdlu/                       # medföljande VDLiveUpdate-motor (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # dessa guider (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 språk
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Körtidstillstånd lever i `/data/adb/vdinstaller/` (config, loggar, staging), utanför modulkatalogen,
så det överlever uppdateringar.

## Var man börjar

- För att förstå motorn, läs `scripts/common.sh` och sedan `scripts/worker.sh`.
- För att förstå gränssnittet, läs `webroot/index.html` och `webroot/scripts.js`.
- För att automatisera det, läs [AI-AGENTS](AI-AGENTS.md) (JSON-kontraktet i `helper.sh`).
- För hur det hänger ihop, läs [ARCHITECTURE](ARCHITECTURE.md).

## Dokumentation

- [USER-GUIDE](USER-GUIDE.md), installation, lägena, alternativ, felsökning.
- [ARCHITECTURE](ARCHITECTURE.md), hur WebUI, helper och worker hänger ihop.
- [BINARIES](BINARIES.md), medföljande binärer, proveniens och granskning.
- [AI-AGENTS](AI-AGENTS.md), det huvudlösa JSON-kontraktet.

<!-- doc-footer -->

---

> _Denna dokumentation genererades med Claude (Anthropic) och underhålls av VD171. Rättelser och förbättringar välkomnas, se [CONTRIBUTING.md](CONTRIBUTING.md)._
