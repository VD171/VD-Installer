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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · हिन्दी · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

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
  <a href="https://github.com/VD171/VD-Installer/wiki/USER-GUIDE">उपयोक्ता मार्गदर्शिका</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/AI-AGENTS">एआई एजेंट</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/ARCHITECTURE">आर्किटेक्चर</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/FILE-STRUCTURE">फ़ाइल संरचना</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/BINARIES">बाइनरी</a> ·
  <a href="CHANGELOG.md">बदलाव सूची</a> ·
  <a href="https://xdaforums.com/t/VD-Installer.4809504/">XDA thread</a>
</p>

# VD Installer

> बिना झंझट के रूट साइडलोड इंस्टॉलर: KernelSU / APatch / Magisk WebUI।

## स्क्रीनशॉट

<p align="center">
  <img src="docs/screenshots/hi/install-dark.png" width="24%" alt="Install"> <img src="docs/screenshots/hi/options-dark.png" width="24%" alt="Options"> <img src="docs/screenshots/hi/updates-dark.png" width="24%" alt="Updates"> <img src="docs/screenshots/hi/about-dark.png" width="24%" alt="About">
</p>

## क्यों

रूट किए हुए फ़ोन पर साइडलोडेड APK इंस्टॉल करना जितना होना चाहिए उससे ज़्यादा झंझट भरा है: Play Protect का
पैकेज वेरिफ़ायर `INSTALL_FAILED_VERIFICATION_FAILURE` फेंक सकता है, स्प्लिट ऐप्स (`.xapk` / `.apkm` /
`.apks`) को हाथ से session API की ज़रूरत होती है, और अभी-अभी इंस्टॉल हुआ ऐप अपने आप को हर उस ऐप के सामने
"sideloaded" घोषित करता है जो उसका इंस्टॉल स्रोत पढ़ता है। VDInstaller यह सब आपके लिए करता है, पहले से ही
रूट के रूप में, बिना किसी "su दें" प्रॉम्प्ट और बिना टर्मिनल के।

## विशेषताएँ

- **APK के हर रूप:** एक अकेला `.apk`, स्वतंत्र APK का पूरा फ़ोल्डर (batch), एक समूहित स्प्लिट आर्काइव
  (`.xapk` / `.apkm` / `.apks` / `.zip`), या अलग-अलग स्प्लिट APK का फ़ोल्डर।
- **कोई वेरिफ़िकेशन दीवार नहीं:** Play Protect पैकेज वेरिफ़ायर के लिए 3-तरफ़ा टॉगल: जैसा था वैसा रखें
  (केवल इंस्टॉल के दौरान बंद, फिर ठीक वैसे ही बहाल), हमेशा चालू, या हमेशा बंद।
- **Developer Verification के बारे में ईमानदार:** एक रूट इंस्टॉल Android की 2026 Developer Verification से
  पहले से ही मुक्त है, यह टॉगल best-effort है और ऐसा कहता भी है, कभी नकली स्विच नहीं।
- **"sideloaded" नहीं:** वैकल्पिक रूप से इंस्टॉल स्रोत को Play Store के रूप में दिखाता है, इंस्टॉलर के रूप
  में भी (इंस्टॉल के समय) और इनिशिएटर के रूप में भी (ABX-सचेत `packages.xml` संपादन के ज़रिए)।
- **सिस्टम ऐप के रूप में इंस्टॉल करें:** वैकल्पिक रूप से किसी ऐप को सामान्य उपयोगकर्ता इंस्टॉल के बजाय एक systemless
  system या priv-app overlay में माउंट करता है (एक जनरेट की गई विशेषाधिकार-प्राप्त अनुमति allowlist के साथ)।
- **पहले से इंस्टॉल ऐप को भी ठीक करें:** जो ऐप आपके पास पहले से है उसके इंस्टॉल स्रोत को स्पूफ़ करता है, या
  उसे सहेजे गए स्नैपशॉट से पुनर्स्थापित करता है।
- **अलग और फिर से शुरू करने योग्य:** इंस्टॉल एक अलग रूट प्रक्रिया के रूप में चलते हैं, WebUI बंद करने से वे
  कभी बाधित नहीं होते, और UI ऑपरेशन id के ज़रिए फिर से जुड़ जाता है।
- **आपकी मर्ज़ी:** टेस्ट पैकेज, सभी रनटाइम अनुमतियाँ देना, टारगेट उपयोगकर्ता, कम-टारगेट-SDK
  ब्लॉक को बायपास करना: सब वैकल्पिक।
- **ऑफ़लाइन, आत्मनिर्भर, रीबूट-मुक्त:** अपने बाइनरी के साथ बंडल किया गया एक WebUI मॉड्यूल, फ़्लैश होते ही
  उपयोग करने योग्य।

## AI एजेंट

यह प्रोजेक्ट AI और एजेंट योगदानकर्ताओं का स्वागत करता है। engine एक छोटे headless कॉन्ट्रैक्ट
(`scripts/helper.sh <verb> <base64(JSON)>`) के ज़रिए JSON बोलता है, जो [docs/AI-AGENTS.md](docs/AI-AGENTS.md)
में प्रलेखित है, ताकि एक एजेंट हर वह क्रिया चला सके जो WebUI कर सकती है, WebUI को scrape न करें। AI से आई
पैच किसी भी अन्य की तरह समान समीक्षा मानक पर रखी जाती हैं।

## इंस्टॉल

zip को KernelSU, APatch या Magisk में फ़्लैश करें और अपने रूट मैनेजर से VDInstaller WebUI खोलें। इंस्टॉलर
केवल आपके डिवाइस का ABI रखता है और अनिवार्य `.sha256` इंटेग्रिटी गेट चलाता है (भ्रष्ट या कटे-छँटे zip पर रुक
जाता है)। Android 8.0 (API 26) या नया।

## सुरक्षा

VDInstaller रूट के रूप में चलता है और आपके चुने हुए APK इंस्टॉल करता है, किसी इंस्टॉल के लिए पैकेज वेरिफ़ायर
बंद करने से एक मैलवेयर स्कैन निष्क्रिय हो जाता है, इसलिए केवल वही APK इंस्टॉल करें जिन पर आप भरोसा करते हैं।
यह कभी चुपचाप डिवाइस की सुरक्षा कमज़ोर नहीं करता: डिफ़ॉल्ट रूप से वेरिफ़ायर अपनी ठीक पिछली स्थिति में बहाल
कर दिया जाता है, और यह आपकी HMA-OSS सेटअप को कभी नहीं छूता। समस्याओं की रिपोर्ट [SECURITY.md](SECURITY.md)
के अनुसार करें।

## बिल्ड

हमेशा release, कभी debug नहीं। `.github/scripts/build_bin.sh` Termux apt रिपॉज़िटरी से `jq` (उसके
साझा-लाइब्रेरी क्लोज़र सहित) और स्टैंडअलोन `abx2xml` / `xml2abx` कन्वर्टर लाता है, चारों ABI के लिए, हर एक
`PROVENANCE.json` के साथ। release वर्कफ़्लो फ़्लैश करने योग्य zip जोड़ता है, `.sha256` साथी लिखता है,
`update.json` भरता है और `github-actions[bot]` के रूप में प्रकाशित करता है।

## वृद्धिशील अपडेट (VDLU)

VD Installer **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate) (VDLU)** इंजन के साथ आता है (`module/vdlu/` में अंतर्निहित): मॉड्यूल पूरे `.zip` को दोबारा डाउनलोड करने के बजाय केवल बदली हुई फ़ाइलों को लाकर खुद को अपडेट करता है (कंटेंट-एड्रेस्ड ब्लॉब्स + एक हस्ताक्षरित `manifest.json`)। **Hardened** प्रोफ़ाइल: ed25519 हस्ताक्षर अनिवार्य है और डाउनग्रेड अवरुद्ध रहते हैं, पूरा `.zip` एक फ़ॉलबैक के रूप में मान्य बना रहता है।

- **केवल LIVE** (कोई रीबूट नहीं): अपडेट अगले बूट पर `service.sh` के ज़रिए पृष्ठभूमि में लागू होते हैं, और जब कोई feed पहुँच योग्य नहीं होता तो कुछ नहीं करते।
- **स्थिति** `/data/adb/vdinstaller/vdlu/` में है, मॉड्यूल के बाहर, ताकि यह रीफ़्लैश के बाद भी बनी रहे।
- **WebUI:** प्रगति टोस्ट और रद्द करने के बटन वाला एक **अपडेट** पैनल, स्वतः-अपडेट डिफ़ॉल्ट रूप से चालू है और वहीं से बंद किया जा सकता है।

## प्रलेखन

गाइड [docs/](docs/) में रहते हैं और GitHub विकी पर मिरर होते हैं। headless कॉन्ट्रैक्ट के लिए
[docs/AI-AGENTS.md](docs/AI-AGENTS.md) देखें।

## यह भी देखें

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: वैश्विक डिवाइस फ़िंगरप्रिंट स्पूफिंग, प्रति-ऐप स्कोप और एक WebUI के साथ पूरे डिवाइस पर।
- **[VDBackup](https://github.com/VD171/VD-Backup)**: root के रूप में पूरा ऐप और डेटा बैकअप और रिस्टोर, पूरी तरह एक WebUI से संचालित।
- **[VDdropbear](https://github.com/VD171/VD-dropbear)**: एक स्वतंत्र, root युक्त SSH डीमन (Dropbear)।
- **[VDGoogle](https://github.com/VD171/VD-Google)**: आपकी Google सेवाएँ (RCS, Wallet, Play Integrity प्रमाणन), आपके डिवाइस पर root के ज़रिए पढ़ी जाती हैं।
- **[VDInfos](https://github.com/VD171/VD-Infos)**: एक डिवाइस मेथड डिबगर जो हर आइटम को उसे पढ़ सकने वाले हर मेथड से पढ़ता है और उन्हें आमने-सामने रखकर तुलना करता है।
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: KernelSU, APatch और Magisk मॉड्यूल में एम्बेडेड एक फ्लैशलेस, वृद्धिशील सेल्फ-अपडेट इंजन।
- **[VDModules](https://github.com/VD171/VD-Modules)**: VD171 के Android इकोसिस्टम का घर और कैटलॉग।
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: Pixel `build.prop` फ़िंगरप्रिंट का एक डेटासेट ([@T3SL4](https://github.com/0x11DFE) का फ़ोर्क)।
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: एक छोटे Go CLI से Telegram को ऑब्जेक्ट स्टोर के रूप में उपयोग करें।

## संपर्क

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

## लाइसेंस

VDInstaller GNU AGPL-3.0-or-later के तहत लाइसेंस प्राप्त है। [LICENSE](LICENSE) देखें। NETWORK COPYLEFT:
एक संशोधित संस्करण चलाएँ, यहाँ तक कि एक सेवा के रूप में भी, और आपको उसका स्रोत उपलब्ध कराना होगा।

## ट्रेडमार्क

Android, KernelSU, APatch, Magisk, Google Play और Play Protect अपने-अपने मालिकों के हैं। यह प्रोजेक्ट
स्वतंत्र है और उनसे संबद्ध या उनके द्वारा समर्थित नहीं है।

## टैग

`android` `root` `kernelsu` `magisk` `apatch` `webui` `apk-installer` `sideload` `split-apk` `xapk` `vdinstaller`

---

📣 **अपडेट के लिए चैनल से जुड़ें:** @Priv8_VD https://t.me/Priv8_VD
