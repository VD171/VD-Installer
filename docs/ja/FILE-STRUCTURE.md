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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · 日本語 · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# ファイル構成

```
module/                         # フラッシュ可能なモジュールのルート (module.prop は zip の直下)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # フラッシュフック: ABI ごとのプルーニング、.sha256 ゲート、config のシード、再起動不要のアクティベーション
├── service.sh                  # 起動時: VDLU のフラッシュレス更新チェック (デタッチ、フィードがなければ何もしない)
├── uninstall.sh                # 一時的な状態のクリーンアップ (config は保持する)
├── update.json                 # アプリ内アップデーター用の version + zipUrl
├── META-INF/.../update-binary  # KernelSU/APatch/Magisk インストーラースタブ
├── .vd/sha256-gate.sh          # 同梱されたフラッシュ時の整合性ゲート (不一致なら中断する)
├── scripts/
│   ├── common.sh               # 共有ライブラリ: ABI/PATH、pm/dumpsys/fw ラッパー、JSON+jq、ABX xml_edit
│   ├── helper.sh               # WebUI の JSON コントラクト (verb、長い操作はデタッチ + opid)
│   └── worker.sh               # デタッチされたインストールエンジン (4 モード、ベリファイアのトグル、インストール元の偽装、セッション API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # 共有 WebUI シェル (テーマ、スケール、フォント)
│   ├── cs-dropdown.js cs-dropdown.css                       # テーマ対応の custom-select
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # VDLU セルフアップデートウィジェット
│   ├── lang/en.js + <code>.json    # 22 言語の文字列
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [CI によってビルド、4 ABI]
└── vdlu/                       # 同梱の VDLiveUpdate エンジン (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # これらのガイド (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 言語
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

ランタイム状態は、モジュールディレクトリの外にある `/data/adb/vdinstaller/`（config、ログ、staging）に
あるので、更新後も残ります。

## どこから始めるか

- エンジンを理解するには、`scripts/common.sh` を読んでから `scripts/worker.sh` を読みます。
- UI を理解するには、`webroot/index.html` と `webroot/scripts.js` を読みます。
- 自動化するには、[AI-AGENTS](AI-AGENTS.md)（`helper.sh` の JSON コントラクト）を読みます。
- どう組み合わさるかについては、[ARCHITECTURE](ARCHITECTURE.md) を読みます。

## ドキュメント

- [USER-GUIDE](USER-GUIDE.md)、インストール、モード、オプション、トラブルシューティング。
- [ARCHITECTURE](ARCHITECTURE.md)、WebUI、helper、worker がどう組み合わさるか。
- [BINARIES](BINARIES.md)、同梱バイナリ、来歴、監査。
- [AI-AGENTS](AI-AGENTS.md)、ヘッドレスの JSON コントラクト。

<!-- doc-footer -->

---

> _このドキュメントは Claude (Anthropic) で生成され、VD171 によって保守されています。修正や改善を歓迎します。[CONTRIBUTING.md](CONTRIBUTING.md) を参照してください。_
