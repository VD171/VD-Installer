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

## v1.13

- Two operations that turn the Play Protect verifier off at the same time now share one record of its original state, so the last one to finish puts it back. The second one could take "off" for the original and leave it off for good.
- Files and folders the module creates are no longer writable by everyone, and the ones left by earlier versions are closed at boot. They already sat behind a root-only folder.
- An option that cannot be saved says so and goes back to the stored value, and a damaged configuration file is set aside instead of blocking every change.
- A batch install names the tool that already mounted an app.
- When a check fails, the Options tab says so, instead of claiming that a mount metamodule or HMA-OSS is not installed.
- Spoofing the source of an app, or mounting it as a system app, now works when the app is installed only in another user profile. It answered that the app was not installed.
- The Play Protect verifier is now really turned off during an install and restored afterwards. On the tested devices (Android 16) the system silently refused that change, so the three verifier modes had no effect.
- Starting an install now brings its progress and the Cancel button into view (they opened below the edge of a phone screen), and a failed or cancelled install no longer ends with a full progress bar.
- Cancelling also removes the temporary APK copy and any half-made system mount.
- Unmounting a system app asks for confirmation, and a question on screen is never replaced by another one.
- Folder and split installs accept files ending in `.APK` too.
- Cancelling an install now really ends it: the screen no longer stays on "Installing", the Play Protect verifier is restored right away (it could stay off until the next reboot), and the pending install session is discarded.
- An operation killed by the system is reported as failed instead of showing progress forever.
- Two install-source changes made at the same time no longer overwrite each other.
- Android 11: the install source ("Show the Play Store as installer") and the target user were silently ignored, because that system drops the option while it is being built. Both work again.
- Android 11: a running install was reported as failed, and Cancel had no effect, because that system hands out the wrong process number. Every operation now records its own.
- Android 11: the result of an install and Verify mounts read the installer from a source that has it, instead of saying "none".
- Older WebViews (before Chrome 87, such as the one Android 11 shipped with): the file browser and the other dialogs opened off the screen and the switches lost their background. Notices also keep a background before Chrome 111.
- Option lists shrink and scroll inside when the screen is too low for them, instead of running past its edge.
- Updates tab: changing the source or channel during a search no longer shows the answer of the previous one, a search gives up soon when the manager stops answering, and the reason an update waits is shown in your language.
- Verify mounts no longer passes an app with a lot of package data (Google Play services, for example) without having checked its installer, and the result of its install shows who started it instead of "none".
- The file browser opens a folder with thousands of files at once. It could take over a minute, and past about 128 KB of names the answer came back empty. The result of a very large batch had the same limit.
- An APK for another processor type, or one that needs a newer Android, now says so. The second one used to suggest an option that could not help.
- An operation that was killed can no longer look alive when the system gives its process number to another app. The screen could wait on it forever, and Cancel could reach that other app.
- A few unreadable progress answers no longer end a running install on screen. It used to show "failed" and re-enable Install, so a second tap could start the same install again.
- Installing as a system app refuses a file that is not an APK, and a file name with a line break or a leading dot can no longer create a folder that cannot be unmounted.
- A switch changed right after a failed save is kept and saved, instead of being undone by the re-read.
- Installing an APK as a system app names its folder after the package, so the mount list, the HMA-OSS check and Verify mounts find the app. The folder used to take the file name.
- Removing the module puts the Play Protect verifier back and deletes the temporary folders, when an install was killed before it could do so itself.
- Removing the module also deletes the updater's leftover state (rollback copies and download cache). Your update settings are kept.
- The Activity log still opens when one of its lines was cut short by a power loss.
- A failed read of the app list or of the verifier settings is reported as a failure, not as "no apps" or "nothing to restore".
- The options file is checked after each save, so a full disk can no longer leave it cut in half.
- "Use this folder" waits for the folder to be listed, so it can no longer pick the previous folder.
- A batch install names each file that failed and why.
- Reopening the WebUI during an install follows that install, not another operation.
- The saved target user is kept when the user list fails to load.
- Options you switched off are now honored. A saved "off" was read as "not set", so "Show the Play Store as installer" stayed on after you disabled it.
- Your saved options can no longer be overwritten by the form defaults when they fail to load, or when you change something before they finish loading.
- Installs, dialogs and lists now report a failure as a failure, in your language, instead of showing "Done" or an empty list.
- An operation whose backend never answers now ends with an error after a minute, instead of staying on "Starting" forever.
- A command that gets no answer, and a page opened outside the root manager, now say so in your language instead of "Something went wrong".
- The interface follows the device language again after you change it, and the remaining English labels (progress phases, nameless user profiles, the themed selectors on first open) are translated.
- Opening the module no longer freezes the screen for the length of all the startup commands together, on managers that block the page while a command runs.
- The app list and the folder picker open much faster (2.3 s to 0.2 s with 83 apps), so the screen no longer freezes on managers that block the page while a command runs.
- An install mode picked while the interface is still loading is no longer reset.
- Tabs, install modes, lists and dialogs work from the keyboard, and every control now has a name for screen readers.
- Keyboard focus is kept after unmounting a system app, and an install that is refused no longer re-enables the Install button while another one is running.
- Texts on the Options and About tabs that were written before the device language was known are rewritten in it.
- The Updates tab can no longer end up in the previous language when the saved language differs from the last one shown.
- The Theme and Target user dropdowns no longer steal keyboard focus when you dismiss them by clicking elsewhere or when the screen resizes.
- The interface-scale slider saves once you release it, instead of writing on every intermediate drag step.
- Muted and secondary text now meets WCAG AA contrast.
- The WebUI page carries its own content security policy, so it is also protected on managers that do not read the one in `config.json`.
- The WebUI page declares its icon, so it no longer asks for a file that does not exist on every load.
- The tabs no longer run off narrow screens or at a larger interface scale, and the page no longer scrolls sideways.
- The themed dropdowns open next to their field at any interface scale.
- The System apps hint names the "Verify mounts" button in every language (18 translations still said only "Verify").
- In Arabic and Persian, an app name, a path or a number placed inside a sentence is no longer drawn out of order.
- Translations, second review: the "verifier off" warning no longer reads as a point in favor of stealth in French, Spanish and Italian, German progress phases read as ongoing, "systemless" is no longer "without a system" in Russian, Indonesian, Arabic and Persian, and "best effort" is no longer "maximum effort" in Ukrainian, Vietnamese and Arabic.
- README: the automatic update is on by default and can be turned off in the Updates panel. It said the opposite, in the 22 languages.
- Translations, third review: the word for something that gives root away no longer reads as a traitor, a hint or a mere signal in German, Indonesian, Italian, Dutch, Turkish, Persian and Hindi.
- User guides: section 5.1 names the install modes and the Browse button exactly as the WebUI shows them, in the 21 translations.
- Translations: wrong or awkward wording fixed in Arabic (progress phases, "already mounted"), Czech, German, Korean, Russian, Ukrainian and Chinese.
- Documentation and translations: corrected wrong or literal wording in the 21 translated guides and READMEs, and the guides now use the same labels the WebUI shows.
- The updater itself is only replaced by installing the zip, so install this version that way once.
- The automatic update at boot now waits for the network. It used to try once, before the connection was up, and give up until the next boot, so it could never find an update. Existing installs get the new setting too, and a missing update source is put back.
- With the update at boot turned off, an update you started yourself is now finished on the next reboot. It kept asking for a reboot forever.
- A file changed between an update and the reboot no longer undoes the whole update, and an update damaged by a power loss is recovered.
- The updater empties its download cache after each update, refuses a file list entry without a checksum or a path instead of skipping it, and keeps its boot log small.
- The update signature check works under the root manager's own shell at boot. It refused every valid update there.
- The self-updater always ends with a clear result: a failure shows its reason, an interrupted update resumes cleanly, and a cancel no longer affects the next update.
- Updates tab: accurate completion state, clearer status messages, screen-reader state on the switches, and safer input handling.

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
