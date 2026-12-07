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

# VDInstaller is LIVE-pure (WebUI + scripts + bundled binaries under the module dir; no mount,
# no Zygisk, no sepolicy), so there is no runtime daemon. The only boot work is the VDLU
# flashless self-update check: detached, backgrounded, and a no-op when no feed is reachable.
[ -x "$MODDIR/vdlu/update.sh" ] && setsid sh "$MODDIR/vdlu/update.sh" boot >/dev/null 2>&1 &
