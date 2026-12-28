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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · Čeština · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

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
  <a href="https://github.com/VD171/VD-Installer/wiki/USER-GUIDE">Uživatelská příručka</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/AI-AGENTS">AI agenti</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/ARCHITECTURE">Architektura</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/FILE-STRUCTURE">Struktura souborů</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/BINARIES">Binárky</a> ·
  <a href="CHANGELOG.md">Seznam změn</a> ·
  <a href="https://xdaforums.com/t/VD-Installer.4809504/">XDA thread</a>
</p>

# VD Installer

> Bezproblémový root instalátor pro sideload: KernelSU / APatch / Magisk WebUI.

## Snímky obrazovky

<p align="center">
  <img src="docs/screenshots/cs/install-dark.png" width="24%" alt="Install"> <img src="docs/screenshots/cs/options-dark.png" width="24%" alt="Options"> <img src="docs/screenshots/cs/updates-dark.png" width="24%" alt="Updates"> <img src="docs/screenshots/cs/about-dark.png" width="24%" alt="About">
</p>

## Proč

Instalace APK ze sideloadu na rootnutém telefonu je otravnější, než by měla být: ověřovač balíčků
Play Protect může vyhodit `INSTALL_FAILED_VERIFICATION_FAILURE`, rozdělené aplikace
(`.xapk` / `.apkm` / `.apks`) vyžadují ruční použití session API a čerstvě nainstalovaná aplikace se
každé aplikaci, která čte zdroj její instalace, hlásí jako "ze sideloadu". VDInstaller to všechno
udělá za tebe, už jako root, bez výzvy "udělit su" a bez terminálu.

## Funkce

- **Každá podoba APK:** jedno `.apk`, celá složka nezávislých APK (dávka), seskupený rozdělený archiv
  (`.xapk` / `.apkm` / `.apks` / `.zip`) nebo složka s volnými rozdělenými APK.
- **Žádná zeď ověřování:** trojpolohový přepínač pro ověřovač balíčků Play Protect: ponechat tak, jak
  byl (vypnutý jen během instalace, přesně obnovený), vždy zapnutý nebo vždy vypnutý.
- **Upřímnost ohledně Developer Verification:** root instalace je už z Androidí Developer
  Verification 2026 vyňatá, přepínač se o to snaží, jak nejlépe umí, a také to říká, nikdy to není
  falešné tlačítko.
- **Ne "ze sideloadu":** volitelně vydává zdroj instalace za Play Store, jak instalátor (v okamžiku
  instalace), tak iniciátora (přes úpravu `packages.xml` s ohledem na ABX).
- **Instalace jako systémová aplikace:** volitelně připojí aplikaci do systemless system nebo priv-app
  overlay (s vygenerovaným allowlistem privilegovaných oprávnění) namísto běžné uživatelské instalace.
- **Oprava i už nainstalované aplikace:** podvrhne zdroj instalace aplikace, kterou už máš, nebo ho obnoví z uloženého snímku.
- **Odpojené a obnovitelné:** instalace běží jako odpojený root proces, zavření WebUI je nikdy
  nepřeruší a UI se znovu připojí podle ID operace.
- **Tvoje volba:** testovací balíčky, udělení všech runtime oprávnění, cílový uživatel,
  obejití blokace nízkého cílového SDK: vše volitelné.
- **Offline, soběstačný, bez restartu:** WebUI modul s přibalenými binárkami, použitelný ve chvíli,
  kdy je naflashován.

## AI agenti

Tento projekt vítá přispěvatele z řad AI a agentů. Engine mluví JSONem přes malou bezhlavou smlouvu
(`scripts/helper.sh <verb> <base64(JSON)>`), zdokumentovanou v
[docs/AI-AGENTS.md](docs/AI-AGENTS.md), takže agent dokáže řídit každou akci, kterou zvládne WebUI, WebUI prosím nescrapujte. Patche od AI podléhají stejné laťce recenze jako kterékoli jiné.

## Instalace

Naflashuj zip v KernelSU, APatch nebo Magisku a otevři VDInstaller WebUI ze svého root manažeru.
Instalátor ponechá jen ABI tvého zařízení a spustí povinnou kontrolu integrity `.sha256` (přeruší se
při poškozeném nebo zkráceném zipu). Android 8.0 (API 26) nebo novější.

## Bezpečnost

VDInstaller běží jako root a instaluje APK, která zvolíš, vypnutí ověřovače balíčků pro instalaci
deaktivuje sken malwaru, takže instaluj jen APK, kterým důvěřuješ. Nikdy neoslabuje zabezpečení
zařízení potichu: ověřovač se ve výchozím nastavení obnoví do přesně předchozího stavu a tvého nastavení
HMA-OSS se nikdy nedotkne. Problémy hlas podle [SECURITY.md](SECURITY.md).

## Sestavení

Vždy release, nikdy debug. `.github/scripts/build_bin.sh` stáhne `jq` z apt repozitáře Termuxu (s jeho
uzávěrem sdílených knihoven) a samostatné konvertory `abx2xml` / `xml2abx`, pro všechny čtyři ABI,
každý s `PROVENANCE.json`. Release workflow sestaví flashovatelné zipy, zapíše společníky `.sha256`,
vyplní `update.json` a publikuje jako `github-actions[bot]`.

## Přírůstkové aktualizace (VDLU)

VD Installer obsahuje **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate) (VDLU)** engine (vestavěný v `module/vdlu/`): modul se aktualizuje tak, že stahuje jen
soubory, které se změnily (obsahově adresované bloby + podepsaný `manifest.json`), místo opětovného stažení
celého `.zip`. Profil **Hardened**: podpis ed25519 je povinný a downgrady jsou blokovány, úplný `.zip`
zůstává platný jako záloha.

- **Pouze LIVE** (bez restartu): aktualizace se použijí při příštím startu přes `service.sh`, na pozadí, bez efektu, když není dostupný žádný feed.
- **Stav** v `/data/adb/vdinstaller/vdlu/`, mimo modul, takže přežije přeflashování.
- **WebUI:** panel **Aktualizace** s toastem průběhu a zrušením, automatická aktualizace je ve výchozím stavu zapnutá a dá se tam vypnout.

## Dokumentace

Návody jsou v [docs/](docs/) a zrcadlí se do GitHub wiki. Pro bezhlavou smlouvu viz
[docs/AI-AGENTS.md](docs/AI-AGENTS.md).

## Viz také

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: globální falšování otisku zařízení, pro celé zařízení s rozsahem pro jednotlivé aplikace a s WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: úplné zálohování a obnovení aplikací a dat pomocí root, ovládané výhradně z WebUI.
- **[VDdropbear](https://github.com/VD171/VD-dropbear)**: samostatný rootovaný SSH démon (Dropbear).
- **[VDGoogle](https://github.com/VD171/VD-Google)**: vaše služby Google (RCS, Wallet, atestace Play Integrity), čtené v zařízení přes root.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: ladicí nástroj metod zařízení, který čte každou položku všemi metodami, jež ji umí přečíst, a porovnává je vedle sebe.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: přírůstkový engine pro samoaktualizaci bez flashování, vložený do modulů KernelSU, APatch a Magisk.
- **[VDModules](https://github.com/VD171/VD-Modules)**: domov a katalog ekosystému Androidu od VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: datová sada otisků `build.prop` z Pixelu (fork od [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: použijte Telegram jako úložiště objektů z drobného Go CLI.

## Kontakty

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

## Licence

VDInstaller je licencován pod GNU AGPL-3.0-or-later. Viz [LICENSE](LICENSE). NETWORK COPYLEFT:
provozuješ-li upravenou verzi, i jako službu, musíš nabídnout její zdrojový kód.

## Ochranné známky

Android, KernelSU, APatch, Magisk, Google Play a Play Protect patří svým příslušným vlastníkům. Tento
projekt je nezávislý a není s nimi spojen ani jimi podporován.

## Tagy

`android` `root` `kernelsu` `magisk` `apatch` `webui` `apk-installer` `sideload` `split-apk` `xapk` `vdinstaller`

---

📣 **Připojte se ke kanálu pro aktualizace:** @Priv8_VD https://t.me/Priv8_VD
