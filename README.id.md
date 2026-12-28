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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · Bahasa Indonesia · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="module/webroot/assets/logo-wordmark.png" alt="VD Installer" width="320">
</p>

<p align="center">
  <a href="https://github.com/VD171/VD-Installer/releases/latest"><img src="https://img.shields.io/github/v/release/VD171/VD-Installer?label=release&color=0969da" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0--or--later-1a7f37" alt="License"></a>
  <a href="https://github.com/VD171/VD-Installer/releases"><img src="https://img.shields.io/github/downloads/VD171/VD-Installer/total?label=downloads&color=8250df" alt="Downloads"></a>
  <a href="https://github.com/VD171/VD-Installer/stargazers"><img src="https://img.shields.io/github/stars/VD171/VD-Installer?color=d29922" alt="Stars"></a>
</p>

<p align="center">
  <a href="https://github.com/VD171/VD-Installer/releases">Releases</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki">Wiki</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/USER-GUIDE">Panduan pengguna</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/AI-AGENTS">Agen AI</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/ARCHITECTURE">Arsitektur</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/FILE-STRUCTURE">Struktur berkas</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/BINARIES">Biner bawaan</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="https://xdaforums.com/t/VD-Installer.4809504/">XDA thread</a>
</p>

# VD Installer

> Pemasang sideload root tanpa hambatan: KernelSU / APatch / Magisk WebUI.

## Tangkapan layar

<p align="center">
  <img src="docs/screenshots/id/install-dark.png" width="24%" alt="Install"> <img src="docs/screenshots/id/options-dark.png" width="24%" alt="Options"> <img src="docs/screenshots/id/updates-dark.png" width="24%" alt="Updates"> <img src="docs/screenshots/id/about-dark.png" width="24%" alt="About">
</p>

## Mengapa

Memasang APK sideloaded di ponsel yang di-root lebih berisik daripada seharusnya: verifier paket Play
Protect dapat memunculkan `INSTALL_FAILED_VERIFICATION_FAILURE`, aplikasi split (`.xapk` / `.apkm` /
`.apks`) membutuhkan session API secara manual, dan aplikasi yang baru dipasang mengumumkan dirinya
sebagai "sideloaded" ke setiap aplikasi yang membaca sumber pemasangannya. VDInstaller melakukan semua
itu untuk Anda, sudah sebagai root, tanpa permintaan "beri izin su" dan tanpa terminal.

## Fitur

- **Setiap bentuk APK:** satu `.apk`, seluruh folder berisi APK mandiri (batch), arsip split terkelompok
  (`.xapk` / `.apkm` / `.apks` / `.zip`), atau folder berisi APK split lepas.
- **Tanpa tembok verifikasi:** sakelar 3 arah untuk verifier paket Play Protect: biarkan apa adanya
  (mati hanya selama pemasangan, lalu dipulihkan persis seperti semula), selalu aktif, atau selalu
  nonaktif.
- **Jujur soal Developer Verification:** pemasangan root sudah dikecualikan dari Developer Verification
  Android 2026, sakelar ini bersifat best-effort dan menyatakannya, bukan sakelar palsu.
- **Bukan "sideloaded":** secara opsional menampilkan sumber pemasangan sebagai Play Store, baik sebagai
  pemasang (saat pemasangan) maupun penginisiasi (melalui penyuntingan `packages.xml` yang sadar ABX).
- **Pasang sebagai aplikasi sistem:** secara opsional memuat (mount) sebuah aplikasi ke dalam overlay
  system atau priv-app systemless (dengan allowlist izin istimewa yang dihasilkan), alih-alih pemasangan pengguna biasa.
- **Perbaiki juga aplikasi yang sudah terpasang:** palsukan sumber pemasangan aplikasi yang sudah Anda
  miliki, atau pulihkan dari snapshot yang tersimpan.
- **Terlepas dan dapat dilanjutkan:** pemasangan berjalan sebagai proses root yang terlepas, menutup
  WebUI tidak pernah menghentikannya, dan antarmuka tersambung kembali melalui id operasi.
- **Keputusan Anda:** paket uji, berikan semua izin runtime, pengguna target, lewati blokir
  target SDK rendah: semuanya opsional.
- **Offline, mandiri, tanpa reboot:** modul WebUI dengan binernya ikut disertakan, dapat dipakai begitu
  di-flash.

## Agen AI

Proyek ini menyambut kontributor AI dan agen. Engine berbicara JSON melalui kontrak headless kecil
(`scripts/helper.sh <verb> <base64(JSON)>`), terdokumentasi di [docs/AI-AGENTS.md](docs/AI-AGENTS.md),
sehingga sebuah agen dapat menjalankan setiap tindakan yang bisa dilakukan WebUI, jangan melakukan
scraping pada WebUI. Patch dari AI dinilai dengan standar peninjauan yang sama dengan yang lain.

## Pemasangan

Flash zip di KernelSU, APatch atau Magisk lalu buka WebUI VDInstaller dari manajer root Anda. Pemasang
hanya menyimpan ABI perangkat Anda dan menjalankan gate integritas `.sha256` yang wajib (membatalkan jika
zip rusak atau terpotong). Android 8.0 (API 26) atau yang lebih baru.

## Keamanan

VDInstaller berjalan sebagai root dan memasang APK yang Anda pilih, mematikan verifier paket untuk sebuah
pemasangan menonaktifkan pemindaian malware, jadi pasang hanya APK yang Anda percaya. Ia tidak pernah
melemahkan keamanan perangkat secara diam-diam: secara default verifier dipulihkan ke keadaan sebelumnya
persis seperti semula, dan ia tidak pernah menyentuh konfigurasi HMA-OSS Anda. Laporkan masalah sesuai
[SECURITY.md](SECURITY.md).

## Build

Selalu release, tidak pernah debug. `.github/scripts/build_bin.sh` mengambil `jq` dari repositori apt
Termux (beserta closure pustaka bersamanya) dan konverter standalone `abx2xml` / `xml2abx`, untuk keempat
ABI, masing-masing dengan `PROVENANCE.json`. Workflow release merakit zip yang dapat di-flash, menulis
pendamping `.sha256`, mengisi `update.json` dan mempublikasikan sebagai `github-actions[bot]`.

## Pembaruan inkremental (VDLU)

VD Installer menyertakan mesin **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate) (VDLU)** (tertanam di `module/vdlu/`): modul memperbarui dirinya sendiri dengan hanya
mengambil berkas yang berubah (blob yang dialamatkan berdasarkan konten + sebuah `manifest.json` bertanda
tangan), alih-alih mengunduh ulang seluruh `.zip`. Profil **Hardened**: tanda tangan ed25519 wajib dan
penurunan versi diblokir, `.zip` lengkap tetap valid sebagai cadangan.

- **Hanya LIVE** (tanpa boot ulang): pembaruan diterapkan pada boot berikutnya melalui `service.sh`, di latar belakang, tanpa efek apa pun ketika tidak ada feed yang dapat dijangkau.
- **Status** di `/data/adb/vdinstaller/vdlu/`, di luar modul, sehingga bertahan dari flash ulang.
- **WebUI:** panel **Pembaruan** dengan toast progres dan tombol batal, pembaruan otomatis aktif secara bawaan dan dapat dimatikan di sana.

## Dokumentasi

Panduan berada di [docs/](docs/) dan dicerminkan ke wiki GitHub. Lihat
[docs/AI-AGENTS.md](docs/AI-AGENTS.md) untuk kontrak headless.

## Lihat juga

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: pemalsuan sidik jari perangkat global, seluruh perangkat dengan cakupan per-aplikasi dan sebuah WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: pencadangan dan pemulihan penuh aplikasi dan data sebagai root, dikendalikan sepenuhnya dari sebuah WebUI.
- **[VDdropbear](https://github.com/VD171/VD-dropbear)**: sebuah daemon SSH ber-root mandiri (Dropbear).
- **[VDGoogle](https://github.com/VD171/VD-Google)**: layanan Google Anda (RCS, Wallet, atestasi Play Integrity), dibaca di perangkat melalui root.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: debugger metode perangkat yang membaca setiap item melalui semua metode yang bisa membacanya lalu membandingkannya secara berdampingan.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: mesin pembaruan mandiri inkremental tanpa flash yang disematkan ke dalam modul KernelSU, APatch, dan Magisk.
- **[VDModules](https://github.com/VD171/VD-Modules)**: rumah dan katalog ekosistem Android VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: kumpulan data sidik jari `build.prop` Pixel (fork dari [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: gunakan Telegram sebagai penyimpanan objek dari sebuah Go CLI mungil.

## Kontak

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **XDA thread:** https://xdaforums.com/t/VD-Installer.4809504/
- **GitHub:** @VD171 https://github.com/VD171

## Lisensi

VDInstaller dilisensikan di bawah GNU AGPL-3.0-or-later. Lihat [LICENSE](LICENSE). NETWORK COPYLEFT:
jalankan versi yang dimodifikasi, bahkan sebagai layanan, dan Anda harus menyediakan sumbernya.

## Merek Dagang

Android, KernelSU, APatch, Magisk, Google Play dan Play Protect adalah milik pemiliknya masing-masing.
Proyek ini independen dan tidak berafiliasi dengan atau didukung oleh mereka.

## Tag

`android` `root` `kernelsu` `magisk` `apatch` `webui` `apk-installer` `sideload` `split-apk` `xapk` `vdinstaller`

---

📣 **Gabung ke channel untuk pembaruan:** @Priv8_VD https://t.me/Priv8_VD
