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

> **Languages:** [English](../USER-GUIDE.md) · [العربية](../ar/USER-GUIDE.md) · Čeština · [Deutsch](../de/USER-GUIDE.md) · [Español](../es/USER-GUIDE.md) · [فارسی](../fa/USER-GUIDE.md) · [Français](../fr/USER-GUIDE.md) · [हिन्दी](../hi/USER-GUIDE.md) · [Bahasa Indonesia](../id/USER-GUIDE.md) · [Italiano](../it/USER-GUIDE.md) · [日本語](../ja/USER-GUIDE.md) · [한국어](../ko/USER-GUIDE.md) · [Nederlands](../nl/USER-GUIDE.md) · [Polski](../pl/USER-GUIDE.md) · [Português](../pt/USER-GUIDE.md) · [Русский](../ru/USER-GUIDE.md) · [Svenska](../sv/USER-GUIDE.md) · [ไทย](../th/USER-GUIDE.md) · [Türkçe](../tr/USER-GUIDE.md) · [Українська](../uk/USER-GUIDE.md) · [Tiếng Việt](../vi/USER-GUIDE.md) · [中文](../zh/USER-GUIDE.md)

---

# Uživatelská příručka VDInstaller

## Obsah

1. [Co je VDInstaller](#1-co-je-vdinstaller)
2. [Požadavky](#2-požadavky)
3. [Instalace a první spuštění](#3-instalace-a-první-spuštění)
4. [Prohlídka WebUI](#4-prohlídka-webui)
5. [Instalace APK](#5-instalace-apk)
6. [Možnosti](#6-možnosti)
7. [Ovládání VDInstaller z AI asistenta](#7-ovládání-vdinstaller-z-ai-asistenta)
8. [Řešení problémů a FAQ](#8-řešení-problémů-a-faq)

## 1. Co je VDInstaller

VDInstaller je **WebUI modul** pro KernelSU / APatch / Magisk, který instaluje sideloadované APK jako root
bez tření: žádná výzva "grant su", žádný terminál a žádný boj s verifikátorem Play Protect. Zvládá
jednotlivé APK, celou složku najednou i rozdělené aplikace (`.xapk` / `.apkm` / `.apks` / `.zip` nebo
volné soubory splitů) a dokáže prezentovat zdroj instalace jako Play Store, aby aplikace nevypadala
sideloadovaně.

## 2. Požadavky

- Android 8.0 nebo novější (API 26+).
- Root řešení s podporou WebUI: **KernelSU**, **APatch** nebo **Magisk**.

## 3. Instalace a první spuštění

1. Stáhněte nejnovější `VD-Installer-vX.XX-universal.zip` ze stránky
   [Releases](https://github.com/VD171/VD-Installer/releases).
2. Flashněte jej jako modul ve svém root manageru (*Moduly -> Instalovat z úložiště*).
3. VDInstaller se aktivuje **bez restartu**, je soběstačný (WebUI + přibalené binárky), takže není co
   mountovat.
4. Otevřete WebUI **VDInstaller** ze seznamu modulů svého root manageru.

Při flashnutí si instalátor ponechá pouze ABI vašeho zařízení a provede povinnou kontrolu integrity
`.sha256`, která **přeruší** proces, pokud je zip poškozený nebo zkrácený. Nastavení žije v
`/data/adb/vdinstaller` a přežívá aktualizace.

## 4. Prohlídka WebUI

Čtyři záložky:

- **Instalovat**, vyberte režim, zvolte APK nebo složku, nainstalujte, sledujte živý průběh.
- **Možnosti**, zdroj instalace, přepínač verifikátoru Play Protect, instalační příznaky a ovládací prvky vzhledu (motiv a měřítko rozhraní). Vše se ukládá
  automaticky.
- **Aktualizace**, vyhledejte a nainstalujte aktualizace samotného modulu, s bannerem, když čeká restart.
- **O aplikaci**, verze, co to dělá, požadavky, odkazy a licence.

## 5. Instalace APK

Režim vybíráte na záložce **Instalovat**, VDInstaller nikdy nehádá.

| Režim | Zadáte | Co se stane |
|---|---|---|
| **Jedno APK** | soubor `.apk` | jedna instalační relace, jedna aplikace. |
| **Složka s APK** (dávka) | složka nezávislých souborů `.apk` | každé APK se instaluje samostatně, jedno po druhém, částečná dávka nahlásí, které selhaly a proč. |
| **Rozdělený archiv** | `.xapk` / `.apkm` / `.apks` / `.zip` | rozbalí se, poté se `base.apk` + splity nainstalují jako jedna aplikace v jedné relaci (XAPK OBB se umístí také, je-li přítomno). |
| **Složka se splity** | složka s volnými soubory splitů `.apk` jedné aplikace | splity se nainstalují jako jedna aplikace v jedné relaci. |

"Split" aplikace je jedno APK rozdělené na základ plus konfigurační APK pro jednotlivé hustoty / ABI /
jazyky, musí se nainstalovat **společně** v jedné relaci, což za vás režimy Split dělají.

### 5.1 Dialog Procházet

**Procházet** otevře výběr souborů, který na dané cestě zobrazuje složky a instalovatelné soubory:

- Klepnutím na **složku** do ní vejdete, **Nahoru** jde do nadřazené složky.
- V souborovém režimu (Jedno APK / Rozdělený archiv) klepnutím na **soubor** jej vyberete.
- Ve složkovém režimu (Složka s APK / Složka se splity) přejděte do složky a klepněte na **Použít tuto složku**.

### 5.2 Průběh, zrušení, pokračování

Instalace běží jako **oddělený root proces**. Karta průběhu zobrazuje fázi, **Zrušit** ji zastaví. Pokud
WebUI uprostřed instalace zavřete, instalace běží dál a rozhraní se po opětovném otevření znovu připojí
podle ID operace.

## 6. Možnosti

Vše zde se ukládá automaticky a platí pro příští instalaci.

### 6.1 Zdroj instalace

Čerstvě sideloadovaná aplikace oznamuje každé aplikaci, která ji čte (a atestaci), že byla sideloadovaná.
VDInstaller může místo toho prezentovat zdroj jako Play Store.

- **Zobrazit Play Store jako instalátor** (ve výchozím stavu zapnuto), nastaví `installerPackageName`
  přes `pm install-create -i com.android.vending`. Platí okamžitě.
- **Zfalšovat i iniciátora** (ve výchozím stavu zapnuto), nastaví `installInitiator` a
  `packageSource` úpravou `/data/system/packages.xml`. Toto je **ABX-aware** (dekódovat -> upravit ->
  znovu zakódovat, se zálohou přesně po bajtech a atomickou výměnou) a platí **po příštím restartu**,
  protože správce balíčků `packages.xml` kešuje.
- **Zfalšovat zdroj nainstalované aplikace**, aby aplikace, která už je nainstalovaná,
  vypadala jako nainstalovaná z Play, nejen v okamžiku instalace. Vyberte aplikaci, potvrďte a přepíše
  instalátora a iniciátora v `packages.xml` stejným ABX-aware způsobem, což platí **po příštím
  restartu**. Instalátor z obchodu je u systémové aplikace odmítnut, protože by to bylo prozrazení.
- **Obnovit původní zdroj instalace**, projděte historii záloh a obnovte zvolený bod. Aktuální
  `packages.xml` se nejprve uloží jako snímek, takže každá změna je vratná. Platí po příštím restartu.

### 6.2 Verifikátor balíčků Play Protect

Sideloadovaná instalace může být odmítnuta s `INSTALL_FAILED_VERIFICATION_FAILURE` verifikátorem balíčků
Play Protect. Třístavový přepínač:

- **Ponechat tak, jak byl** (výchozí), vypnuto jen pro instalaci, poté obnoveno do **přesného**
  předchozího stavu (znovu smazáno, pokud nebyla žádná explicitní hodnota, protože `0`/`1` tam, kde žádná
  nebyla, je sama o sobě prozrazením na stealth zařízení).
- **Vždy zapnutý**, vynutit zapnuto a ponechat.
- **Vždy vypnutý**, vynutit vypnuto a ponechat. WebUI varuje: ponechat to vypnuté je stealth prozrazení a
  vypíná kontrolu malwaru pro každou instalaci.

Pokud předchozí spuštění nebo jiný nástroj zanechal pozůstalé nastavení verifikátoru, zobrazení ho
označí a nabídne jedním klepnutím **Obnovit výchozí**. Je to vaše volba a nikdy není automatická.

### 6.3 Ověření vývojáře (Developer Verification)

Developer Verification Androidu z roku 2026 blokuje instalaci aplikací od neregistrovaných vývojářů na
certifikovaných zařízeních, ale je vynucována **samostatnou službou**, nikoli Play Protect, a **root
instalace je z ní již vyňata** (stejné vynětí, které dostávají instalace přes ADB). VDInstaller instaluje
vaše APK bez ohledu na to, takže tento přepínač je **best-effort a čestný**: skutečné nastavení použije jen tehdy, pokud nějaké existuje, a nikdy nepředstírá přepnutí přepínače, který nic nedělá. Nabízí stejnou
třístavovou volbu jako verifikátor výše (Ponechat tak, jak byl / Vždy zapnutý / Vždy vypnutý). Tam,
kde žádné skutečné nastavení neexistuje, je volba bez účinku a WebUI to říká.

### 6.4 Instalační příznaky

| Příznak | Účinek |
|---|---|
| **Udělit všechna runtime oprávnění** | udělit každé runtime oprávnění při instalaci (`-g`). |
| **Povolit testovací balíčky** | nainstalovat balíčky označené jako pouze testovací (`-t`). |
| **Obejít blokaci nízkého cílového SDK** | nainstalovat aplikace s velmi starým `targetSdk`. |
| **Cílový uživatel** | ID uživatele Androidu, pro kterého se instaluje (výchozí `0`). |

### 6.5 Zůstat skrytý

Pro stealth zvažte skrytí svého root manageru a citlivých aplikací pomocí HMA-OSS. VDInstaller **nikdy
nesahá na vaše nastavení HMA-OSS**, nápověda je jen připomínka, změnu provedete sami v HMA-OSS.

### 6.6 Systémové aplikace

VDInstaller dokáže namountovat nainstalovanou aplikaci jako **systémovou aplikaci**, aniž by se kdy
dotkl `/system`. Zkopíruje aplikaci do systemless overlay modulu v `/data/adb/modules`, označí ji
správným SELinux kontextem a volitelně ji označí jako **privilegovanou** (`priv-app`) s vygenerovaným
seznamem povolených `privapp-permissions`. Její zdroj instalace se vyčistí na vzor systémové aplikace
(prázdný instalátor a iniciátor), takže nevypadá nainstalovaně z obchodu, což se použije po příštím
restartu. Mount je systemless a vratný: aktivuje se na manageru, který to podporuje, nebo po příštím
restartu, a lze jej odpojit.

Akce **Ověřit připojení** audituje každý mount, potvrzuje SELinux kontext, že zdroj instalace chybí pro všechny
uživatele a že privilegovaná aplikace nese svůj seznam povolených, takže vidíte, že každá namountovaná
aplikace zůstává v rámci vzoru systémové aplikace.

### 6.7 Vzhled

Vyber **Motiv**: řídit se systémem, nebo vynutit tmavý či světlý. Posuvník **Měřítko rozhraní** mění
velikost celé WebUI, od 85% do 120%, takže ji podle chuti zhustíš nebo zvětšíš. Obě volby se ukládají na
zařízení a použijí se okamžitě, bez nutnosti restartu.

## 7. Ovládání VDInstaller z AI asistenta

Engine mluví malou JSON smlouvou přes `scripts/helper.sh`, takže agent může ovládat každou akci, kterou
umí WebUI. Viz [AI-AGENTS](AI-AGENTS.md). Řiďte smlouvu, nescrapujte WebUI.

## 8. Řešení problémů a FAQ

**Dostávám `INSTALL_FAILED_VERIFICATION_FAILURE`.** To je verifikátor balíčků Play Protect. S přepínačem
verifikátoru ponechaným na **Ponechat tak, jak byl** (výchozí) jej VDInstaller pro instalaci vypne a
obnoví, takže se to nestane.

**Zapnul jsem zdroj Play Store, ale aplikace stále vypadá sideloadovaně.** Část instalátoru platí
okamžitě, část iniciátora (`packages.xml`) platí **po příštím restartu**.

**Obchází to Developer Verification od Googlu?** Nemusí, root instalace je vyňata (viz 6.3). Není pro to
žádný falešný přepínač.

**Vyžaduje to restart?** Ne, kromě volitelného podvrhu iniciátora.

**Odstraní odinstalace VDInstaller aplikace, které jsem nainstaloval?** Ne, to jsou skutečné instalace
vlastněné systémem, odstranění modulu pouze uklidí vlastní stav VDInstaller.

**Je to bezpečné?** Instaluje APK, která zvolíte, a s vypnutým verifikátorem přeskakuje kontrolu malwaru, instalujte jen APK, kterým důvěřujete. Nikdy nic tiše neoslabuje.

<!-- doc-footer -->

---

> _Tato dokumentace byla vytvořena pomocí Claude (Anthropic) a spravuje ji VD171. Opravy a vylepšení jsou vítány, viz [CONTRIBUTING.md](CONTRIBUTING.md)._
