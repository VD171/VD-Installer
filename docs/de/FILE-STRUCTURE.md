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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · Deutsch · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Dateistruktur

```
module/                         # flashbares Modul-Wurzelverzeichnis (module.prop in der obersten Ebene der Zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # Flash-Hook: Bereinigung pro ABI, .sha256-Prüfung, Konfiguration anlegen, Aktivierung ohne Neustart
├── service.sh                  # Boot: VDLU-Update-Prüfung ohne Flashen (abgekoppelt, ohne Feed wirkungslos)
├── uninstall.sh                # Bereinigung des flüchtigen Zustands (behält die Konfiguration)
├── update.json                 # Version + zipUrl für den In-App-Updater
├── META-INF/.../update-binary  # KernelSU/APatch/Magisk-Installer-Stub
├── .vd/sha256-gate.sh          # mitgelieferte Integritätsprüfung zur Flash-Zeit (bricht bei Nichtübereinstimmung ab)
├── scripts/
│   ├── common.sh               # gemeinsame Bibliothek: ABI/PATH, pm/dumpsys/fw-Wrapper, JSON+jq, ABX xml_edit
│   ├── helper.sh               # JSON-Vertrag der WebUI (Verben, lange Operationen werden abgekoppelt + opid)
│   └── worker.sh               # abgekoppelte Installations-Engine (4 Modi, Verifizierer-Schalter, Fälschung der Installationsquelle, Session-API)
├── webroot/                    # die WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # gemeinsame WebUI-Shell (Theme, Skalierung, Schriften)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select mit Theme
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # VDLU-Selbstaktualisierungs-Widget
│   ├── lang/en.js + <code>.json    # Strings in 22 Sprachen
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [gebaut von CI, 4 ABIs]
└── vdlu/                       # mitgelieferte VDLiveUpdate-Engine (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # diese Anleitungen (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 Sprachen
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Der Laufzeitzustand liegt in `/data/adb/vdinstaller/` (Konfiguration, Logs, Staging), außerhalb des
Modulverzeichnisses, sodass er Updates übersteht.

## Wo man anfängt

- Um die Engine zu verstehen, lies `scripts/common.sh` und dann `scripts/worker.sh`.
- Um die Oberfläche zu verstehen, lies `webroot/index.html` und `webroot/scripts.js`.
- Um es zu automatisieren, lies [AI-AGENTS](AI-AGENTS.md) (den `helper.sh`-JSON-Vertrag).
- Um zu sehen, wie es zusammenpasst, lies [ARCHITECTURE](ARCHITECTURE.md).

## Dokumentation

- [USER-GUIDE](USER-GUIDE.md), Installation, die Modi, Optionen, Fehlerbehebung.
- [ARCHITECTURE](ARCHITECTURE.md), wie WebUI, Helper und Worker zusammenpassen.
- [BINARIES](BINARIES.md), mitgelieferte Binaries, Herkunft und Prüfung.
- [AI-AGENTS](AI-AGENTS.md), der headless JSON-Vertrag.

<!-- doc-footer -->

---

> _Diese Dokumentation wurde mit Claude (Anthropic) erstellt und wird von VD171 gepflegt. Korrekturen und Verbesserungen sind willkommen, siehe [CONTRIBUTING.md](CONTRIBUTING.md)._
