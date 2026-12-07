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

# Third-Party Notices

VDInstaller is distributed under the GNU AGPL-3.0-or-later. It also bundles and
distributes third-party software, acknowledged below with its author, license,
and source. Each component remains under its own license.

## jq

VDInstaller bundles `jq` (and its shared-library closure), built from the official
Termux package repository, so the engine can parse arguments and build JSON replies.

- **Project:** jq
- **License:** MIT
- **Source:** https://jqlang.github.io/jq/ (bundled from https://packages.termux.dev/apt)

## Oniguruma (libonig)

jq links against Oniguruma for its regular-expression engine; VDInstaller bundles
the `libonig.so` closure built from the official Termux package repository.

- **Project:** Oniguruma
- **License:** BSD-2-Clause
- **Source:** https://github.com/kkos/oniguruma (bundled from https://packages.termux.dev/apt)

## Android binary XML converter (abx2xml / xml2abx)

VDInstaller bundles the standalone `abx2xml` / `xml2abx` binaries as a fallback for
decoding and encoding Android binary XML (ABX), used by the `packages.xml`
install-source spoof where the device lacks `/system/bin/abx2xml`.

- **Project:** android-xml-converter
- **Author:** rhythmcache
- **Source:** https://github.com/rhythmcache/android-xml-converter

## ed25519-mini (VDLU update verifier)

The vendored VDLU flashless-update engine bundles the `ed25519-mini` signature
verifier, from the canonical VDLiveUpdate engine, to check ed25519 signatures on
updates without OpenSSL.

- **Project:** VDLiveUpdate
- **Author:** VD171
- **Source:** https://github.com/VD171/VDLiveUpdate

Each bundled binary is listed with its version and provenance in
[docs/BINARIES.md](docs/BINARIES.md), and every `bin/<abi>/` carries a `PROVENANCE.json`.
