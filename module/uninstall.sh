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

# Remove the module's runtime state. config.json and the update settings (vdlu/config) stay, so a reinstall
# remembers the user's choices. Apps this module installed are NEVER touched (they are real installs owned
# by the system, not by us).
MODDIR=${0%/*}; [ -f "$MODDIR/scripts/common.sh" ] || MODDIR=/data/adb/modules/vdinstaller   # run by a bare name
# An op killed mid-install cleans up at the next boot, in service.sh. That never runs again, so what it would do
# is done here: the hidden folders it left in /data/local/tmp go now, and the Play Protect verifier goes back to
# what it was once Android is up (the settings are out of reach this early), unless another tool still holds it.
for _m in /data/adb/vdinstaller/.staging/*; do
  [ -e "$_m" ] || continue
  rm -rf "/data/local/tmp/.${_m##*/}" "$_m" 2>/dev/null
done
if [ -s /data/adb/.vdverifier/snap ] && [ -f "$MODDIR/scripts/common.sh" ]; then
  . "$MODDIR/scripts/common.sh"   # read now: the files are gone by the time the wait ends
  # a lock from before this boot has no living owner, and would make the one attempt below give up
  _bt="$(sed -n 's/^btime //p' /proc/stat)"; _lt="$(stat -c %Y "$VFDIR.lock" 2>/dev/null)"
  [ -n "$_lt" ] && [ "$_lt" -lt "${_bt:-0}" ] && rm -f "$VFDIR.lock/pid" && rmdir "$VFDIR.lock" 2>/dev/null
  ( _n=0; until [ "$(getprop sys.boot_completed)" = 1 ] || [ "$_n" -ge 120 ]; do sleep 5; _n=$((_n+1)); done
    sleep 20; _n=0   # a few tries: Android may still refuse, or another tool may be about to let go
    while [ -s "$VFDIR/snap" ] && [ "$_n" -lt 6 ]; do verifier_release && break; sleep 10; _n=$((_n+1)); done
  ) </dev/null >/dev/null 2>&1 &
fi
rm -rf /data/adb/vdinstaller/logs /data/adb/vdinstaller/staging

VDLU_DIR=/data/adb/vdinstaller/vdlu
# >>> vdlu-uninstall >>>  (uninstall-lint: byte-identical to the canonical uninstall.sh)
# The update state belongs to this install, not to the user. Left behind, it keeps the rollback copies and the
# download cache on the device for good and hands a later install a transaction that is not its own. `config`
# holds the user's choices and stays.
# A state dir that is a link is left alone: what it points to is not this module's to empty.
case "${VDLU_DIR:-}" in
  /data/adb/?*/vdlu)
    if [ -d "$VDLU_DIR" ] && [ ! -L "$VDLU_DIR" ]; then
      for _v in "$VDLU_DIR"/* "$VDLU_DIR"/.[!.]* "$VDLU_DIR"/..?*; do
        [ -e "$_v" ] || [ -L "$_v" ] || continue
        [ "${_v##*/}" = config ] || rm -rf "$_v"
      done
    fi ;;
esac
# <<< vdlu-uninstall <<<
