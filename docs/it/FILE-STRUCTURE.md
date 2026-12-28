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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · Italiano · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Struttura dei file

```
module/                         # radice del modulo flashabile (module.prop nella radice dello zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # hook di flash: rimozione delle ABI superflue, gate .sha256, config iniziale, attivazione senza riavvio
├── service.sh                  # boot: controllo di aggiornamento flashless di VDLU (distaccato, no-op senza un feed)
├── uninstall.sh                # pulizia dello stato transitorio (mantiene la config)
├── update.json                 # versione + zipUrl per l'updater integrato nell'app
├── META-INF/.../update-binary  # stub di installer KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # gate di integrità incorporato, eseguito in fase di flash (si interrompe in caso di mancata corrispondenza)
├── scripts/
│   ├── common.sh               # libreria condivisa: ABI/PATH, wrapper pm/dumpsys/fw, JSON+jq, xml_edit ABX
│   ├── helper.sh               # contratto JSON della WebUI (verbi, le operazioni lunghe si distaccano + opid)
│   └── worker.sh               # motore di installazione distaccato (4 modalità, interruttore del verificatore, falsificazione dell'origine di installazione, API di sessione)
├── webroot/                    # la WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell condivisa della WebUI (tema, scala, font)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select con tema
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # widget di autoaggiornamento di VDLU
│   ├── lang/en.js + <code>.json    # stringhe in 22 lingue
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [compilati dalla CI, 4 ABI]
└── vdlu/                       # motore VDLiveUpdate incorporato (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # queste guide (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 lingue
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Lo stato di runtime risiede in `/data/adb/vdinstaller/` (config, log, staging), fuori dalla directory del
modulo, così sopravvive agli aggiornamenti.

## Da dove iniziare

- Per capire il motore, leggi `scripts/common.sh` poi `scripts/worker.sh`.
- Per capire l'interfaccia, leggi `webroot/index.html` e `webroot/scripts.js`.
- Per automatizzarlo, leggi [AI-AGENTS](AI-AGENTS.md) (il contratto JSON di `helper.sh`).
- Per come si incastra il tutto, leggi [ARCHITECTURE](ARCHITECTURE.md).

## Documentazione

- [USER-GUIDE](USER-GUIDE.md), installazione, le modalità, le opzioni, la risoluzione dei problemi.
- [ARCHITECTURE](ARCHITECTURE.md), come si incastrano WebUI, helper e worker.
- [BINARIES](BINARIES.md), binari inclusi, provenienza e verifica.
- [AI-AGENTS](AI-AGENTS.md), il contratto JSON headless.

<!-- doc-footer -->

---

> _Questa documentazione è stata generata con Claude (Anthropic) ed è gestita da VD171. Correzioni e miglioramenti sono benvenuti, vedi [CONTRIBUTING.md](CONTRIBUTING.md)._
