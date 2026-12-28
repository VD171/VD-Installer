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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · Português · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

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
  <a href="https://github.com/VD171/VD-Installer/wiki/USER-GUIDE">Guia do usuário</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/AI-AGENTS">Agentes de IA</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/ARCHITECTURE">Arquitetura</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/FILE-STRUCTURE">Estrutura de arquivos</a> ·
  <a href="https://github.com/VD171/VD-Installer/wiki/BINARIES">Binários incluídos</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="https://xdaforums.com/t/VD-Installer.4809504/">XDA thread</a>
</p>

# VD Installer

> Instalador root de sideload sem fricção: WebUI de KernelSU / APatch / Magisk.

## Capturas de tela

<p align="center">
  <img src="docs/screenshots/pt/install-dark.png" width="24%" alt="Install"> <img src="docs/screenshots/pt/options-dark.png" width="24%" alt="Options"> <img src="docs/screenshots/pt/updates-dark.png" width="24%" alt="Updates"> <img src="docs/screenshots/pt/about-dark.png" width="24%" alt="About">
</p>

## Por que

Instalar um APK via sideload num celular com root faz mais barulho do que deveria: o verificador de
pacotes do Play Protect pode cuspir `INSTALL_FAILED_VERIFICATION_FAILURE`, apps split (`.xapk` /
`.apkm` / `.apks`) exigem a API de sessão na mão, e um app recém-instalado se anuncia como
"sideloaded" para todo app que lê a fonte de instalação. O VDInstaller faz tudo isso por você, já
como root, sem o prompt de "conceder su" e sem terminal.

## Recursos

- **Todo formato de APK:** um `.apk` único, uma pasta inteira de APKs independentes (lote), um
  arquivo split agrupado (`.xapk` / `.apkm` / `.apks` / `.zip`), ou uma pasta de APKs split soltos.
- **Sem a parede de verificação:** um botão de 3 estados para o verificador de pacotes do Play
  Protect: manter como estava (desligado só durante a instalação, restaurado exatamente), sempre
  ligado, ou sempre desligado.
- **Honesto sobre a Verificação de Desenvolvedor:** uma instalação root já é isenta da Verificação de Desenvolvedor de 2026 do Android, o botão é best-effort e diz isso, nunca um interruptor falso.
- **Nada de "sideloaded":** opcionalmente apresenta a fonte de instalação como a Play Store, tanto o
  instalador (na hora da instalação) quanto o iniciador (via uma edição do `packages.xml` ciente de ABX).
- **Instale como app de sistema:** opcionalmente monta um app em um overlay system ou priv-app
  systemless (com uma allowlist de permissões privilegiadas gerada), em vez de uma instalação de usuário normal.
- **Conserte também um app já instalado:** falsifica a fonte de instalação de um app que você já tem,
  ou a restaura a partir de um snapshot salvo.
- **Destacado e retomável:** instalações rodam como processo root destacado, fechar a WebUI nunca as
  interrompe, e a UI reata pelo id da operação.
- **Você no controle:** pacotes de teste, conceder todas as permissões de runtime, usuário
  alvo, ignorar o bloqueio de target SDK baixo: tudo opcional.
- **Offline, autossuficiente, sem reboot:** um módulo WebUI com os binários embarcados, usável assim
  que é flashado.

## Agentes de IA

Este projeto acolhe contribuições de IA e agentes. O motor fala JSON por um pequeno contrato headless
(`scripts/helper.sh <verb> <base64(JSON)>`), documentado em [docs/AI-AGENTS.md](docs/AI-AGENTS.md), para
que um agente conduza toda ação que a WebUI conduz, não raspe a WebUI. Patches de IA seguem o mesmo
critério de revisão de qualquer outro.

## Instalação

Flashe o zip no KernelSU, APatch ou Magisk e abra a WebUI do VDInstaller pelo seu gerenciador root. O
instalador mantém só o ABI do seu aparelho e roda o gate de integridade `.sha256` obrigatório (aborta
num zip corrompido ou truncado). Android 8.0 (API 26) ou mais novo.

## Segurança

O VDInstaller roda como root e instala os APKs que você escolhe, desligar o verificador de pacotes para
uma instalação desliga um scan de malware, então instale só APKs em que você confia. Ele nunca enfraquece
a segurança do aparelho em silêncio: o verificador é restaurado ao seu exato estado anterior por padrão, e
ele nunca mexe na sua configuração do HMA-OSS. Reporte problemas conforme o [SECURITY.md](SECURITY.md).

## Compilação

Sempre release, nunca debug. O `.github/scripts/build_bin.sh` busca o `jq` no repositório apt do Termux
(com o fechamento de bibliotecas compartilhadas) e os conversores standalone `abx2xml` / `xml2abx`, para
os quatro ABIs, cada um com um `PROVENANCE.json`. O workflow de release monta os zips flasháveis, escreve
os companheiros `.sha256`, preenche o `update.json` e publica como `github-actions[bot]`.

## Atualizações incrementais (VDLU)

O VD Installer traz o engine **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate) (VDLU)** (incorporado em `module/vdlu/`): o módulo se atualiza baixando apenas os
arquivos que mudaram (blobs endereçados por conteúdo + um `manifest.json` assinado), em vez de rebaixar o
`.zip` inteiro. Perfil **Hardened**: a assinatura ed25519 é obrigatória e os downgrades são bloqueados, o
`.zip` completo continua válido como alternativa.

- **Somente LIVE** (sem reinício): as atualizações se aplicam no próximo boot via `service.sh`, em segundo plano, sem efeito quando nenhum feed está acessível.
- **Estado** em `/data/adb/vdinstaller/vdlu/`, fora do módulo, para sobreviver a um reflash.
- **WebUI:** um painel **Atualizações** com um toast de progresso e cancelamento, a atualização automática vem ligada e pode ser desligada ali.

## Documentação

Os guias ficam em [docs/](docs/) e espelham para o wiki do GitHub. Veja
[docs/AI-AGENTS.md](docs/AI-AGENTS.md) para o contrato headless.

## Veja também

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: spoofing global do fingerprint do aparelho, no aparelho inteiro com escopo por app e uma WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: backup e restauração completos de apps e dados como root, tudo por uma WebUI.
- **[VDdropbear](https://github.com/VD171/VD-dropbear)**: um daemon SSH independente com root (Dropbear).
- **[VDGoogle](https://github.com/VD171/VD-Google)**: seus serviços Google (RCS, Wallet, atestações do Play Integrity), lidos no seu aparelho via root.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: um depurador de métodos do aparelho que lê cada item por todos os métodos que conseguem lê-lo e compara lado a lado.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: um motor de autoatualização sem flash e incremental embarcado em módulos KernelSU, APatch e Magisk.
- **[VDModules](https://github.com/VD171/VD-Modules)**: o lar e catálogo do ecossistema Android do VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: um conjunto de dados de fingerprints de `build.prop` de Pixel (fork de [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: use o Telegram como object store a partir de um CLI Go pequeno.

## Contatos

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

## Licença

O VDInstaller é licenciado sob a GNU AGPL-3.0-or-later. Veja o [LICENSE](LICENSE). NETWORK COPYLEFT: rode
uma versão modificada, mesmo como serviço, e você deve oferecer o código-fonte dela.

## Marcas

Android, KernelSU, APatch, Magisk, Google Play e Play Protect pertencem aos seus respectivos donos. Este
projeto é independente e não é afiliado nem endossado por eles.

## Etiquetas

`android` `root` `kernelsu` `magisk` `apatch` `webui` `apk-installer` `sideload` `split-apk` `xapk` `vdinstaller`

---

📣 **Entre no canal para receber atualizações:** @Priv8_VD https://t.me/Priv8_VD
