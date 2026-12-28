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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · Türkçe · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Dosya yapısı

```
module/                         # flash'lanabilir modül kökü (module.prop, zip'in kök dizininde)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # flash kancası: ABI başına budama, .sha256 kontrolü, ilk config'in oluşturulması, yeniden başlatmasız etkinleştirme
├── service.sh                  # önyükleme: VDLU flash'sız güncelleme kontrolü (ayrık, feed olmadan hiçbir şey yapmaz)
├── uninstall.sh                # geçici durumun temizlenmesi (config'i korur)
├── update.json                 # uygulama içi güncelleyici için sürüm + zipUrl
├── META-INF/.../update-binary  # KernelSU/APatch/Magisk yükleyici saplaması
├── .vd/sha256-gate.sh          # pakete dahil flash anı bütünlük kontrolü (uyuşmazlıkta iptal eder)
├── scripts/
│   ├── common.sh               # paylaşılan kütüphane: ABI/PATH, pm/dumpsys/fw sarmalayıcıları, JSON+jq, ABX xml_edit
│   ├── helper.sh               # WebUI JSON sözleşmesi (fiiller, uzun işlemler ayrılır + opid)
│   └── worker.sh               # ayrık kurulum motoru (4 mod, doğrulayıcı anahtarı, kurulum kaynağı taklidi, session API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # paylaşılan WebUI kabuğu (tema, ölçek, yazı tipleri)
│   ├── cs-dropdown.js cs-dropdown.css                       # temalı custom-select
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # VDLU kendini güncelleme bileşeni
│   ├── lang/en.js + <code>.json    # 22 dilde dizeler
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [CI tarafından derlendi, 4 ABI]
└── vdlu/                       # pakete dahil VDLiveUpdate motoru (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # bu kılavuzlar (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 dil
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Çalışma zamanı durumu, güncellemeler boyunca korunması için modül dizininin dışında,
`/data/adb/vdinstaller/` içinde (config, günlükler, hazırlık) yaşar.

## Nereden başlamalı

- Motoru anlamak için `scripts/common.sh` ardından `scripts/worker.sh` dosyalarını okuyun.
- UI'yi anlamak için `webroot/index.html` ve `webroot/scripts.js` dosyalarını okuyun.
- Onu otomatikleştirmek için [AI-AGENTS](AI-AGENTS.md) (the `helper.sh` JSON sözleşmesi) bölümünü okuyun.
- Nasıl bir araya geldiğini görmek için [ARCHITECTURE](ARCHITECTURE.md) bölümünü okuyun.

## Belgeler

- [USER-GUIDE](USER-GUIDE.md), kurulum, modlar, seçenekler, sorun giderme.
- [ARCHITECTURE](ARCHITECTURE.md), WebUI, helper ve worker'ın nasıl bir araya geldiği.
- [BINARIES](BINARIES.md), paketlenmiş ikili dosyalar, köken ve denetim.
- [AI-AGENTS](AI-AGENTS.md), başlıksız JSON sözleşmesi.

<!-- doc-footer -->

---

> _Bu belgeler Claude (Anthropic) ile oluşturulmuş olup VD171 tarafından yürütülmektedir. Düzeltmeler ve iyileştirmeler memnuniyetle karşılanır, bkz. [CONTRIBUTING.md](CONTRIBUTING.md)._
