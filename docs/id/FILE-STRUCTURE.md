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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · Bahasa Indonesia · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Struktur berkas

```
module/                         # root modul yang bisa di-flash (module.prop di root zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # hook flash: pemangkasan per-ABI, gerbang .sha256, seed config, aktivasi tanpa reboot
├── service.sh                  # boot: pemeriksaan pembaruan flashless VDLU (terlepas, no-op tanpa feed)
├── uninstall.sh                # pembersihan status sementara (config dipertahankan)
├── update.json                 # versi + zipUrl untuk pembaru dalam aplikasi
├── META-INF/.../update-binary  # stub pemasang KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # gerbang integritas saat flash yang disertakan (membatalkan jika tidak cocok)
├── scripts/
│   ├── common.sh               # pustaka bersama: ABI/PATH, pembungkus pm/dumpsys/fw, JSON+jq, xml_edit ABX
│   ├── helper.sh               # kontrak JSON WebUI (verb, operasi panjang terlepas + opid)
│   └── worker.sh               # mesin pemasangan terlepas (4 mode, sakelar verifikator, pemalsuan sumber pemasangan, API sesi)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell WebUI bersama (tema, skala, font)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select bertema
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # widget pembaruan mandiri VDLU
│   ├── lang/en.js + <code>.json    # string untuk 22 bahasa
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [dibangun oleh CI, 4 ABI]
└── vdlu/                       # mesin VDLiveUpdate yang disertakan (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # panduan ini (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 bahasa
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Keadaan runtime berada di `/data/adb/vdinstaller/` (config, log, staging), di luar direktori modul, sehingga
ia bertahan melewati pembaruan.

## Mulai dari mana

- Untuk memahami mesin, baca `scripts/common.sh` lalu `scripts/worker.sh`.
- Untuk memahami antarmuka, baca `webroot/index.html` dan `webroot/scripts.js`.
- Untuk mengotomatiskannya, baca [AI-AGENTS](AI-AGENTS.md) (kontrak JSON `helper.sh`).
- Untuk bagaimana semuanya menyatu, baca [ARCHITECTURE](ARCHITECTURE.md).

## Dokumentasi

- [USER-GUIDE](USER-GUIDE.md), instalasi, mode-modenya, opsi, pemecahan masalah.
- [ARCHITECTURE](ARCHITECTURE.md), bagaimana WebUI, helper dan worker menyatu.
- [BINARIES](BINARIES.md), biner bawaan, provenans dan audit.
- [AI-AGENTS](AI-AGENTS.md), kontrak JSON headless.

<!-- doc-footer -->

---

> _Dokumentasi ini dibuat dengan Claude (Anthropic) dan dikelola oleh VD171. Koreksi dan perbaikan dipersilakan, lihat [CONTRIBUTING.md](CONTRIBUTING.md)._
