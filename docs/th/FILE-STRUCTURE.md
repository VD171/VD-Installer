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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · ไทย · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# โครงสร้างไฟล์

```
module/                         # โฟลเดอร์รากของโมดูลที่แฟลชได้ (module.prop อยู่ที่ระดับบนสุดของ zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # ฮุกการแฟลช: ตัดตาม ABI, ตรวจ .sha256, สร้าง config เริ่มต้น, เปิดใช้งานโดยไม่ต้องรีบูต
├── service.sh                  # บูต: ตรวจการอัปเดตแบบไม่แฟลชของ VDLU (แยกตัว, ไม่ทำอะไรหากไม่มีฟีด)
├── uninstall.sh                # ล้างสถานะชั่วคราว (เก็บ config ไว้)
├── update.json                 # เวอร์ชัน + zipUrl สำหรับตัวอัปเดตในแอป
├── META-INF/.../update-binary  # สตับตัวติดตั้ง KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # ด่านตรวจความสมบูรณ์ตอนแฟลชที่รวมมา (ยกเลิกเมื่อไม่ตรงกัน)
├── scripts/
│   ├── common.sh               # ไลบรารีที่ใช้ร่วมกัน: ABI/PATH, ตัวหุ้ม pm/dumpsys/fw, JSON+jq, ABX xml_edit
│   ├── helper.sh               # สัญญา JSON ของ WebUI (เวิร์บ, การดำเนินการที่ใช้เวลานานจะแยกตัว + opid)
│   └── worker.sh               # เอนจินการติดตั้งที่แยกตัว (4 โหมด, สวิตช์ตัวตรวจสอบ, ปลอมแหล่งติดตั้ง, session API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell ของ WebUI ที่ใช้ร่วมกัน (ธีม, สเกล, ฟอนต์)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select ตามธีม
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # วิดเจ็ตอัปเดตตัวเองของ VDLU
│   ├── lang/en.js + <code>.json    # สตริง 22 ภาษา
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [สร้างโดย CI, 4 ABI]
└── vdlu/                       # เอนจิน VDLiveUpdate ที่รวมมา (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # คู่มือเหล่านี้ (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 ภาษา
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

สถานะขณะรันอยู่ที่ `/data/adb/vdinstaller/` (config, logs, staging) นอกไดเรกทอรีของโมดูล จึงอยู่รอดข้าม
การอัปเดต

## เริ่มต้นจากตรงไหน

- เพื่อเข้าใจเอนจิน ให้อ่าน `scripts/common.sh` แล้วตามด้วย `scripts/worker.sh`
- เพื่อเข้าใจ UI ให้อ่าน `webroot/index.html` และ `webroot/scripts.js`
- เพื่อทำให้อัตโนมัติ ให้อ่าน [AI-AGENTS](AI-AGENTS.md) (สัญญา JSON ของ `helper.sh`)
- เพื่อดูว่ามันประกอบกันอย่างไร ให้อ่าน [ARCHITECTURE](ARCHITECTURE.md)

## เอกสาร

- [USER-GUIDE](USER-GUIDE.md), การติดตั้ง โหมดต่าง ๆ ตัวเลือก การแก้ปัญหา
- [ARCHITECTURE](ARCHITECTURE.md), WebUI, helper และ worker ประกอบกันอย่างไร
- [BINARIES](BINARIES.md), ไบนารีที่มาพร้อม ที่มา และการตรวจสอบ
- [AI-AGENTS](AI-AGENTS.md), สัญญา JSON แบบไม่มีส่วนติดต่อ

<!-- doc-footer -->

---

> _เอกสารนี้สร้างขึ้นด้วย Claude (Anthropic) และดูแลโดย VD171 ยินดีรับการแก้ไขและการปรับปรุง ดู [CONTRIBUTING.md](CONTRIBUTING.md)_
