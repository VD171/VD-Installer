/*
 * ======================================================================
 *  VD INSTALLER  ::  frictionless root sideload installer
 *  Install sideload APKs as root (single/batch/split), no friction: KernelSU/APatch/Magisk WebUI.
 *
 *  Copyright (C) 2026  VD171
 *  SPDX-License-Identifier: AGPL-3.0-or-later
 *
 *  Free software under the GNU AGPL v3 or later. NETWORK COPYLEFT: run a
 *  modified version, even as a service, and you MUST offer its source.
 *
 *  Site           : https://vd171.ru
 *  Site           : https://vd.priv8.ru
 *  Site           : https://vd171.github.io/VD-Modules/
 *  Source         : https://github.com/VD171/VD-Installer
 *  GitHub         : @VD171 https://github.com/VD171
 *  XDA-Developers : @VD171 https://xdaforums.com/m/vd171.4699873/
 *  XDA thread     : https://xdaforums.com/t/VD-Installer.4809504/
 *  Telegram       : @VD_Priv8 https://t.me/VD_Priv8
 *  Channel        : @Priv8_VD https://t.me/Priv8_VD
 *  Discord        : @VD.Priv8 https://discord.com/users/1296831918989639721
 *  E-mail         : vd.priv8@pm.me
 * ======================================================================
 */
window.__I18N_EN = {
  app_title: "VD Installer",
  app_tagline: "Frictionless root sideload installer",

  nav_install: "Install",
  nav_options: "Options",
  nav_about: "About",
  nav_updates: "Updates",

  mode_label: "What are you installing?",
  mode_single: "Single APK",
  mode_single_hint: "One .apk file.",
  mode_batch: "Folder of APKs",
  mode_batch_hint: "A folder of independent .apk files, installed one by one.",
  mode_archive: "Split archive",
  mode_archive_hint: "A grouped bundle: .xapk, .apkm, .apks or .zip (base + splits).",
  mode_splitdir: "Split folder",
  mode_splitdir_hint: "A folder with the loose split .apk files of one app.",

  lbl_path_file: "APK path",
  lbl_path_folder: "Folder path",
  ph_path_file: "Tap to pick an APK",
  ph_path_folder: "Tap to pick a folder",
  btn_browse: "Browse",
  btn_install: "Install",
  btn_cancel: "Cancel",
  browse_title_file: "Select a file",
  browse_title_folder: "Select a folder",
  browse_up: "Up",
  browse_usefolder: "Use this folder",
  browse_empty: "Nothing installable here.",

  opt_source_head: "Install source",
  opt_spoof: "Show the Play Store as installer",
  opt_spoof_hint: "Sets installerPackageName so the app does not look sideloaded.",
  opt_spoof_pkg: "Installer package",
  opt_deepspoof: "Also spoof the initiator (packages.xml)",
  opt_deepspoof_hint: "Sets installInitiator and packageSource. Applies after the next reboot.",
  opt_spoof_existing: "Spoof an installed app's source",
  opt_spoof_existing_hint: "Make an already-installed app look Play-installed. Applies after the next reboot.",

  opt_verifier_head: "Play Protect verifier",
  opt_verifier: "Package verifier",
  verifier_restore: "Keep as it was (turn off only during install)",
  verifier_on: "Always on",
  verifier_off: "Always off",
  verifier_off_warn: "Leaving the verifier off is a stealth tell (a value where there was none). Use only if you know why.",
  verifier_residue_note: "A leftover Play Protect verifier setting is set. Restore it to the stock default for a cleaner footprint.",
  verifier_residue_fix: "Restore to stock",
  verifier_residue_confirm: "Restore the Play Protect verifier setting to the stock default?",
  opt_devverif: "Developer Verification",
  devverif_note: "Android Developer Verification is enforced by a separate service, not Play Protect. A root install is already exempt, so this toggle is best effort.",

  opt_flags_head: "Install flags",
  opt_grant: "Grant all runtime permissions",
  opt_test: "Allow test packages",
  opt_lowsdk: "Bypass low target SDK block",
  opt_user: "Target user",
  opt_system_head: "System apps",
  opt_system_hint: "Mount an installed app as a system app (systemless overlay, never touches /system). Its install-source is cleared to the system-app pattern (after reboot); use Verify to confirm each mount.",
  opt_system_priv: "Mount as privileged (priv-app)",
  opt_make_system: "Mount an installed app as system",
  opt_install_system: "Install as a system app",
  opt_install_system_hint: "The APK is copied to the system folder instead of installed, the system integrates it on the next reboot. A privileged (priv-app) mount of a raw APK has no permission allowlist, it is not installed, so install it first and use Mount an installed app as system for a privileged app.",
  opt_sysmount_verify: "Verify mounts",
  ui_sysmount_live: "This device can mount it instantly, no reboot (NoMount).",
  ui_sysmount_reboot: "It will be mounted after a reboot.",
  ui_sysmount_nonomount: "No mount metamodule found. Mounting an app as a system app needs one. Install NoMount for instant mounts where the kernel supports it, or Magic Mount or Hybrid Mount otherwise.",
  ui_sm_hma_ok: "Hidden in HMA-OSS",
  ui_sm_hma_warn: "Not hidden in HMA-OSS. Add it there to hide this app.",
  ui_sm_hma_noapp: "HMA-OSS not installed",
  ui_sm_collision: "This app is already mounted by ${tool}. Replace it?",
  ui_sm_busy: "Another system-app operation is in progress. Try again in a moment.",
  ui_mount_hide_note: "An app mounted as system is a tell. Hide it with HMA-OSS and its mount path with SUSFS.",
  ui_mount_hide_title: "Hide this system app",
  ui_mount_hide_body: "A system app you created is a tell. Hide the app itself with HMA-OSS so it does not show in app or root-detection lists, and hide the mount path and the overlay folder we create with SUSFS. VD Installer never touches your HMA-OSS or SUSFS setup, it only points you there, you make the change yourself.",
  ui_mount_hide_got: "Got it",

  hma_title: "Stay hidden",
  hma_text: "For stealth, consider hiding your root manager and sensitive apps with HMA-OSS, and the mounts and folders VD Installer creates with SUSFS. VD Installer never touches your HMA-OSS or SUSFS setup, open them and make the change yourself when you want to.",

  phase_starting: "Starting",
  phase_extracting: "Extracting",
  phase_installing: "Installing",
  phase_uninstalling: "Uninstalling",
  phase_done: "Done",
  msg_installed_ok: "Installed: ${pkg}",
  msg_installed_updated: "Updated an existing app.",
  msg_detail_source: "Source: installer ${installer}, initiating ${initiating}",
  msg_detail_deep: "Initiator set via packages.xml (applies after reboot).",
  msg_detail_apks: "APKs written: ${n}",
  msg_install_systemed: "Placed as a system app at ${loc}. The system installs it on the next reboot.",
  msg_installed_fail: "Install failed: ${msg}",
  hint_verifier: "Play Protect's verifier blocked it. In Options, set the verifier toggle to 'Keep as it was' so VD Installer turns it off for the install.",
  hint_downgrade: "This is an older version than the installed one. Android blocks an in-place downgrade, uninstall the current app first (this loses its data).",
  hint_storage: "Not enough storage. Free up some space and try again.",
  hint_signature: "The installed app is signed by a different key. Uninstall it first (this loses its data), then install this one.",
  hint_exists: "That package is already installed.",
  hint_lowsdk: "The app targets an SDK too old for this Android. Enable 'Bypass low target SDK block' in Options.",
  hint_invalid_apk: "The APK could not be parsed. It may be corrupt, or not a valid APK or split set for this mode.",
  opt_restore: "Restore original install-source",
  opt_restore_hint: "Review the backup history and restore a chosen point. The current state is snapshotted first, so it is reversible. Applies after the next reboot.",
  msg_restore_ok: "Install-source restored from backup, applies after the next reboot.",
  msg_restore_none: "No backup to restore.",
  msg_restore_fail: "Restore failed: ${msg}",
  restore_title: "Restore install-source",
  restore_modal_hint: "Pick a point to restore. The current packages.xml is snapshotted first, so this is reversible. Applies after the next reboot.",
  restore_confirm: "Restore selected",
  restore_kind_spoof: "spoof backup",
  restore_kind_prerestore: "undo point",
  restore_empty: "No backups yet.",
  app_pick_title: "Pick an app",
  app_filter: "Filter by package name",
  app_empty: "No apps found.",
  confirm_ok: "Confirm",
  confirm_spoof: "Spoof the install-source of ${pkg} to look Play-installed? This applies after the next reboot and can be reverted from Restore.",
  confirm_system: "Mount ${pkg} as a system app? It stays systemless (an overlay, never touching /system) and can be unmounted. Applies live or after the next reboot.",
  msg_spoof_ok: "Source spoofed for ${pkg}, applies after the next reboot.",
  msg_spoof_fail: "Could not spoof: ${msg}",
  msg_spoof_system: "That is a system app; a store installer on it would be a tell.",
  msg_system_ok_live: "${pkg} is now a system app (active now).",
  msg_system_ok_reboot: "${pkg} becomes a system app after the next reboot.",
  msg_system_fail: "Could not mount: ${msg}",
  sysmount_none: "No apps mounted as system.",
  sysmount_remove: "Unmount",
  about_activity_head: "Recent activity",
  about_activity_empty: "No activity yet.",
  msg_batch_done: "${ok} of ${total} installed",
  msg_need_path: "Enter a path first.",
  msg_cancelled: "Cancelled.",

  about_version: "Version",
  about_what: "VD Installer installs sideloaded APKs as root with no friction: no grant-su prompt, no terminal, no fighting Play Protect. Pick an APK and install.",
  about_features_head: "What it does",
  about_feat_modes: "Single APKs, a whole folder (batch), split archives (.xapk / .apkm / .apks / .zip) and loose split folders.",
  about_feat_verifier: "A 3-way Play Protect verifier toggle, so INSTALL_FAILED_VERIFICATION_FAILURE never blocks you.",
  about_feat_source: "Optional Play Store install-source, so apps do not look sideloaded.",
  about_feat_detached: "Detached installs with live progress, closing the WebUI never interrupts them.",
  about_license_head: "License",
  about_license: "GNU AGPL-3.0-or-later. Free software, run a modified version, even as a service, and you must offer its source.",
  about_trademarks: "Android, KernelSU, APatch, Magisk, Google Play and Play Protect belong to their respective owners. This project is independent and not affiliated with or endorsed by them.",
  about_credit: "Made by VD171. Generated with Claude.",
  about_seealso: "See also",
  about_contacts: "Contact",
  about_sib_copg: "global device fingerprint / Play Integrity spoofing, whole-device with per-app scope and a WebUI.",
  about_sib_vdbackup: "full app and data backup and restore as root, driven entirely from a WebUI.",
  about_sib_vddropbear: "a standalone rooted SSH daemon (Dropbear).",
  about_sib_vdgoogle: "your Google services (RCS, Wallet, Play Integrity attestations), read on your device with no internet.",
  about_sib_vdinfos: "a device method debugger that reads each item through every method that can read it and compares them side by side.",
  about_sib_vdliveupdate: "a flashless, incremental self-update engine embedded into KernelSU/APatch/Magisk modules.",
  about_sib_vdmodules: "our MMRL/WebUI-X module repository (install all of these from your root manager).",

  err_generic: "Something went wrong.",
  err_path: "File not found.",
  err_dir: "Folder not found.",
  err_no_apk: "No .apk found.",
  err_extract: "Could not extract the archive.",
  settings_theme: "Theme",
  opt_theme_auto: "System",
  opt_theme_dark: "Dark",
  opt_theme_light: "Light",
  ui_density: "Interface scale",
  ui_density_hint: "Drag to scale the whole interface. 100% is the default size."
};
