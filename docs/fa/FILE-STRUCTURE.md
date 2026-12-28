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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · فارسی · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# ساختار فایل‌ها

```
module/                         # ریشهٔ ماژول قابل فلش (module.prop در بالای zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # قلاب فلش: هرس برای هر ABI، بررسی .sha256، مقداردهی اولیهٔ پیکربندی، فعال‌سازی بدون راه‌اندازی مجدد
├── service.sh                  # بوت: بررسی به‌روزرسانی VDLU بدون فلش (جداشده، بدون feed بی‌اثر)
├── uninstall.sh                # پاک‌سازی وضعیت گذرا (پیکربندی را نگه می‌دارد)
├── update.json                 # نسخه + zipUrl برای به‌روزرسان درون‌برنامه‌ای
├── META-INF/.../update-binary  # استاب نصب‌کنندهٔ KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # بررسی یکپارچگی همراه، هنگام فلش (در صورت عدم تطابق لغو می‌کند)
├── scripts/
│   ├── common.sh               # کتابخانهٔ مشترک: ABI/PATH، پوشش‌دهنده‌های pm/dumpsys/fw، JSON+jq، ABX xml_edit
│   ├── helper.sh               # قرارداد JSON مربوط به WebUI (فعل‌ها، عملیات طولانی جدا می‌شوند + opid)
│   └── worker.sh               # موتور نصب جداشده (4 حالت، کلید بررسی‌کننده، جعل منبع نصب، session API)
├── webroot/                    # خود WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell مشترک WebUI (پوسته، مقیاس، فونت‌ها)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select هماهنگ با پوسته
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # ویجت خودبه‌روزرسانی VDLU
│   ├── lang/en.js + <code>.json    # رشته‌های 22 زبان
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [ساخته‌شده توسط CI، 4 ABI]
└── vdlu/                       # موتور VDLiveUpdate همراه‌شده (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # این راهنماها (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 زبان
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

وضعیت زمان اجرا در `/data/adb/vdinstaller/` قرار دارد (config، logها، staging)، خارج از پوشه‌ی ماژول، پس
از به‌روزرسانی‌ها دوام می‌آورد.

## از کجا شروع کنیم

- برای درک موتور، `scripts/common.sh` و سپس `scripts/worker.sh` را بخوانید.
- برای درک رابط کاربری، `webroot/index.html` و `webroot/scripts.js` را بخوانید.
- برای خودکارسازی آن، [AI-AGENTS](AI-AGENTS.md) (قرارداد JSON مربوط به `helper.sh`) را بخوانید.
- برای اینکه ببینید چگونه کنار هم قرار می‌گیرند، [ARCHITECTURE](ARCHITECTURE.md) را بخوانید.

## مستندات

- [USER-GUIDE](USER-GUIDE.md)، نصب، حالت‌ها، گزینه‌ها، عیب‌یابی.
- [ARCHITECTURE](ARCHITECTURE.md)، چگونگی کنار هم قرار گرفتن WebUI، helper و worker.
- [BINARIES](BINARIES.md)، باینری‌های همراه، منشأ و حسابرسی.
- [AI-AGENTS](AI-AGENTS.md)، قرارداد JSON بدون رابط.

<!-- doc-footer -->

---

> _این مستندات با Claude (Anthropic) تولید شده و توسط VD171 نگهداری می‌شود. اصلاحات و بهبودها خوش‌آمد است؛ به [CONTRIBUTING.md](CONTRIBUTING.md) مراجعه کنید._
