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

> **Languages:** [English](../FILE-STRUCTURE.md) · [العربية](../ar/FILE-STRUCTURE.md) · [Čeština](../cs/FILE-STRUCTURE.md) · [Deutsch](../de/FILE-STRUCTURE.md) · [Español](../es/FILE-STRUCTURE.md) · [فارسی](../fa/FILE-STRUCTURE.md) · [Français](../fr/FILE-STRUCTURE.md) · [हिन्दी](../hi/FILE-STRUCTURE.md) · [Bahasa Indonesia](../id/FILE-STRUCTURE.md) · [Italiano](../it/FILE-STRUCTURE.md) · [日本語](../ja/FILE-STRUCTURE.md) · [한국어](../ko/FILE-STRUCTURE.md) · [Nederlands](../nl/FILE-STRUCTURE.md) · [Polski](../pl/FILE-STRUCTURE.md) · Português · [Русский](../ru/FILE-STRUCTURE.md) · [Svenska](../sv/FILE-STRUCTURE.md) · [ไทย](../th/FILE-STRUCTURE.md) · [Türkçe](../tr/FILE-STRUCTURE.md) · [Українська](../uk/FILE-STRUCTURE.md) · [Tiếng Việt](../vi/FILE-STRUCTURE.md) · [中文](../zh/FILE-STRUCTURE.md)

---

# Estrutura de arquivos

```
module/                         # raiz do módulo flashável (module.prop na raiz do zip)
├── module.prop                 # id/name/version/author/updateJson
├── customize.sh                # gancho de flash: poda por ABI, gate .sha256, config inicial, ativação sem reboot
├── service.sh                  # boot: verificação de atualização sem flash do VDLU (destacada, sem efeito sem um feed)
├── uninstall.sh                # limpeza do estado transiente (mantém a config)
├── update.json                 # versão + zipUrl para o atualizador in-app
├── META-INF/.../update-binary  # stub instalador KernelSU/APatch/Magisk
├── .vd/sha256-gate.sh          # gate de integridade embutido, executado no flash (aborta em caso de divergência)
├── scripts/
│   ├── common.sh               # biblioteca compartilhada: ABI/PATH, wrappers de pm/dumpsys/fw, JSON+jq, xml_edit ABX
│   ├── helper.sh               # contrato JSON da WebUI (verbos, operações longas são destacadas + opid)
│   └── worker.sh               # motor de instalação destacado (4 modos, botão do verificador, falsificação da origem de instalação, API de sessão)
├── webroot/                    # a WebUI
│   ├── index.html scripts.js styles.css config.json i18n.js
│   ├── ns.js boot.js shell.js theme.css fonts.css fonts/   # shell compartilhado da WebUI (tema, escala, fontes)
│   ├── cs-dropdown.js cs-dropdown.css                       # custom-select com tema
│   ├── vdlu.js vdlu.css vdlu-i18n/                          # widget de auto-atualização do VDLU
│   ├── lang/en.js + <code>.json    # strings de 22 idiomas
│   └── assets/logo-icon.svg
├── bin/<abi>/                  # jq + abx2xml/xml2abx (+ lib/) + PROVENANCE.json   [compilados pela CI, 4 ABIs]
└── vdlu/                       # motor VDLiveUpdate embutido (update.sh, vdlu-verify, verify/<abi>, keyring)
docs/                           # estes guias (AI-AGENTS, ARCHITECTURE, BINARIES, FILE-STRUCTURE, USER-GUIDE)
.github/
├── workflows/                  # VD-Installer.yml (release), ci.yml, wiki-sync.yml, bin-refresh.yml, refresh-release-notes.yml
└── scripts/                    # build_bin.sh, version.sh, gen-sha256.sh, gen-doc-nav.py, gen_wiki.sh, webui-flow-test.py, vdlu-pack
README.md + README.<code>.md    # 22 idiomas
CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE
```

O estado de runtime fica em `/data/adb/vdinstaller/` (configuração, logs, staging), fora do diretório do
módulo, então sobrevive às atualizações.

## Por onde começar

- Para entender o motor, leia `scripts/common.sh` e depois `scripts/worker.sh`.
- Para entender a interface, leia `webroot/index.html` e `webroot/scripts.js`.
- Para automatizá-lo, leia [AI-AGENTS](AI-AGENTS.md) (o contrato JSON do `helper.sh`).
- Para ver como tudo se encaixa, leia [ARCHITECTURE](ARCHITECTURE.md).

## Documentação

- [USER-GUIDE](USER-GUIDE.md), instalação, os modos, opções, resolução de problemas.
- [ARCHITECTURE](ARCHITECTURE.md), como a WebUI, o helper e o worker se encaixam.
- [BINARIES](BINARIES.md), binários embutidos, procedência e auditoria.
- [AI-AGENTS](AI-AGENTS.md), o contrato JSON headless.

<!-- doc-footer -->

---

> _Esta documentação foi gerada com o Claude (Anthropic) e é mantida por VD171. Correções e melhorias são bem-vindas, veja [CONTRIBUTING.md](CONTRIBUTING.md)._
