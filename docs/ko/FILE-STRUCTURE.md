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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · 한국어 · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# 파일 구조

```
module/                         # 플래시 가능한 모듈 루트 (zip 최상단의 module.prop)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # 플래시 훅: ABI별 정리, .sha256 게이트, config 시드, 재부팅 없는 활성화
├── service.sh                  # 부팅 시: VDLU 플래시리스 업데이트 확인 (분리됨, 피드가 없으면 아무 작업도 하지 않음)
├── uninstall.sh                # 일시적 상태 정리 (config는 유지)
├── update.json                 # 인앱 업데이터용 버전 + zipUrl
├── META-INF/.../update-binary  # KernelSU/APatch/Magisk 설치 프로그램 스텁
├── .vd/sha256-gate.sh          # 내장된 플래시 시점 무결성 게이트 (불일치 시 중단)
├── scripts/
│   ├── common.sh               # 공유 라이브러리: ABI/PATH, pm/dumpsys/fw 래퍼, JSON+jq, ABX xml_edit
│   ├── helper.sh               # WebUI JSON 계약 (verb, 긴 작업은 분리 + opid)
│   └── worker.sh               # 분리된 설치 엔진 (4가지 모드, verifier 토글, 설치 출처 스푸핑, 세션 API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # 공유 WebUI 셸 (테마, 배율, 글꼴)
│   ├── cs-dropdown.js cs-dropdown.css                       # 테마가 적용된 custom-select
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # VDLU 자체 업데이트 위젯
│   ├── lang/en.js + <code>.json    # 22개 언어 문자열
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [CI가 빌드, ABI 4개]
└── vdlu/                       # 내장된 VDLiveUpdate 엔진 (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # 이 가이드들 (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22개 언어
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

런타임 상태는 모듈 디렉터리 밖에 있는 `/data/adb/vdinstaller/`(config, 로그, staging)에 있으므로
업데이트 후에도 유지됩니다.

## 어디서 시작할까

- 엔진을 이해하려면 `scripts/common.sh` 를 읽은 다음 `scripts/worker.sh` 를 읽으세요.
- UI를 이해하려면 `webroot/index.html` 과 `webroot/scripts.js` 를 읽으세요.
- 자동화하려면 [AI-AGENTS](AI-AGENTS.md)(`helper.sh` JSON 계약)를 읽으세요.
- 어떻게 맞물리는지는 [ARCHITECTURE](ARCHITECTURE.md) 를 읽으세요.

## 문서

- [USER-GUIDE](USER-GUIDE.md), 설치, 모드, 옵션, 문제 해결.
- [ARCHITECTURE](ARCHITECTURE.md), WebUI, helper, worker가 어떻게 맞물리는가.
- [BINARIES](BINARIES.md), 번들 바이너리, 출처, 감사.
- [AI-AGENTS](AI-AGENTS.md), 헤드리스 JSON 계약.

<!-- doc-footer -->

---

> _이 문서는 Claude (Anthropic)로 생성되었으며 VD171이 유지 관리합니다. 수정 및 개선을 환영합니다. [CONTRIBUTING.md](CONTRIBUTING.md)를 참조하세요._
