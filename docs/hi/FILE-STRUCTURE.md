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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · हिन्दी · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# फ़ाइल संरचना

```
module/                         # फ़्लैश करने योग्य मॉड्यूल का रूट (zip के शीर्ष पर module.prop)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # फ़्लैश हुक: प्रति-ABI छंटाई, .sha256 गेट, कॉन्फ़िग सीड, बिना रीबूट सक्रियण
├── service.sh                  # बूट: VDLU फ़्लैशलेस-अपडेट जाँच (अलग किया गया, feed के बिना निष्क्रिय)
├── uninstall.sh                # क्षणिक स्थिति की सफ़ाई (कॉन्फ़िग रखता है)
├── update.json                 # इन-ऐप अपडेटर के लिए संस्करण + zipUrl
├── META-INF/.../update-binary  # KernelSU/APatch/Magisk इंस्टॉलर स्टब
├── .vd/sha256-gate.sh          # बंडल किया गया फ़्लैश-टाइम इंटीग्रिटी गेट (बेमेल होने पर रद्द कर देता है)
├── scripts/
│   ├── common.sh               # साझा लाइब्रेरी: ABI/PATH, pm/dumpsys/fw रैपर, JSON+jq, ABX xml_edit
│   ├── helper.sh               # WebUI JSON अनुबंध (verbs, लंबे ऑपरेशन अलग हो जाते हैं + opid)
│   └── worker.sh               # अलग किया गया इंस्टॉल इंजन (4 मोड, वेरिफ़ायर टॉगल, इंस्टॉल स्रोत स्पूफ़, session API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # साझा WebUI shell (थीम, स्केल, फ़ॉन्ट)
│   ├── cs-dropdown.js cs-dropdown.css                       # थीम वाला custom-select
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # VDLU सेल्फ़-अपडेट विजेट
│   ├── lang/en.js + <code>.json    # 22 भाषाओं की स्ट्रिंग्स
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [CI द्वारा निर्मित, 4 ABI]
└── vdlu/                       # बंडल किया गया VDLiveUpdate इंजन (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # ये गाइड (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 भाषाएँ
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

रनटाइम स्थिति `/data/adb/vdinstaller/` में रहती है (config, logs, staging), मॉड्यूल डायरेक्टरी के बाहर,
इसलिए यह अपडेट के बाद भी बनी रहती है।

## कहाँ से शुरू करें

- इंजन को समझने के लिए, `scripts/common.sh` फिर `scripts/worker.sh` पढ़ें।
- UI को समझने के लिए, `webroot/index.html` और `webroot/scripts.js` पढ़ें।
- इसे स्वचालित करने के लिए, [AI-AGENTS](AI-AGENTS.md) पढ़ें (`helper.sh` JSON अनुबंध)।
- यह सब कैसे एक साथ जुड़ता है, इसके लिए [ARCHITECTURE](ARCHITECTURE.md) पढ़ें।

## दस्तावेज़ीकरण

- [USER-GUIDE](USER-GUIDE.md), इंस्टॉल, मोड, विकल्प, समस्या निवारण।
- [ARCHITECTURE](ARCHITECTURE.md), WebUI, helper और worker कैसे एक साथ जुड़ते हैं।
- [BINARIES](BINARIES.md), बंडल की गई बाइनरी, प्रामाणिकता और ऑडिट।
- [AI-AGENTS](AI-AGENTS.md), हेडलेस JSON अनुबंध।

<!-- doc-footer -->

---

> _यह दस्तावेज़ Claude (Anthropic) से तैयार किया गया है और इसे VD171 द्वारा अनुरक्षित किया जाता है। सुधार और संशोधन का स्वागत है, देखें [CONTRIBUTING.md](CONTRIBUTING.md)।_
