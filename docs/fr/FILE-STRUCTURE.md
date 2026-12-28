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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · Français · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Structure des fichiers

```
module/                         # racine du module flashable (module.prop à la racine du zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # hook de flash : élagage par ABI, contrôle .sha256, configuration initiale, activation sans redémarrage
├── service.sh                  # démarrage : vérification de mise à jour VDLU sans flash (détachée, sans effet sans feed)
├── uninstall.sh                # nettoyage de l'état transitoire (conserve la configuration)
├── update.json                 # version + zipUrl pour l'outil de mise à jour intégré à l'app
├── META-INF/.../update-binary  # stub d'installateur KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # contrôle d'intégrité intégré, exécuté au flash (abandonne en cas de non-correspondance)
├── scripts/
│   ├── common.sh               # bibliothèque partagée : ABI/PATH, wrappers pm/dumpsys/fw, JSON+jq, ABX xml_edit
│   ├── helper.sh               # contrat JSON de la WebUI (verbes, les opérations longues se détachent + opid)
│   └── worker.sh               # moteur d'installation détaché (4 modes, interrupteur du vérificateur, falsification de la source d'installation, session API)
├── webroot/                    # la WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell partagé de la WebUI (thème, échelle, polices)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select avec thème
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # widget d'auto-mise à jour VDLU
│   ├── lang/en.js + <code>.json    # chaînes en 22 langues
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [compilé par la CI, 4 ABI]
└── vdlu/                       # moteur VDLiveUpdate inclus (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # ces guides (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 langues
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

L'état d'exécution réside dans `/data/adb/vdinstaller/` (config, logs, staging), hors du répertoire du
module, afin de survivre aux mises à jour.

## Par où commencer

- Pour comprendre le moteur, lisez `scripts/common.sh` puis `scripts/worker.sh`.
- Pour comprendre l'interface, lisez `webroot/index.html` et `webroot/scripts.js`.
- Pour l'automatiser, lisez [AI-AGENTS](AI-AGENTS.md) (le contrat JSON de `helper.sh`).
- Pour voir comment tout s'imbrique, lisez [ARCHITECTURE](ARCHITECTURE.md).

## Documentation

- [USER-GUIDE](USER-GUIDE.md), installation, les modes, options, dépannage.
- [ARCHITECTURE](ARCHITECTURE.md), comment la WebUI, le helper et le worker s'imbriquent.
- [BINARIES](BINARIES.md), binaires intégrés, provenance et audit.
- [AI-AGENTS](AI-AGENTS.md), le contrat JSON sans interface.

<!-- doc-footer -->

---

> _Cette documentation a été générée avec Claude (Anthropic) et est maintenue par VD171. Les corrections et améliorations sont les bienvenues, voir [CONTRIBUTING.md](CONTRIBUTING.md)._
