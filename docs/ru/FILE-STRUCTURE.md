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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · Русский · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Структура файлов

```
module/                         # корень прошиваемого модуля (module.prop в корне zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # хук прошивки: отсечение по ABI, проверка .sha256, инициализация config, активация без перезагрузки
├── service.sh                  # загрузка: проверка обновления VDLU без прошивки (отсоединённая, ничего не делает без фида)
├── uninstall.sh                # очистка временного состояния (сохраняет config)
├── update.json                 # версия + zipUrl для встроенного средства обновления
├── META-INF/.../update-binary  # заглушка установщика KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # встроенная проверка целостности во время прошивки (прерывает при несовпадении)
├── scripts/
│   ├── common.sh               # общая библиотека: ABI/PATH, обёртки pm/dumpsys/fw, JSON+jq, ABX xml_edit
│   ├── helper.sh               # JSON-контракт WebUI (глаголы, долгие операции отсоединяются + opid)
│   └── worker.sh               # отсоединённый движок установки (4 режима, переключатель верификатора, подмена источника установки, session API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # общая оболочка WebUI (тема, масштаб, шрифты)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select с темой
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # виджет самообновления VDLU
│   ├── lang/en.js + <code>.json    # строки на 22 языках
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [собрано CI, 4 ABI]
└── vdlu/                       # встроенный движок VDLiveUpdate (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # эти руководства (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 языка
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Состояние времени выполнения находится в `/data/adb/vdinstaller/` (конфигурация, логи, промежуточные
файлы), вне каталога модуля, поэтому оно переживает обновления.

## С чего начать

- Чтобы понять движок, прочитайте `scripts/common.sh`, затем `scripts/worker.sh`.
- Чтобы понять интерфейс, прочитайте `webroot/index.html` и `webroot/scripts.js`.
- Чтобы автоматизировать его, прочитайте [AI-AGENTS](AI-AGENTS.md) (контракт JSON `helper.sh`).
- Чтобы понять, как всё сочетается, прочитайте [ARCHITECTURE](ARCHITECTURE.md).

## Документация

- [USER-GUIDE](USER-GUIDE.md), установка, режимы, параметры, устранение неполадок.
- [ARCHITECTURE](ARCHITECTURE.md), как WebUI, helper и worker сочетаются вместе.
- [BINARIES](BINARIES.md), встроенные бинарные файлы, происхождение и аудит.
- [AI-AGENTS](AI-AGENTS.md), безголовый контракт JSON.

<!-- doc-footer -->

---

> _Эта документация создана с помощью Claude (Anthropic) и поддерживается VD171. Исправления и улучшения приветствуются, см. [CONTRIBUTING.md](CONTRIBUTING.md)._
