#!/system/bin/sh
# ======================================================================
#  VD INSTALLER  ::  frictionless root sideload installer
#  Install sideload APKs as root (single/batch/split), no friction: KernelSU/APatch/Magisk WebUI.
#
#  Copyright (C) 2026  VD171
#  SPDX-License-Identifier: AGPL-3.0-or-later
#
#  Free software under the GNU AGPL v3 or later. NETWORK COPYLEFT: run a
#  modified version, even as a service, and you MUST offer its source.
#
#  Site           : https://vd171.ru
#  Site           : https://vd.priv8.ru
#  Site           : https://vd171.github.io/VD-Modules/
#  Source         : https://github.com/VD171/VD-Installer
#  GitHub         : @VD171 https://github.com/VD171
#  XDA-Developers : @VD171 https://xdaforums.com/m/vd171.4699873/
#  XDA thread     : https://xdaforums.com/t/VD-Installer.4809504/
#  Telegram       : @VD_Priv8 https://t.me/VD_Priv8
#  Channel        : @Priv8_VD https://t.me/Priv8_VD
#  Discord        : @VD.Priv8 https://discord.com/users/1296831918989639721
#  E-mail         : vd.priv8@pm.me
# ======================================================================
MODDIR=${0%/*}

for _m in /data/adb/vdinstaller/.staging/*; do
  [ -e "$_m" ] || continue
  rm -rf "/data/local/tmp/.${_m##*/}" "$_m" 2>/dev/null
done
rm -rf /data/local/tmp/.sx7.* 2>/dev/null
# reap orphan scratch and stale pidfiles a SIGKILL left behind (nothing of ours runs yet at boot)
rm -rf /data/adb/vdinstaller/staging/* 2>/dev/null
rm -f /data/adb/vdinstaller/logs/*.pid 2>/dev/null
rmdir /data/adb/.vdsysmount.lock 2>/dev/null

sh "$MODDIR/scripts/helper.sh" sysmount-migrate >/dev/null 2>&1
sh "$MODDIR/scripts/helper.sh" sysmount-gc >/dev/null 2>&1
sh "$MODDIR/scripts/helper.sh" verifier-restore-boot >/dev/null 2>&1
rm -f /data/adb/vdinstaller/apply.busy 2>/dev/null

# VDLU flashless self-update on boot. VDInstaller is LIVE-pure (no Zygisk, no overlay, no sepolicy),
# so the update applies live with nothing to swap. Seed the config if missing, bail unless
# auto_on_reboot=1, run detached so a slow or unreachable source never blocks boot. The engine needs
# VDLU_DIR, MODULE_DIR and MODID in its env (it has no built-in defaults), so set them here.
VDLU_DIR=/data/adb/vdinstaller/vdlu
if [ -f "$MODDIR/vdlu/update.sh" ]; then
  if [ ! -f "$VDLU_DIR/config" ] && [ -f "$MODDIR/vdlu/config.default" ]; then
    mkdir -p "$VDLU_DIR"; cp -f "$MODDIR/vdlu/config.default" "$VDLU_DIR/config"; chmod 600 "$VDLU_DIR/config"
  fi
  if [ -f "$VDLU_DIR/config" ] && ! grep -q '^apply_busy_file=' "$VDLU_DIR/config" 2>/dev/null; then
    printf 'apply_busy_file=/data/adb/vdinstaller/apply.busy\n' >> "$VDLU_DIR/config"
  fi
  if grep -q '^auto_on_reboot=1' "$VDLU_DIR/config" 2>/dev/null; then
    case "$(getprop ro.product.cpu.abi)" in
      arm64-v8a) VBINABI=arm64-v8a ;; armeabi-v7a) VBINABI=armeabi-v7a ;;
      x86_64) VBINABI=x86_64 ;; x86) VBINABI=x86 ;; *) VBINABI=arm64-v8a ;;
    esac
    setsid nohup sh -c '
      BA="$3"
      export PATH="$1/bin/$BA:/system/bin:/system/xbin:$PATH"
      export LD_LIBRARY_PATH="$1/bin/$BA/lib:${LD_LIBRARY_PATH:-}"
      export VDLU_DIR="$2" MODULE_DIR="$1" MODID=vdinstaller
      sh "$1/vdlu/update.sh" boot
    ' sh "$MODDIR" "$VDLU_DIR" "$VBINABI" >>"$VDLU_DIR/boot.log" 2>&1 &
  fi
fi
