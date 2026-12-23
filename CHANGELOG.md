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

# Changelog

All notable changes to VDInstaller are documented here. This file is English only.

## v1.12

- The Theme and Target user selectors now render as the themed dropdown instead of falling back to the plain native control.
- The Theme and Target user dropdowns are now fully keyboard-navigable and screen-reader friendly (ARIA listbox, arrow keys, typeahead, Escape).
- The self-updater no longer re-applies the current version over an already up-to-date install, so a redundant check never re-hashes or rewrites the live module tree.
- The self-updater no longer stalls while comparing a large update journal.
- Opening the Updates panel no longer blocks the WebUI while an automatic check runs, the check now runs in the background and the panel stays responsive.
- Changing the theme or the interface scale no longer rewrites the saved install options.
- Further hardened the backend against a crafted APK manifest on the update path.

## v1.11

- The WebUI follows the device language again. It was falling back to English on non-English devices because the saved automatic-language setting was never resolved to a detected language.
- The mount-collision prompt now shows which tool already mounted the app, instead of a literal placeholder.
- Hardened the backend against malformed or crafted APKs and path-unsafe input: the binary-manifest reader is bounded against a corrupt string table, a package name read from an APK is validated before it is used in a file path, and the system-app delete rejects path-traversal names.
- Installing an app as a system app now releases its mount lock promptly and clears a leftover store install-source, so a mounted system app never looks store-installed.
- The pre-A12 ABX fallback is required at build time, a failed fetch now fails the build instead of shipping a partial module.
- The Theme and Target user selectors use a custom dropdown that follows the theme and matches the rest of the fleet WebUI.

## v1.10

- Options gains a Theme control that switches between System, Dark and Light, plus an Interface scale slider that resizes the whole interface. The WebUI now ships a self-hosted font so it looks the same on every device.
- Updating an already-installed app now reads the package name straight from the APK, so the Play Store install source is applied on updates too and the result names the app.
- Installing an APK directly as a privileged system app now generates its privileged-permission allowlist automatically.
- Installing from a split folder whose path contains a space no longer fails.
- Mounting an app as a system app is now safe against a rare timing window when two mounts start at once.

## v1.09

- A backgrounded install no longer stalls if another operation is wedged. The cleanup step that checks whether a sibling operation is still running now gives up after a few seconds instead of waiting forever, so the busy marker and the wakelock are always released.
- The Updates tab now follows the light and dark theme for its secondary text and its warning highlight, instead of fixed colors.
- Documentation cross-links now resolve correctly on the web, they were missing the file extension.

## v1.08

- The flashless self-update now runs on boot as intended. An earlier build left the boot check inert because it never set the update engine environment, so updates only applied from the Updates tab. The boot path self-updates the fleet again.

## v1.07

- The Play Protect verifier view now spots a leftover setting from an earlier change and offers to restore the stock default, your choice and never automatic.
- A detached install reattaches its progress card when you reopen the WebUI, instead of showing an empty one.
- Backgrounded installs are more resilient: they survive low memory, always clean up their staging, and take a cross-tool lock so two tools never clash while mounting a system app.
- Setting or clearing a package's install source now targets that exact package, never a lookalike name.
- All 22 languages updated for the new strings.

## v1.06

- The system-app mount view now shows the active mount method (applied live, or after the next reboot) and, for each mounted app, whether it is hidden in HMA-OSS, with a hint to hide it there if it is not.
- Mounting an app that another tool has already mounted now warns and asks before replacing it, instead of silently remounting.
- File and folder selection is always a navigable picker now, with no path to type by hand, and folder mode lists only folders.
- Install staging in the shared temp area now uses an unpredictable per-operation name instead of a fixed one, and a leftover from an older version is cleared on boot.
- All 22 languages updated for the new strings.

## v1.05

- Spoof the install-source of an app that is already installed, not only at install time, so an existing sideloaded app can be made to look Play-installed. It is reversible from Restore and applies after the next reboot.
- Mount an already-installed app as a system app: a systemless overlay that never touches /system, optionally privileged (priv-app) with its permission allowlist generated automatically, applied live or after the next reboot. A new Verify action audits every mount (SELinux context, install-source cleared to the system-app pattern, priv-app allowlist present).
- Restore the install-source from a selectable backup history, with the current state snapshotted first so every change is reversible.
- A target-user selector for multi-user devices, honored when listing and installing apps.
- Richer install result: it now names the installer and initiator, flags an in-place update, and counts the APKs written, and the stray "unknown" source is fixed.
- A confirmation dialog before spoofing an app's source or mounting it as system, so a mis-tap never changes a package silently.
- Install-source writes are now uid-0-safe, edited directly in an ABX-aware packages.xml (Android refuses a root UID through the normal installer path) and applied across every user on the device.
- Reworked the About tab so each contact and related project is described, and fixed the Updates tab contrast in the light theme.
- All 22 languages updated for the new strings.

## v1.04

- Updated the VDLU self-update engine to v8: incremental updates are now ABI-aware (the plan skips files for ABIs this device does not use, so updates download less and apply faster), and a stale or out-of-order update plan self-heals on boot instead of risking a downgrade.
- The module now presents consistently as "VD Installer": the WebUI title, a README wordmark with badges, per-language WebUI screenshots, and the README, language switcher, Contacts block and project links canonicalized across all 22 languages.
- Hardened the release and CI tooling further: a live-feed verification guard (a release is not declared done until the published update feed serves the new version) plus i18n-parity, provenance and zip-orphan checks.

## v1.03

- Updated the VDLU self-update engine to v5: it follows the trust-anchor rule, so a device that already trusts the signing key keeps updating cleanly. It applies safer download size limits (128 MiB per archive, 2 MiB per file), reports clearer TLS diagnostics when an update check fails, and defers the apply step while an install is busy.
- Auto-update on WebUI open is now on by default, so the module keeps itself current without a manual check.
- Hardened the release and CI tooling (blocking ShellCheck, pinned actions, a SELinux staging lint, and a binary-refresh workflow) and standardized the contact banner across every vendored script and workflow.

## v1.02

- Fixed split and archive installs (`.apkm` / `.apks` / `.xapk` and multi-APK folders): they were failing with "install-write failed" because Android's package installer, running as the system server, could not read the staged files. The APKs are now staged where it can read them, and a failure now reports the installer's real reason.
- Install failures show a plain-language hint (verifier, storage, signature mismatch, already installed, low target SDK, unreadable APK) next to the raw message.
- New: one-tap restore of the original install-source, and a Recent activity log in the About tab.
- Ships as a single universal zip (the per-ABI split is gone).
- The install hints now name the Options tab in each language, and the Spanish / French / Italian strings regained their accents.
- Wiki: a per-document language index, and fixed empty labels on the Ukrainian pages.

## v1.01

- First release. Frictionless root sideload installer (KernelSU / APatch / Magisk WebUI).
- Install modes: single APK, folder batch, grouped split archive (`.xapk` / `.apkm` / `.apks` / `.zip`), loose split folder.
- 3-way Play Protect package verifier toggle (keep as it was / always on / always off) with a stealth-tell warning on always-off. The exact prior state is restored by default.
- Best-effort Developer Verification toggle (a root install is already ADB-exempt from it).
- Play install-source spoof: installer at install time (`-i`) and initiator via an ABX-aware `packages.xml` edit.
- Install flags: allow test packages, grant all runtime permissions, target user, bypass low target SDK block.
- Detached install with live progress and cancel. Uninstall.
- Bundled `jq` + `abx2xml` / `xml2abx` for all four ABIs, each with a `PROVENANCE.json`.
- VDLU flashless, signed, incremental self-update.
- 22-language WebUI.

<!-- doc-footer -->

---

> _This documentation was generated with Claude (Anthropic) and is maintained by VD171. Corrections and improvements are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md)._
