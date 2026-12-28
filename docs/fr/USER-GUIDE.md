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

> **Languages:** [English](../USER-GUIDE.md) · [العربية](../ar/USER-GUIDE.md) · [Čeština](../cs/USER-GUIDE.md) · [Deutsch](../de/USER-GUIDE.md) · [Español](../es/USER-GUIDE.md) · [فارسی](../fa/USER-GUIDE.md) · Français · [हिन्दी](../hi/USER-GUIDE.md) · [Bahasa Indonesia](../id/USER-GUIDE.md) · [Italiano](../it/USER-GUIDE.md) · [日本語](../ja/USER-GUIDE.md) · [한국어](../ko/USER-GUIDE.md) · [Nederlands](../nl/USER-GUIDE.md) · [Polski](../pl/USER-GUIDE.md) · [Português](../pt/USER-GUIDE.md) · [Русский](../ru/USER-GUIDE.md) · [Svenska](../sv/USER-GUIDE.md) · [ไทย](../th/USER-GUIDE.md) · [Türkçe](../tr/USER-GUIDE.md) · [Українська](../uk/USER-GUIDE.md) · [Tiếng Việt](../vi/USER-GUIDE.md) · [中文](../zh/USER-GUIDE.md)

---

# Guide d'utilisation de VDInstaller

## Table des matières

1. [Qu'est-ce que VDInstaller](#1-quest-ce-que-vdinstaller)
2. [Prérequis](#2-prérequis)
3. [Installation et première utilisation](#3-installation-et-première-utilisation)
4. [Visite de la WebUI](#4-visite-de-la-webui)
5. [Installer des APK](#5-installer-des-apk)
6. [Options](#6-options)
7. [Piloter VDInstaller depuis un assistant IA](#7-piloter-vdinstaller-depuis-un-assistant-ia)
8. [Dépannage et FAQ](#8-dépannage-et-faq)

## 1. Qu'est-ce que VDInstaller

VDInstaller est un **module WebUI** KernelSU / APatch / Magisk qui installe des APK chargés latéralement
(sideload) en root sans friction : aucune invite "accorder su", aucun terminal et aucune lutte contre le
vérificateur de Play Protect. Il gère les APK uniques, un dossier entier d'un coup et les applis
découpées (split) (`.xapk` / `.apkm` / `.apks` / `.zip` ou fichiers split épars), et il peut présenter la
source d'installation comme la Play Store pour qu'une appli ne paraisse pas chargée latéralement.

## 2. Prérequis

- Android 8.0 ou plus récent (API 26+).
- Une solution root avec prise en charge WebUI : **KernelSU**, **APatch** ou **Magisk**.

## 3. Installation et première utilisation

1. Téléchargez le dernier `VD-Installer-vX.XX-universal.zip` depuis la page
   [Releases](https://github.com/VD171/VD-Installer/releases).
2. Flashez-le comme module dans votre gestionnaire de root (*Modules -> Installer depuis le stockage*).
3. VDInstaller s'active **sans redémarrage**, il est autonome (WebUI + binaires intégrés), il n'y a donc
   rien à monter.
4. Ouvrez la WebUI **VDInstaller** depuis la liste des modules de votre gestionnaire de root.

Au flash, l'installateur ne conserve que l'ABI de votre appareil et exécute un contrôle d'intégrité
`.sha256` obligatoire qui **avorte** si le zip est corrompu ou tronqué. Les réglages résident dans
`/data/adb/vdinstaller` et survivent aux mises à jour.

## 4. Visite de la WebUI

Quatre onglets :

- **Installer**, choisissez un mode, sélectionnez l'APK ou le dossier, installez, suivez la progression en
  direct.
- **Options**, source d'installation, l'interrupteur du vérificateur de Play Protect, les flags
  d'installation et les commandes d'apparence (thème et échelle de l'interface). Tout est enregistré automatiquement.
- **Mises à jour**, recherchez et appliquez les mises à jour propres au module, avec une bannière lorsqu'un redémarrage est en attente.
- **À propos**, version, ce qu'il fait, prérequis, liens et licence.

## 5. Installer des APK

Vous choisissez le mode dans l'onglet **Installer**, VDInstaller ne devine jamais.

| Mode | Ce que vous fournissez | Ce qui se passe |
|---|---|---|
| **APK unique** | un fichier `.apk` | une session d'installation, une appli. |
| **Dossier d'APK** (batch) | un dossier de fichiers `.apk` indépendants | chaque APK est installé seul, l'un après l'autre, un batch partiel indique lesquels ont échoué et pourquoi. |
| **Archive divisée** | un `.xapk` / `.apkm` / `.apks` / `.zip` | extrait, puis `base.apk` + les splits installés comme une appli en une seule session (l'OBB du XAPK est aussi placé, lorsqu'il est présent). |
| **Dossier de splits** | un dossier avec les fichiers `.apk` split épars d'une appli | les splits installés comme une appli en une seule session. |

Une appli "split" est un APK divisé en une base plus des APK de configuration par densité / par ABI / par
langue, ils doivent être installés **ensemble** en une seule session, ce que font pour vous les modes
Split.

### 5.1 La boîte de dialogue Parcourir

**Parcourir** ouvre un sélecteur de fichiers qui liste les dossiers et les fichiers installables à un
chemin :

- Touchez un **dossier** pour y entrer, **Remonter** remonte au parent.
- Dans un mode fichier (APK unique / Archive divisée), touchez un **fichier** pour le sélectionner.
- Dans un mode dossier (Dossier d'APK / Dossier de splits), naviguez dans le dossier et touchez **Utiliser ce dossier**.

### 5.2 Progression, annuler, reprendre

Les installations s'exécutent comme un **processus root détaché**. Une carte de progression affiche la
phase, **Annuler** l'arrête. Si vous fermez la WebUI en pleine installation, celle-ci continue et
l'interface se rattache par id d'opération quand vous la rouvrez.

## 6. Options

Tout ici est enregistré automatiquement et s'applique à la prochaine installation.

### 6.1 Source d'installation

Une appli fraîchement chargée latéralement annonce à chaque appli qui la lit (et à l'attestation)
qu'elle a été chargée latéralement. VDInstaller peut présenter la source comme la Play Store à la place.

- **Afficher le Play Store comme installateur** (activé par défaut), définit `installerPackageName`
  via `pm install-create -i com.android.vending`. S'applique immédiatement.
- **Falsifier aussi l'initiateur** (activé par défaut), définit `installInitiator` et `packageSource`
  en éditant `/data/system/packages.xml`. C'est **compatible ABX** (décoder -> éditer -> ré-encoder, avec
  une sauvegarde identique à l'octet près et un échange atomique) et s'applique **après le prochain
  redémarrage**, car le gestionnaire de paquets met `packages.xml` en cache.
- **Falsifier la source d'une appli installée**, faire qu'une appli déjà installée paraisse installée
  par Play, pas seulement au moment de l'installation. Choisissez l'appli, confirmez, et il réécrit
  l'installateur et l'initiateur dans `packages.xml` de la même façon compatible ABX, s'appliquant
  **après le prochain redémarrage**. Un installateur de boutique est refusé sur une appli système, car
  ce serait un indice.
- **Restaurer la source d'installation d'origine**, passez en revue un historique de sauvegardes et
  restaurez un point choisi. Le `packages.xml` courant est capturé d'abord, de sorte que chaque
  changement est réversible. S'applique après le prochain redémarrage.

### 6.2 Vérificateur de paquets de Play Protect

Une installation chargée latéralement peut être rejetée avec `INSTALL_FAILED_VERIFICATION_FAILURE` par
le vérificateur de paquets de Play Protect. Un interrupteur à 3 positions :

- **Garder tel quel** (par défaut), désactivé uniquement pour l'installation, puis restauré à son état
  **exact** antérieur (supprimé de nouveau s'il n'y avait pas de valeur explicite, car un `0`/`1` là où
  il n'y en avait aucune est en soi un indice sur un appareil furtif).
- **Toujours actif**, forcez-le activé et conservez-le.
- **Toujours inactif**, forcez-le désactivé et conservez-le. La WebUI avertit : le laisser désactivé
  laisse une trace détectable et désactive une analyse de malware à chaque installation.

Si une exécution précédente ou un autre outil a laissé un réglage résiduel du vérificateur, la vue le
signale et propose un **Rétablir la valeur d'origine** en un seul appui. C'est votre choix et ce n'est jamais automatique.

### 6.3 Vérification Développeur (Developer Verification)

La Developer Verification 2026 d'Android bloque l'installation d'applis de développeurs non enregistrés
sur les appareils certifiés, mais elle est appliquée par un **service distinct**, pas par Play Protect,
et une **installation root en est déjà exemptée** (la même exemption dont bénéficient les installations
ADB). VDInstaller installe vos APK quoi qu'il arrive, donc cet interrupteur est **au mieux possible et
honnête** : il applique un vrai réglage seulement s'il en existe un et ne prétend jamais actionner un
interrupteur qui ne fait rien. Il offre le même choix à trois positions que le vérificateur ci-dessus
(Garder tel quel / Toujours actif / Toujours inactif). Là où aucun vrai réglage n'existe, le choix
est sans effet et la WebUI l'indique.

### 6.4 Flags d'installation

| Flag | Effet |
|---|---|
| **Accorder toutes les permissions runtime** | accorde chaque permission d'exécution à l'installation (`-g`). |
| **Autoriser les paquets de test** | installe les paquets marqués test-only (`-t`). |
| **Contourner le blocage de target SDK bas** | installe des applis avec un `targetSdk` très ancien. |
| **Utilisateur cible** | l'id d'utilisateur Android pour lequel installer (par défaut `0`). |

### 6.5 Rester caché

Pour la furtivité, envisagez de masquer votre gestionnaire de root et les applis sensibles avec HMA-OSS.
VDInstaller **ne touche jamais à votre configuration HMA-OSS**, l'indication n'est qu'un rappel, vous
faites le changement vous-même dans HMA-OSS.

### 6.6 Applis système

VDInstaller peut monter une appli installée en tant qu'**appli système** sans jamais toucher à
`/system`. Il copie l'appli dans un module overlay systemless sous `/data/adb/modules`, l'étiquette avec
le bon contexte SELinux, et la marque facultativement comme **privilégiée** (`priv-app`) avec une liste
d'autorisations `privapp-permissions` générée. Sa source d'installation est remise au motif d'appli
système (installateur et initiateur vides), de sorte qu'elle ne paraît pas installée depuis une
boutique, appliqué après le prochain redémarrage. Le montage est systemless et réversible, il devient
actif sur un gestionnaire compatible ou après le prochain redémarrage, et peut être démonté.

Une action **Vérifier les montages** audite chaque montage, confirmant le contexte SELinux, que la source
d'installation est absente pour tous les utilisateurs, et qu'une appli privilégiée porte sa liste
d'autorisations, de sorte que vous pouvez voir que chaque appli montée reste dans le motif d'appli
système.

### 6.7 Apparence

Choisissez le **Thème** : suivre le système, ou forcer sombre ou clair. Le curseur **Échelle de
l'interface** redimensionne toute la WebUI, de 85% à 120%, pour la rendre plus dense ou plus grande à
votre goût. Les deux choix sont enregistrés sur l'appareil et appliqués instantanément, sans redémarrage.

## 7. Piloter VDInstaller depuis un assistant IA

Le moteur parle un petit contrat JSON via `scripts/helper.sh`, de sorte qu'un agent peut piloter chaque
action que la WebUI peut faire. Voir [AI-AGENTS](AI-AGENTS.md). Pilotez le contrat, ne scrapez pas la WebUI.

## 8. Dépannage et FAQ

**J'obtiens `INSTALL_FAILED_VERIFICATION_FAILURE`.** C'est le vérificateur de paquets de Play Protect.
Avec l'interrupteur du vérificateur laissé sur **Garder tel quel** (le défaut), VDInstaller le désactive
pour l'installation et le restaure, donc cela n'arrive pas.

**J'ai activé la source Play Store mais l'appli paraît encore chargée latéralement.** La partie
installateur s'applique immédiatement, la partie initiateur (`packages.xml`) s'applique **après le
prochain redémarrage**.

**Est-ce qu'il contourne la Developer Verification de Google ?** Il n'en a pas besoin, une installation
root en est exemptée (voir 6.3). Il n'y a aucun faux interrupteur pour elle.

**A-t-il besoin d'un redémarrage ?** Non, sauf la falsification facultative de l'initiateur.

**Désinstaller VDInstaller supprimera-t-il les applis que j'ai installées ?** Non, ce sont de vraies
installations possédées par le système, retirer le module ne nettoie que l'état propre de VDInstaller.

**Est-ce sûr ?** Il installe les APK que vous choisissez et, avec le vérificateur désactivé, saute une
analyse de malware, n'installez que des APK de confiance. Il n'affaiblit jamais rien en silence.

<!-- doc-footer -->

---

> _Cette documentation a été générée avec Claude (Anthropic) et est maintenue par VD171. Les corrections et améliorations sont les bienvenues, voir [CONTRIBUTING.md](CONTRIBUTING.md)._
