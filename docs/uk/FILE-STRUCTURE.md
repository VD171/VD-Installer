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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · Українська · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Структура файлів

```
module/                         # корінь прошиваного модуля (module.prop у корені zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # хук прошивки: відсікання за ABI, перевірка .sha256, ініціалізація config, активація без перезавантаження
├── service.sh                  # завантаження: перевірка оновлення VDLU без прошивки (відокремлена, нічого не робить без фіда)
├── uninstall.sh                # очищення тимчасового стану (зберігає config)
├── update.json                 # версія + zipUrl для вбудованого засобу оновлення
├── META-INF/.../update-binary  # заглушка інсталятора KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # вбудована перевірка цілісності під час прошивки (перериває при розбіжності)
├── scripts/
│   ├── common.sh               # спільна бібліотека: ABI/PATH, обгортки pm/dumpsys/fw, JSON+jq, ABX xml_edit
│   ├── helper.sh               # JSON-контракт WebUI (дієслова, довгі операції відокремлюються + opid)
│   └── worker.sh               # відокремлений рушій встановлення (4 режими, перемикач верифікатора, підміна джерела встановлення, session API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # спільна оболонка WebUI (тема, масштаб, шрифти)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select з темою
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # віджет самооновлення VDLU
│   ├── lang/en.js + <code>.json    # рядки 22 мовами
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [зібрано CI, 4 ABI]
└── vdlu/                       # вбудований рушій VDLiveUpdate (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # ці посібники (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 мови
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Робочий стан живе в `/data/adb/vdinstaller/` (конфігурація, журнали, проміжне розміщення), поза текою
модуля, тож він переживає оновлення.

## Звідки почати

- Щоб зрозуміти рушій, прочитайте `scripts/common.sh`, потім `scripts/worker.sh`.
- Щоб зрозуміти інтерфейс, прочитайте `webroot/index.html` та `webroot/scripts.js`.
- Щоб автоматизувати його, прочитайте [AI-AGENTS](AI-AGENTS.md) (контракт JSON `helper.sh`).
- Щоб побачити, як це поєднується, прочитайте [ARCHITECTURE](ARCHITECTURE.md).

## Документація

- [USER-GUIDE](USER-GUIDE.md), встановлення, режими, параметри, усунення несправностей.
- [ARCHITECTURE](ARCHITECTURE.md), як поєднуються WebUI, helper і worker.
- [BINARIES](BINARIES.md), вбудовані бінарники, походження та аудит.
- [AI-AGENTS](AI-AGENTS.md), безголовий контракт JSON.

<!-- doc-footer -->

---

> _Ця документація створена за допомогою Claude (Anthropic) і підтримується VD171. Виправлення та покращення вітаються, див. [CONTRIBUTING.md](CONTRIBUTING.md)._
