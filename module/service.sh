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
umask 022   # root managers run module scripts with umask 0: without this every file here is world-writable
# close what older versions left open: this module's two folders and the two it shares with VDBackup. No symlink
# is followed, nothing is opened up
find /data/adb/vdinstaller "$MODDIR" /data/adb/.vdverifier /data/adb/modules/vdsysmount \( -type f -o -type d \) -perm /022 -exec chmod go-w {} + 2>/dev/null

for _m in /data/adb/vdinstaller/.staging/*; do
  [ -e "$_m" ] || continue
  rm -rf "/data/local/tmp/.${_m##*/}" "$_m" 2>/dev/null
done
rm -rf /data/local/tmp/.sx7.* 2>/dev/null
# reap orphan scratch and stale pidfiles a SIGKILL left behind (nothing of ours runs yet at boot)
rm -rf /data/adb/vdinstaller/staging/* 2>/dev/null
rm -f /data/adb/vdinstaller/logs/*.pid /data/adb/vdinstaller/logs/*.start 2>/dev/null
# a lock taken before this boot has no living owner (its pid may be reused by now); one taken since belongs
# to another tool that is starting too, so it is left alone
_bt="$(sed -n 's/^btime //p' /proc/stat)"
for _lk in /data/adb/.vdsysmount.lock /data/adb/.vdpkgxml.lock /data/adb/.vdverifier.lock; do
  _lt="$(stat -c %Y "$_lk" 2>/dev/null)" || continue
  [ "$_lt" -lt "${_bt:-0}" ] && rm -f "$_lk/pid" && rmdir "$_lk" 2>/dev/null
done

sh "$MODDIR/scripts/helper.sh" sysmount-migrate >/dev/null 2>&1
sh "$MODDIR/scripts/helper.sh" sysmount-gc >/dev/null 2>&1
sh "$MODDIR/scripts/helper.sh" verifier-restore-boot >/dev/null 2>&1
rm -f /data/adb/vdinstaller/apply.busy 2>/dev/null

# VDLU flashless self-update on boot. Almost everything applies live, but sepolicy.rule is swapped in at boot.
# auto_on_reboot=0 means "do not look for updates at boot": one the user already asked for is still finished, or
# it would wait for a reboot forever. Runs detached so a slow source never blocks boot. The engine needs
# VDLU_DIR, MODULE_DIR and MODID in its env (it has no built-in defaults), so set them here.
VDLU_DIR=/data/adb/vdinstaller/vdlu
if [ -f "$MODDIR/vdlu/update.sh" ]; then
  if [ ! -f "$VDLU_DIR/config" ] && [ -f "$MODDIR/vdlu/config.default" ]; then
    mkdir -p "$VDLU_DIR"; cp -f "$MODDIR/vdlu/config.default" "$VDLU_DIR/config"; chmod 600 "$VDLU_DIR/config"
  fi
  # The config is created once, so a key added to config.default later never reaches an existing install.
  # Append only the missing ones, never touching a value that is there (nor auto_*, the user's choice). An
  # older widget could also save a config without source, which ends all updates. boot_retry_* keep trying until the
  # network is up, which at boot it never is on the first attempt.
  # The values are written here, not read from config.default: updates never replace vdlu/, so an install
  # that updates itself still has the old defaults.
  if [ -f "$VDLU_DIR/config" ]; then
    [ -n "$(tail -c 1 "$VDLU_DIR/config")" ] && echo >> "$VDLU_DIR/config"
    grep -q '^apply_busy_file=' "$VDLU_DIR/config" || echo 'apply_busy_file=/data/adb/vdinstaller/apply.busy' >> "$VDLU_DIR/config"
    for _kv in source=https://vd171.github.io/VD-Modules/VD-Installer channel=stable boot_retry_interval=30 boot_retry_minutes=1440; do
      grep -q "^${_kv%%=*}=" "$VDLU_DIR/config" || echo "$_kv" >> "$VDLU_DIR/config"
    done
  fi
  # the log grows by a few lines per boot and per retry: keep the recent part
  if [ "$(stat -c %s "$VDLU_DIR/boot.log" 2>/dev/null || echo 0)" -gt 65536 ]; then
    tail -c 32768 "$VDLU_DIR/boot.log" > "$VDLU_DIR/boot.log.t" && mv -f "$VDLU_DIR/boot.log.t" "$VDLU_DIR/boot.log"
  fi
  if grep '"reboot_pending":true' "$VDLU_DIR/journal.json" 2>/dev/null | grep -qv '"state":"ERROR"' \
     || grep -q '^auto_on_reboot=1' "$VDLU_DIR/config" 2>/dev/null; then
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
