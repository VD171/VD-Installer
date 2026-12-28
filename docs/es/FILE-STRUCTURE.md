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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · Español · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Estructura de archivos

```
module/                         # raíz del módulo flasheable (module.prop en la raíz del zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # hook de flasheo: poda por ABI, control .sha256, configuración inicial, activación sin reinicio
├── service.sh                  # arranque: comprobación de actualización de VDLU sin flasheo (desacoplada, sin efecto sin un feed)
├── uninstall.sh                # limpieza del estado transitorio (conserva la configuración)
├── update.json                 # versión + zipUrl para el actualizador integrado en la app
├── META-INF/.../update-binary  # stub de instalador KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # control de integridad incluido, se ejecuta al flashear (aborta si no coincide)
├── scripts/
│   ├── common.sh               # biblioteca compartida: ABI/PATH, envoltorios pm/dumpsys/fw, JSON+jq, ABX xml_edit
│   ├── helper.sh               # contrato JSON de la WebUI (verbos, las operaciones largas se desacoplan + opid)
│   └── worker.sh               # motor de instalación desacoplado (4 modos, interruptor del verificador, falseo del origen de instalación, session API)
├── webroot/                    # la WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell compartida de la WebUI (tema, escala, fuentes)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select con tema
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # widget de autoactualización de VDLU
│   ├── lang/en.js + <code>.json    # cadenas en 22 idiomas
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [compilado por CI, 4 ABI]
└── vdlu/                       # motor de VDLiveUpdate incluido (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # estas guías (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 idiomas
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

El estado de ejecución vive en `/data/adb/vdinstaller/` (config, logs, staging), fuera del directorio del
módulo, así que sobrevive a las actualizaciones.

## Por dónde empezar

- Para entender el motor, lee `scripts/common.sh` y luego `scripts/worker.sh`.
- Para entender la interfaz, lee `webroot/index.html` y `webroot/scripts.js`.
- Para automatizarlo, lee [AI-AGENTS](AI-AGENTS.md) (el contrato JSON de `helper.sh`).
- Para ver cómo encaja todo, lee [ARCHITECTURE](ARCHITECTURE.md).

## Documentación

- [USER-GUIDE](USER-GUIDE.md), instalación, los modos, opciones, resolución de problemas.
- [ARCHITECTURE](ARCHITECTURE.md), cómo encajan la WebUI, el helper y el worker.
- [BINARIES](BINARIES.md), binarios incluidos, procedencia y auditoría.
- [AI-AGENTS](AI-AGENTS.md), el contrato JSON sin interfaz.

<!-- doc-footer -->

---

> _Esta documentación se generó con Claude (Anthropic) y la mantiene VD171. Las correcciones y mejoras son bienvenidas, consulta [CONTRIBUTING.md](CONTRIBUTING.md)._
