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

> **Languages:** [English](../FILE-STRUCTURE.md) · العربية · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# بنية الملفات

```
module/                         # جذر الوحدة القابلة للتفليش (module.prop في أعلى الـ zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # خطاف التفليش: تقليم لكل ABI، بوابة .sha256، تهيئة الإعدادات الأولية، تفعيل بلا إعادة تشغيل
├── service.sh                  # الإقلاع: فحص تحديث VDLU بلا تفليش (منفصل، بلا تأثير بدون feed)
├── uninstall.sh                # تنظيف الحالة المؤقتة (يحتفظ بالإعدادات)
├── update.json                 # الإصدار + zipUrl للمُحدِّث داخل التطبيق
├── META-INF/.../update-binary  # مثبِّت مصغّر (stub) لـ KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # بوابة سلامة وقت التفليش المُضمَّنة (تُجهِض عند عدم التطابق)
├── scripts/
│   ├── common.sh               # مكتبة مشتركة: ABI/PATH، أغلفة pm/dumpsys/fw، JSON+jq، ABX xml_edit
│   ├── helper.sh               # عقد JSON الخاص بـ WebUI (الأفعال، العمليات الطويلة تنفصل + opid)
│   └── worker.sh               # محرّك تثبيت منفصل (4 أوضاع، مفتاح المدقّق، انتحال مصدر التثبيت، session API)
├── webroot/                    # الـ WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell مشترك لـ WebUI (السِمة، المقياس، الخطوط)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select منسَّق بالسِمة
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # أداة التحديث الذاتي لـ VDLU
│   ├── lang/en.js + <code>.json    # سلاسل بـ 22 لغة
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [مبني بواسطة CI، 4 ABI]
└── vdlu/                       # محرك VDLiveUpdate المُضمَّن (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # هذه الأدلة (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 لغة
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

تعيش حالة التشغيل في `/data/adb/vdinstaller/` (الإعدادات، السجلات، التجهيز)، خارج دليل الوحدة، فتبقى بعد
التحديثات.

## من أين تبدأ

- لفهم المحرك، اقرأ `scripts/common.sh` ثم `scripts/worker.sh`.
- لفهم الواجهة، اقرأ `webroot/index.html` و`webroot/scripts.js`.
- لأتمتته، اقرأ [AI-AGENTS](AI-AGENTS.md) (عقد JSON لـ `helper.sh`).
- لمعرفة كيف يتكامل كل شيء، اقرأ [ARCHITECTURE](ARCHITECTURE.md).

## التوثيق

- [USER-GUIDE](USER-GUIDE.md)، التثبيت، الأوضاع، الخيارات، استكشاف الأخطاء.
- [ARCHITECTURE](ARCHITECTURE.md)، كيف تتكامل الـ WebUI والـ helper والـ worker.
- [BINARIES](BINARIES.md)، الملفات التنفيذية المرفقة، والمصدر، والتدقيق.
- [AI-AGENTS](AI-AGENTS.md)، عقد JSON بلا واجهة (headless).

<!-- doc-footer -->

---

> _تم إنشاء هذا التوثيق باستخدام Claude (Anthropic) ويتولى صيانته VD171. التصحيحات والتحسينات مرحّب بها؛ راجع [CONTRIBUTING.md](CONTRIBUTING.md)._
