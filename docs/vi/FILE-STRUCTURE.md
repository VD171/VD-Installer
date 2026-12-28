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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · [Português](../pt/FILE-STRUCTURE.md) · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · Tiếng Việt · [中文](../zh/FILE-STRUCTURE.md)

---

# Cấu trúc tập tin

```
module/                         # gốc mô-đun có thể flash (module.prop ở thư mục gốc của zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # hook flash: cắt tỉa theo ABI, kiểm tra .sha256, khởi tạo config, kích hoạt không cần khởi động lại
├── service.sh                  # khởi động: kiểm tra cập nhật không flash của VDLU (tách rời, không làm gì khi không có feed)
├── uninstall.sh                # dọn dẹp trạng thái tạm thời (giữ config)
├── update.json                 # phiên bản + zipUrl cho trình cập nhật trong ứng dụng
├── META-INF/.../update-binary  # stub trình cài đặt KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # cổng kiểm tra toàn vẹn đi kèm, chạy khi flash (hủy khi không khớp)
├── scripts/
│   ├── common.sh               # thư viện dùng chung: ABI/PATH, wrapper pm/dumpsys/fw, JSON+jq, ABX xml_edit
│   ├── helper.sh               # hợp đồng JSON của WebUI (các verb, tác vụ dài tách rời + opid)
│   └── worker.sh               # engine cài đặt tách rời (4 chế độ, công tắc trình xác minh, giả mạo nguồn cài đặt, session API)
├── webroot/                    # WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell WebUI dùng chung (giao diện, tỷ lệ, phông chữ)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select theo giao diện
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # widget tự cập nhật VDLU
│   ├── lang/en.js + <code>.json    # chuỗi 22 ngôn ngữ
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [do CI build, 4 ABI]
└── vdlu/                       # engine VDLiveUpdate đi kèm (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # các hướng dẫn này (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 ngôn ngữ
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

Trạng thái lúc chạy nằm trong `/data/adb/vdinstaller/` (cấu hình, nhật ký, khu vực tạm), bên ngoài thư
mục mô-đun, nên nó tồn tại qua các lần cập nhật.

## Bắt đầu từ đâu

- Để hiểu engine, hãy đọc `scripts/common.sh` rồi `scripts/worker.sh`.
- Để hiểu giao diện, hãy đọc `webroot/index.html` và `webroot/scripts.js`.
- Để tự động hóa nó, hãy đọc [AI-AGENTS](AI-AGENTS.md) (hợp đồng JSON của `helper.sh`).
- Để biết các phần khớp nhau thế nào, hãy đọc [ARCHITECTURE](ARCHITECTURE.md).

## Tài liệu

- [USER-GUIDE](USER-GUIDE.md), cài đặt, các chế độ, tùy chọn, khắc phục sự cố.
- [ARCHITECTURE](ARCHITECTURE.md), WebUI, helper và worker khớp nhau thế nào.
- [BINARIES](BINARIES.md), các tệp nhị phân đi kèm, nguồn gốc và kiểm toán.
- [AI-AGENTS](AI-AGENTS.md), hợp đồng JSON không giao diện.

<!-- doc-footer -->

---

> _Tài liệu này được tạo bằng Claude (Anthropic) và được duy trì bởi VD171. Chúng tôi hoan nghênh các chỉnh sửa và cải tiến, xem [CONTRIBUTING.md](CONTRIBUTING.md)._
