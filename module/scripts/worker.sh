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

# Heavy install engine. Runs detached (setsid from helper.sh), writes progress to
# $LOGS/progress-$OPID.json and a final done:true result there. POSIX sh, no bashisms.

MODDIR=${0%/*}; MODDIR=${MODDIR%/scripts}
. "$MODDIR/scripts/common.sh"

VERB="$1"; OPID="$2"; ARGS_B64="$3"
case "$OPID" in ''|*[!A-Za-z0-9._-]*) OPID="op-$$-$(date +%s)" ;; esac
ARGS="$(printf '%s' "$ARGS_B64" | base64 -d 2>/dev/null)"
[ -n "$ARGS" ] || ARGS='{}'

# move the worker's own pgid to the cgroup root so the app-freezer / phantom-killer cannot
# freeze a detached install when the manager goes to cache.
echo $$ > /sys/fs/cgroup/cgroup.procs 2>/dev/null || true

# Survive Android's low-memory killer during a detached install: lower its own oom score (children
# inherit it) and hold a best-effort wakelock. SIGKILL cannot be trapped, but the low oom score makes
# the LMK pick something else first. Both are released on exit.
echo -1000 > /proc/$$/oom_score_adj 2>/dev/null || true
echo "vdinstaller_$OPID" > /sys/power/wake_lock 2>/dev/null || true
APPLY_BUSY="$STATE/apply.busy"
_release_wakelock() { echo "vdinstaller_$OPID" > /sys/power/wake_unlock 2>/dev/null || true; }
# Single global cleanup on every exit path (clean exit plus TERM/INT/HUP routed here): release the
# wakelock, restore the verifier and clear its crash-recovery snapshot, reap all staging, and drop the
# VDLU apply-busy marker unless another op is still live (a dead op's pid self-heals).
cleanup() {
  trap '' TERM INT HUP   # cancel signals both the group and the pid: the second one must not cut this short
  _release_wakelock; _lock_free "$VFDIR.lock"; verifier_finish; devverif_finish
  _sysmount_unlock; _pkgxml_unlock   # only if this op owns them: an install takes them in a subshell, unseen here
  _stage_free_all
  # an op that dies before its own result still ends for the UI, and leaves no half-written pm session
  if [ "${_FIN:-0}" != 1 ]; then
    # an install runs in a subshell, so what it created is known here only through these per-op records
    while IFS= read -r _sr; do case "$_sr" in /data/local/tmp/.?*) _stage_free "$_sr" ;; esac; done 2>/dev/null < "$STAGING/roots.$OPID"
    _md="$(cat "$STAGING/mount.$OPID" 2>/dev/null)"
    case "$_md" in *..*) : ;; "$SMMOD"/system/app/?*|"$SMMOD"/system/priv-app/?*) rm -rf "$_md"; audit "partial mount removed $_md" ;; esac
    _cs="$(cat "$STAGING/session.$OPID" 2>/dev/null)"; [ -n "$_cs" ] && fw pm install-abandon "$_cs" >/dev/null 2>&1
    if [ "${_SIG:-0}" = 1 ]; then audit "op $OPID ($VERB) cancelled"; finish_prog false 100 done '"error":"ERR_CANCELLED","message":"cancelled"'
    else finish_prog false 100 done '"error":"ERR_VANISHED","message":""'; fi
  fi
  [ -n "$STAGING" ] && [ -n "$OPID" ] && rm -rf "$STAGING"/*."$OPID" "$STAGING"/*."$OPID".* 2>/dev/null
  rm -f "$LOGS/$OPID.pid" "$LOGS/$OPID.start"
  _ab=0
  for _pf in "$LOGS"/*.pid; do
    [ -e "$_pf" ] || continue
    _pp="$(cat "$_pf" 2>/dev/null)"; [ -n "$_pp" ] || continue
    kill -0 "$_pp" 2>/dev/null || continue
    # PID-reuse guard: the live pid must still be THIS op's worker (opid in cmdline). Read cmdline
    # DETACHED with a ~3s timeout, since a D-state sibling makes the read block and ignore signals; a
    # direct read would hang cleanup forever. On timeout treat the sibling as live (keep apply.busy
    # deferred, conservative). Use .t+mv so the wait-loop never sees a half-written file.
    _oid="$(basename "$_pf" .pid)"
    _abf="$LOGS/.abchk.$OPID.$_pp"; rm -f "$_abf" "$_abf.t"
    ( { if tr '\0' ' ' < "/proc/$_pp/cmdline" 2>/dev/null | grep -qF "$_oid"; then echo 1; else echo 0; fi; } > "$_abf.t" && mv -f "$_abf.t" "$_abf" 2>/dev/null ) & _abp=$!
    _abw=0; while [ ! -f "$_abf" ] && kill -0 "$_abp" 2>/dev/null; do sleep 0.2; _abw=$((_abw+1)); [ "$_abw" -ge 15 ] && break; done
    if [ ! -f "$_abf" ]; then kill -9 "$_abp" 2>/dev/null; rm -f "$_abf" "$_abf.t"; _ab=1; break; fi
    _abr="$(cat "$_abf" 2>/dev/null)"; rm -f "$_abf"
    [ "$_abr" = 1 ] && { _ab=1; break; }
  done
  [ "$_ab" = 0 ] && rm -f "$APPLY_BUSY"
}
trap cleanup EXIT
trap '_SIG=1; exit 143' TERM
trap '_SIG=1; exit 130' INT
trap '_SIG=1; exit 129' HUP
# Who this op is, for the UI and for a cancel. Start time first: a pid file never stands without it.
_pid_start $$ > "$LOGS/$OPID.start.t" 2>/dev/null; mv -f "$LOGS/$OPID.start.t" "$LOGS/$OPID.start"; echo $$ > "$LOGS/$OPID.pid"

set_prog() { # <percent> <phase> <item> <done-bool>
  printf '{"opid":"%s","verb":"%s","percent":%s,"phase":"%s","item":"%s","done":%s}\n' \
    "$OPID" "$(jstr "$VERB")" "$1" "$(jstr "$2")" "$(jstr "$3")" "$4" > "$LOGS/progress-$OPID.json.tmp" 2>/dev/null
  mv -f "$LOGS/progress-$OPID.json.tmp" "$LOGS/progress-$OPID.json" 2>/dev/null
}
finish_prog() { # <ok-bool> <percent> <phase> <extra-json>
  _FIN=1
  # one argument: the results of a big batch are too long for the printf program
  printf '%s\n' "{\"opid\":\"$OPID\",\"verb\":\"$(jstr "$VERB")\",\"percent\":$2,\"phase\":\"$(jstr "$3")\",\"ok\":$1,\"done\":true${4:+,$4}}" > "$LOGS/progress-$OPID.json.tmp" 2>/dev/null
  mv -f "$LOGS/progress-$OPID.json.tmp" "$LOGS/progress-$OPID.json" 2>/dev/null
}

# --- per-op override, else config.json ----------------------------------
# Per-op argument first, then the saved option.
arg_or_cfg() { _v="$(jget "$ARGS" "$1")"; case "$_v" in ""|null) cfg "$1" ;; *) printf '%s' "$_v" ;; esac; }

# --- pm install flags (toggles) -----------------------------------------
pm_install_flags() {
  _f="-r"
  [ "$(arg_or_cfg .allow_test)" = true ] && _f="$_f -t"
  [ "$(arg_or_cfg .grant_all_perms)" = true ] && _f="$_f -g"
  if [ "$(arg_or_cfg .bypass_low_target_sdk)" = true ]; then
    fw pm install-create --help 2>&1 | grep -q 'bypass-low-target-sdk-block' && _f="$_f --bypass-low-target-sdk-block"
  fi
  printf '%s' "$_f"
}
# Never `printf -- ...`: on Android 11 it prints just "--", and the option is lost without an error.
user_flag() { _u="$(arg_or_cfg .target_user)"; case "$_u" in ''|null|*[!0-9]*) _u=0 ;; esac; printf '%s' "--user $_u"; }
# Installed APK paths of a package. `pm path` without --user answers for user 0 only, so an app that lives in
# another profile looked not installed. The target user first, then any other: packages.xml and a system mount
# are shared by all of them.
pkg_paths() {   # <pkg>; rc 1 = not installed for anyone
  _ppt="$(user_flag)"; _ppt="${_ppt#--user }"
  for _ppu in "$_ppt" $(fw pm list users 2>/dev/null | sed -n 's/.*UserInfo{\([0-9][0-9]*\):.*/\1/p'); do
    _ppl="$(fw pm path --user "$_ppu" "$1" 2>/dev/null | sed -n 's/^package://p')"
    [ -n "$_ppl" ] && { printf '%s\n' "$_ppl"; return 0; }
  done
  return 1
}
# Install-source: present the source as the Play Store (installerPackageName) at install time via
# install-create -i. pm set-installer is rejected for uid 0, so it must be the session installer.
installer_flag() {
  _sp="$(arg_or_cfg .spoof_installer)"; case "$_sp" in true|false) ;; *) _sp=true ;; esac
  [ "$_sp" = true ] || return 0
  _ip="$(arg_or_cfg .spoof_installer_pkg)"; { [ -z "$_ip" ] || [ "$_ip" = null ]; } && _ip=com.android.vending
  valid_pkg "$_ip" || _ip=com.android.vending
  printf '%s' "-i $_ip"
}

# --- Play Protect package verifier: 3-mode toggle -----------------------
# restore (default): turn off around the install, restore the EXACT prior state (delete when it was
# absent: a 0/1 where there was none is itself a stealth tell). always_on / always_off: force and
# persist. Canonical knobs: verifier_verify_adb_installs + package_verifier_user_consent (NOT
# package_verifier_enable, which the fleet health check reads as a fidelity signal).
VMODE=""; V_HELD=""
# The worker's own stdout/stderr are a log under /data/adb, which system_server may not touch: a `settings`
# or `pm` call that inherits either one fails ("Failed transaction"). Every call must redirect BOTH.
verifier_apply() {
  VMODE="$(arg_or_cfg .verifier_mode)"; case "$VMODE" in always_on|always_off|restore) ;; *) VMODE=restore ;; esac
  # V_HELD is set first: a cancel may land in the middle. A refusal is not fatal, the install goes on with
  # the verifier as it is and fails with its own message if that blocks it.
  _vrc=0
  case "$VMODE" in
    restore)    V_HELD=1; verifier_hold "vdi-$OPID" || _vrc=1 ;;
    always_on)  verifier_keep 1 1 || _vrc=1 ;;
    always_off) verifier_keep 0 -1 || _vrc=1 ;;
  esac
  [ "$_vrc" = 0 ] || audit "verifier NOT changed: Android refused, or the state is busy"
  audit "verifier mode=$VMODE now adb=$(_vf_get verifier_verify_adb_installs) consent=$(_vf_get package_verifier_user_consent)"
}
verifier_finish() {
  [ -n "$V_HELD" ] || return 0
  verifier_release "vdi-$OPID" || { [ -s "$VFDIR/snap" ] && ! _vf_held && audit "verifier NOT restored yet: kept for the next sweep"; }
  V_HELD=""
}

# --- Android Developer Verification (2026) ------------------------------
# HONEST: the enforcement is a separate "Android Developer Verifier" service, NOT Play Protect, and
# has no confirmed clean on-device knob. Crucially, a root `pm install` IS the ADB-equivalent path
# that the policy exempts, so this module already sidesteps it for free. devverif stays best-effort:
# it applies a knob only if a real one is ever wired here, and always audits the reality. Never fake
# a toggle that does nothing.
devverif_apply() {
  DVMODE="$(arg_or_cfg .devverif_mode)"; case "$DVMODE" in always_on|always_off|restore) ;; *) DVMODE=restore ;; esac
  audit "devverif mode=$DVMODE (root pm install is ADB-exempt from Developer Verification; no separate knob applied)"
}
devverif_finish() { :; }

# --- install-source via packages.xml (uid-0-safe) -----------------------
# pm set-installer is refused for uid 0 (SecurityException) and pm install -i is not reliable under root,
# so the install source is written straight into /data/system/packages.xml (ABX-aware via xml_edit,
# backed up, atomic; applies after the next reboot). "store" strips then re-inserts installer+initiator
# (works even when the attributes are absent) to look Play-installed; "clear" strips installer/initiator/
# originator to the system-app pattern (packageSource 0). The <package> element is global: this applies
# to every user.
# Every read-edit-write of packages.xml runs under one lock, or two concurrent ops would each write back
# their own copy and the last one would silently drop the other's change. Shared with the other tools.
PXLOCK=/data/adb/.vdpkgxml.lock
_pkgxml_lock()   { _lock_take "$PXLOCK" 375; }   # up to 75 s
_pkgxml_unlock() { _lock_free "$PXLOCK"; }
install_source_set() {   # <pkg> <clear|store> [installer-pkg]
  _pkgxml_lock || { audit "install-source $2 failed, packages.xml busy $1"; return 1; }
  _install_source_edit "$@"; _isr=$?
  _pkgxml_unlock; return $_isr
}
_install_source_edit() {   # <pkg> <clear|store> [installer-pkg]
  _p="$1"; _ism="$2"; _iip="${3:-com.android.vending}"; _f=/data/system/packages.xml
  [ -f "$_f" ] || { audit "install-source no packages.xml $_p"; return 1; }
  valid_pkg "$_iip" || _iip=com.android.vending
  # escape the package/installer names for the grep/sed MATCH contexts (a literal '.' must not act as the
  # regex any-char and alias a different package); the sed replacement side keeps the plain names.
  _pre="$(printf '%s' "$_p" | sed 's/\./\\./g')"; _iipre="$(printf '%s' "$_iip" | sed 's/\./\\./g')"
  _isold=""
  _ise() {
    grep -q "<package name=\"$_pre\" " "$1" || return 1
    _isold="$(grep -oE "<package name=\"$_pre\"[^>]*" "$1" | head -1 | grep -oE '(installer|installInitiator|installOriginator)="[^"]*"' | tr '\n' ' ')"
    if [ "$_ism" = clear ]; then
      sed "/<package name=\"$_pre\" /{s/ installer=\"[^\"]*\"//; s/ installInitiator=\"[^\"]*\"//; s/ installOriginator=\"[^\"]*\"//; s/ installerUid=\"[^\"]*\"//; s/ packageSource=\"[^\"]*\"//; s/<package name=\"$_pre\" /<package name=\"$_p\" packageSource=\"0\" /;}" "$1" > "$2" 2>/dev/null
    else
      sed "/<package name=\"$_pre\" /{s/ installer=\"[^\"]*\"//; s/ installInitiator=\"[^\"]*\"//; s/ installOriginator=\"[^\"]*\"//; s/ installerUid=\"[^\"]*\"//; s/ packageSource=\"[^\"]*\"//; s/<package name=\"$_pre\" /<package name=\"$_p\" installer=\"$_iip\" installInitiator=\"$_iip\" packageSource=\"0\" /;}" "$1" > "$2" 2>/dev/null
    fi
  }
  _isv() {
    if [ "$_ism" = clear ]; then
      ! grep "<package name=\"$_pre\" " "$1" | grep -qE '(installer|installInitiator|installOriginator|installerUid)="'
    else
      grep "<package name=\"$_pre\" " "$1" | grep -q "installer=\"$_iipre\"" && grep "<package name=\"$_pre\" " "$1" | grep -q "installInitiator=\"$_iipre\""
    fi
  }
  if xml_edit "$_f" _ise '<package name=' _isv "$STATE/pkgxml_backups"; then
    audit "install-source $_ism $_p old=[${_isold:-none}] backup=$XMLEDIT_BAK (applies after reboot)"; return 0
  fi
  audit "install-source $_ism failed, live untouched $_p"; return 1
}
VIS_INST=""; VIS_INIT=""
verify_install_source() {   # <pkg>; readback into VIS_INST/VIS_INIT, also audited
  _ivs="$(dumpsys package "$1" 2>/dev/null | grep -E 'Package \[|nstallerPackageName=|nitiatingPackageName=')"   # the whole text passes 2 MB for some apps
  VIS_INST="$(printf '%s' "$_ivs" | sed -n 's/.*installerPackageName=\([^ ,}]*\).*/\1/p' | head -1)"
  VIS_INIT="$(printf '%s' "$_ivs" | sed -n 's/.*[iI]nitiatingPackageName=\([^ ,}]*\).*/\1/p' | head -1)"
  # Android 11 does not print it in dumpsys: "none" would be wrong
  [ -n "$VIS_INST" ] || VIS_INST="$(fw pm list packages -i "$1" 2>/dev/null | sed -n "s/^package:$(printf '%s' "$1" | sed 's/\./\\./g')  *installer=//p" | grep -vx null | head -1)"
  [ -n "$VIS_INIT" ] || case "$_ivs" in *nitiatingPackageName*) ;; *) VIS_INIT=- ;; esac   # not printed is not "none"
  audit "install-source $1 installer=${VIS_INST:-none} initiating=${VIS_INIT:-none}"
}

# --- package detection (fresh installs) ---------------------------------
PKGS_BEFORE="$STAGING/pkgs.before.$OPID"
snap_before() { pm list packages 2>/dev/null | sed 's/^package://' | sort > "$PKGS_BEFORE"; }
detect_pkg() { _a="$STAGING/pkgs.after.$OPID"; pm list packages 2>/dev/null | sed 's/^package://' | sort > "$_a"
  grep -vxF -f "$PKGS_BEFORE" "$_a" 2>/dev/null | head -1; rm -f "$_a"; }

# Read <manifest package="..."> from an APK's binary AndroidManifest.xml, user-side, no bundled tool:
# a minimal AXML reader (string pool + first START_TAG) in awk. Names the app in the UPDATE case, where
# the pm-list before/after diff is empty because the package already existed.
apk_pkgname() {   # <apk>
  [ -f "$1" ] || return 0
  unzip -p "$1" AndroidManifest.xml 2>/dev/null | od -An -v -tu1 2>/dev/null | awk '
    { for(i=1;i<=NF;i++) b[n++]=$i }
    function u16(p){ return b[p]+b[p+1]*256 }
    function u32(p){ return b[p]+b[p+1]*256+b[p+2]*65536+b[p+3]*16777216 }
    function rdstr(sp,  adv,bl,j,s,m){
      if(poolUtf8){
        adv=(b[sp]>=128)?2:1; sp+=adv
        if(b[sp]>=128){ bl=(b[sp]-128)*256+b[sp+1]; adv=2 } else { bl=b[sp]; adv=1 }
        sp+=adv; if(bl>N)return ""; s=""; for(j=0;j<bl;j++) s=s sprintf("%c",b[sp+j]); return s
      } else {
        m=u16(sp); if(m>=32768){ sp+=2; m=(m-32768)*65536+u16(sp) }
        sp+=2; if(m>N)return ""; s=""; for(j=0;j<m;j++) s=s sprintf("%c",b[sp+2*j]); return s
      }
    }
    END{
      N=n; ps=8; stringCount=u32(ps+8); flags=u32(ps+16); poolUtf8=(int(flags/256)%2==1)
      stringsStart=u32(ps+20); offArr=ps+u16(ps+2)
      if(stringsStart>N || offArr+stringCount*4>N) exit
      for(i=0;i<stringCount;i++){ so=ps+stringsStart+u32(offArr+i*4); if(so>=N) continue; str[i]=rdstr(so) }
      pos=ps+u32(ps+4)
      while(pos<N-8){
        ct=u16(pos); cs=u32(pos+4); if(cs<=0) break
        if(ct==258){
          attrStart=u16(pos+24); attrCount=u16(pos+28); ab=pos+16+attrStart
          for(k=0;k<attrCount;k++){ ap=ab+k*20
            if(str[u32(ap+4)]=="package"){ rv=u32(ap+8); print (rv!=4294967295)?str[rv]:str[u32(ap+16)]; exit } }
          break
        }
        pos+=cs
      }
    }' 2>/dev/null
}

# List the <uses-permission> names an APK declares, read from its binary AndroidManifest.xml via the same
# AXML reader. Used to emit the priv-app allowlist when installing a FRESH APK as a system app: the app is
# not installed yet, so dumpsys cannot be queried for its permissions (the manifest is the only source).
apk_perms() {   # <apk>
  [ -f "$1" ] || return 0
  unzip -p "$1" AndroidManifest.xml 2>/dev/null | od -An -v -tu1 2>/dev/null | awk '
    { for(i=1;i<=NF;i++) b[n++]=$i }
    function u16(p){ return b[p]+b[p+1]*256 }
    function u32(p){ return b[p]+b[p+1]*256+b[p+2]*65536+b[p+3]*16777216 }
    function rdstr(sp,  adv,bl,j,s,m){
      if(poolUtf8){
        adv=(b[sp]>=128)?2:1; sp+=adv
        if(b[sp]>=128){ bl=(b[sp]-128)*256+b[sp+1]; adv=2 } else { bl=b[sp]; adv=1 }
        sp+=adv; if(bl>N)return ""; s=""; for(j=0;j<bl;j++) s=s sprintf("%c",b[sp+j]); return s
      } else {
        m=u16(sp); if(m>=32768){ sp+=2; m=(m-32768)*65536+u16(sp) }
        sp+=2; if(m>N)return ""; s=""; for(j=0;j<m;j++) s=s sprintf("%c",b[sp+2*j]); return s
      }
    }
    END{
      N=n; ps=8; stringCount=u32(ps+8); flags=u32(ps+16); poolUtf8=(int(flags/256)%2==1)
      stringsStart=u32(ps+20); offArr=ps+u16(ps+2)
      if(stringsStart>N || offArr+stringCount*4>N) exit
      for(i=0;i<stringCount;i++){ so=ps+stringsStart+u32(offArr+i*4); if(so>=N) continue; str[i]=rdstr(so) }
      pos=ps+u32(ps+4)
      while(pos<N-8){
        ct=u16(pos); cs=u32(pos+4); if(cs<=0) break
        if(ct==258 && str[u32(pos+20)] ~ /^uses-permission/){
          attrStart=u16(pos+24); attrCount=u16(pos+28); ab=pos+16+attrStart
          for(k=0;k<attrCount;k++){ ap=ab+k*20
            if(str[u32(ap+4)]=="name"){ rv=u32(ap+8); print (rv!=4294967295)?str[rv]:str[u32(ap+16)]; break } }
        }
        pos+=cs
      }
    }' 2>/dev/null
}

# --- the session install of one app (base + optional splits) ------------
INSTALL_MSG=""
install_apks() {   # <apk...>  installs as ONE package; 0 = Success
  INSTALL_MSG=""
  SESSION="$(fw pm install-create $(pm_install_flags) $(installer_flag) $(user_flag) 2>/dev/null | sed -n 's/.*\[\([0-9]*\)\].*/\1/p')"
  [ -n "$SESSION" ] || { INSTALL_MSG="install-create failed"; return 1; }
  echo "$SESSION" > "$STAGING/session.$OPID" 2>/dev/null
  # pm runs as system_server, which SELinux bars from reading the staging dir or /sdcard; it can read
  # /data/local/tmp (shell_data_file). Stage each apk there, install-write from it, then wipe.
  _stage_new || { INSTALL_MSG="cannot create /data/local/tmp staging"; fw pm install-abandon "$SESSION" >/dev/null 2>&1; return 1; }
  _wtmp="$STAGE_NEW"; echo "$_wtmp" >> "$STAGING/roots.$OPID"
  _n=0
  for _apk in "$@"; do
    [ -f "$_apk" ] || continue
    _st="$_wtmp/s$_n.apk"
    cp "$_apk" "$_st" 2>/dev/null || { INSTALL_MSG="staging copy failed: $(basename "$_apk")"; fw pm install-abandon "$SESSION" >/dev/null 2>&1; _stage_free "$_wtmp"; return 1; }
    restorecon "$_st" 2>/dev/null
    if _werr="$(fw pm install-write "$SESSION" "s$_n" "$_st" 2>&1)"; then :; else
      INSTALL_MSG="install-write failed: $(basename "$_apk")${_werr:+: $(printf '%s' "$_werr" | tr '\n' ' ' | sed 's/  */ /g')}"
      fw pm install-abandon "$SESSION" >/dev/null 2>&1; _stage_free "$_wtmp"; return 1
    fi
    _n=$((_n+1))
  done
  _stage_free "$_wtmp"
  [ "$_n" -gt 0 ] || { INSTALL_MSG="no apk to write"; fw pm install-abandon "$SESSION" >/dev/null 2>&1; return 1; }
  CMT="$(fw pm install-commit "$SESSION" 2>&1)"
  case "$CMT" in *Success*) return 0 ;; *) INSTALL_MSG="$(printf '%s' "$CMT" | tr '\n' ' ' | sed 's/  */ /g')"; return 1 ;; esac
}
# Map a pm failure message to an actionable hint code the WebUI localizes (empty = none).
install_hint() {
  case "$INSTALL_MSG" in
    *VERIFICATION_FAILURE*|*erification*) echo verifier ;;
    *VERSION_DOWNGRADE*) echo downgrade ;;
    *INSUFFICIENT_STORAGE*|*"No space"*) echo storage ;;
    *UPDATE_INCOMPATIBLE*|*INCONSISTENT_CERTIFICATES*|*"signatures do not match"*) echo signature ;;
    *ALREADY_EXISTS*) echo exists ;;
    *NO_MATCHING_ABIS*|*CPU_ABI_INCOMPATIBLE*) echo abi ;;
    *OLDER_SDK*|*"equires newer"*|*"equires a newer"*) echo newer_android ;;   # its minSdk is above this Android, the bypass is no help
    *DEPRECATED_SDK_VERSION*) echo lowsdk ;;
    *INVALID_APK*|*PARSE_FAILED*|*"Failed to parse"*|*"Scanning Failed"*) echo invalid_apk ;;
    *) echo "" ;;
  esac
}
# install one app + post-install source handling + audit. echoes a result object (no braces).
# Copy an app's APK(s) into the system-mount overlay instead of pm-installing: a system app is never
# installed, it is placed under /system and the system integrates it on reboot. Echoes a result object.
_mount_apks() {   # <apk...>
  _msub=app; [ "$(jget "$ARGS" '.sys_priv')" = true ] && _msub=priv-app
  # The folder is the package name: the list, the hide check and Verify mounts all look the app up by it.
  _mpkg="$(jget "$ARGS" '.package')"; valid_pkg "$_mpkg" || _mpkg="$(apk_pkgname "$1")"
  if valid_pkg "$_mpkg"; then _mfolder="$_mpkg"
  else   # tr, not sed: a file name may hold a line break, and sed would let it through
    _mfolder="$(printf '%s' "${1##*/}" | tr -c 'A-Za-z0-9._-' '_' | sed -e 's/\.[Aa][Pp][Kk]$//' -e 's/^[._]*//')"; [ -n "$_mfolder" ] || _mfolder="app-$OPID"
  fi
  # a system app is copied, not parsed by pm: at least it has to be a zip
  for _ma in "$@"; do [ "$(head -c2 "$_ma" 2>/dev/null)" = PK ] || { printf '{"ok":false,"message":"not an APK: %s"}' "$(jstr "${_ma##*/}")"; return 1; }; done
  _sysmount_lock || { printf '{"ok":false,"code":"ERR_BUSY","message":"sysmount busy"}'; return 1; }
  if [ "$(jget "$ARGS" '.force')" != true ] && _mcol="$(_sysmount_collision "$_mfolder")"; then
    _sysmount_unlock; printf '{"ok":false,"code":"ERR_ALREADY_MOUNTED","by":"%s","sub":"%s"}' "${_mcol%% *}" "${_mcol##* }"; return 1
  fi
  _mmm="$SMMOD"; _mdir="$_mmm/system/$_msub/$_mfolder"
  _sysmount_seed
  [ -d "$_mdir" ] || echo "$_mdir" > "$STAGING/mount.$OPID"   # new: a cancel before it is complete removes it
  mkdir -p "$_mdir" || { _sysmount_unlock; printf '{"ok":false,"message":"cannot create mount dir"}'; return 1; }
  _mn=0
  for _ma in "$@"; do   # a name the mount tools can take: no line break, never hidden, always .apk
    _mb="$(printf '%s' "${_ma##*/}" | tr -c 'A-Za-z0-9._-' '_' | sed -e 's/\.[Aa][Pp][Kk]$//' -e 's/^[._]*//')"; [ -n "$_mb" ] || _mb="split$_mn"
    [ -f "$_ma" ] && cp -f "$_ma" "$_mdir/$_mb.apk" 2>/dev/null && _mn=$((_mn+1))
  done
  [ "$_mn" -gt 0 ] || { rm -rf "$_mdir"; _sysmount_unlock; printf '{"ok":false,"message":"no apk to mount"}'; return 1; }
  _sysmount_meta "$_msub" "$_mfolder"; rm -f "$STAGING/mount.$OPID"
  if [ "$_msub" = priv-app ]; then
    _ppkg="$(apk_pkgname "$1")"; valid_pkg "$_ppkg" || _ppkg="$_mpkg"; valid_pkg "$_ppkg" || _ppkg=""
    if [ -n "$_ppkg" ]; then
      _ppd="$_mmm/system/etc/permissions"; mkdir -p "$_ppd"
      { printf '<?xml version="1.0" encoding="utf-8"?>\n<permissions>\n    <privapp-permissions package="%s">\n' "$_ppkg"
        apk_perms "$1" | grep '^android\.permission\.' | sort -u \
          | while IFS= read -r _pp; do printf '        <permission name="%s"/>\n' "$_pp"; done
        printf '    </privapp-permissions>\n</permissions>\n'; } > "$_ppd/privapp-permissions-$_ppkg.xml" 2>/dev/null
    fi
  fi
  chmod 0755 "$_mmm" "$_mmm/system" "$_mmm/system/$_msub" "$_mdir" 2>/dev/null
  chmod 0644 "$_mdir"/*.apk 2>/dev/null
  find "$_mmm" -exec chown 0:0 {} + 2>/dev/null; restorecon -R "$_mmm" 2>/dev/null
  chcon -R u:object_r:system_file:s0 "$_mmm/system" 2>/dev/null
  _clpkg="$_mpkg"; valid_pkg "$_clpkg" || _clpkg="$(apk_pkgname "$1")"
  valid_pkg "$_clpkg" && pkg_paths "$_clpkg" >/dev/null && install_source_set "$_clpkg" clear >/dev/null 2>&1
  _mlive=false
  if command -v nm >/dev/null 2>&1 && { [ -e /data/adb/ksud ] || [ -d /data/adb/ksu ]; }; then
    _mok=1
    for _mapk in "$_mdir"/*.apk; do [ -f "$_mapk" ] || continue
      nm rule add "/system/$_msub/$_mfolder/$(basename "$_mapk")" "$_mapk" >/dev/null 2>&1 || _mok=0
    done
    [ "$_mok" = 1 ] && _mlive=true
  fi
  _sysmount_unlock
  audit "install-as-system $_mfolder sub=$_msub apks=$_mn live=$_mlive (integrated on reboot)"
  printf '{"ok":true,"systemed":true,"hide_hint":true,"location":"/system/%s/%s","live":%s,"apks":%s,"reboot_needed":%s}' "$_msub" "$(jstr "$_mfolder")" "$_mlive" "$_mn" "$([ "$_mlive" = true ] && echo false || echo true)"
  return 0
}
# An install that ended without a word (its subshell died) is still a failure with a body, or the result is not JSON.
_res() { case "$1" in '{'*'}') printf '%s' "$1" ;; *) printf '{"ok":false,"message":"the install ended without a result"}' ;; esac; }
install_one() {   # <apk...>
  if [ "$(jget "$ARGS" '.make_system')" = true ]; then _mount_apks "$@"; return $?; fi
  snap_before
  if install_apks "$@"; then
    _pkg="$(detect_pkg)"; _deepapplied=false; _upd=false
    [ -n "$_pkg" ] || { _pkg="$(apk_pkgname "$1")"; valid_pkg "$_pkg" || _pkg=""; [ -n "$_pkg" ] && _upd=true; }
    if [ -n "$_pkg" ]; then
      if [ "$(arg_or_cfg .deep_spoof)" = true ] && [ "$(arg_or_cfg .spoof_installer)" != false ]; then
        _dip="$(arg_or_cfg .spoof_installer_pkg)"; { [ -z "$_dip" ] || [ "$_dip" = null ]; } && _dip=com.android.vending
        install_source_set "$_pkg" store "$_dip" && _deepapplied=true
      fi
      verify_install_source "$_pkg"
    fi
    if [ -n "$_pkg" ]; then printf '{"ok":true,"package":"%s","updated":%s,"apks":%s,"installer":"%s","initiating":"%s","deep":%s}' "$(jstr "$_pkg")" "$_upd" "$#" "$(jstr "${VIS_INST:-none}")" "$(jstr "${VIS_INIT:-none}")" "$_deepapplied"
    else
      # diff empty AND the APK manifest read failed: cannot name it. Report as an update, not bare unknown.
      audit "install ok; package not detected (diff empty, manifest read failed)"
      printf '{"ok":true,"package":"unknown","updated":true,"apks":%s}' "$#"
    fi
    return 0
  fi
  _hint="$(install_hint)"
  printf '{"ok":false,"message":"%s"%s}' "$(jstr "$INSTALL_MSG")" "${_hint:+,\"hint\":\"$_hint\"}"
  return 1
}

# --- archive (xapk/apkm/apks/zip) ---------------------------------------
extract_archive() {   # <archive> <destdir>
  command -v unzip >/dev/null 2>&1 || { INSTALL_MSG="no unzip on device"; return 1; }
  mkdir -p "$2"; unzip -o -q "$1" -d "$2" >/dev/null 2>&1 || { INSTALL_MSG="extract failed"; return 1; }
}
collect_apks() { find "$1" -type f -iname '*.apk' 2>/dev/null | sort; }
place_obb() {   # <extractdir> <pkg> ; best-effort xapk OBB placement
  [ -n "$2" ] || return 0
  _src="$(find "$1" -type d -path '*Android/obb' 2>/dev/null | head -1)"
  [ -n "$_src" ] && [ -d "$_src/$2" ] || return 0
  _dst=/sdcard/Android/obb/"$2"; mkdir -p "$_dst" 2>/dev/null
  cp -f "$_src/$2"/*.obb "$_dst"/ 2>/dev/null && audit "obb placed for $2"
}

# --- the five worker verbs ----------------------------------------------
do_single() {
  _p="$(jget "$ARGS" '.path')"; [ -f "$_p" ] || { finish_prog false 100 done '"error":"ERR_PATH","message":"apk not found"'; return; }
  verifier_apply; devverif_apply
  set_prog 30 installing "$(basename "$_p")" false
  _r="$(_res "$(install_one "$_p")")"
  verifier_finish; devverif_finish
  case "$_r" in *'"ok":true'*) finish_prog true 100 done "\"result\":$_r" ;; *) finish_prog false 100 done "\"result\":$_r" ;; esac
}
do_splitset() {   # splitdir OR archive-extracted dir: all apks = ONE app
  _dir="$1"
  _apks="$(collect_apks "$_dir")"; [ -n "$_apks" ] || { finish_prog false 100 done '"error":"ERR_NO_APK","message":"no .apk found"'; return; }
  verifier_apply; devverif_apply
  set_prog 40 installing "split set" false
  _oifs=$IFS; IFS='
'
  # shellcheck disable=SC2086
  set -f; set -- $_apks; set +f; IFS=$_oifs
  _r="$(_res "$(install_one "$@")")"
  verifier_finish; devverif_finish
  _pkg="$(printf '%s' "$_r" | sed -n 's/.*"package":"\([^"]*\)".*/\1/p')"
  [ -n "$OBB_DIR" ] && [ -n "$_pkg" ] && place_obb "$OBB_DIR" "$_pkg"
  case "$_r" in *'"ok":true'*) finish_prog true 100 done "\"result\":$_r" ;; *) finish_prog false 100 done "\"result\":$_r" ;; esac
}
do_archive() {
  _ar="$(jget "$ARGS" '.path')"; [ -f "$_ar" ] || { finish_prog false 100 done '"error":"ERR_PATH","message":"archive not found"'; return; }
  _ex="$STAGING/ar.$OPID"; rm -rf "$_ex"
  set_prog 15 extracting "$(basename "$_ar")" false
  extract_archive "$_ar" "$_ex" || { finish_prog false 100 done "\"error\":\"ERR_EXTRACT\",\"message\":\"$(jstr "$INSTALL_MSG")\""; rm -rf "$_ex"; return; }
  OBB_DIR="$_ex"; do_splitset "$_ex"; OBB_DIR=""
  rm -rf "$_ex"
}
do_splitdir() {
  _dir="$(jget "$ARGS" '.dir')"; [ -d "$_dir" ] || { finish_prog false 100 done '"error":"ERR_DIR","message":"folder not found"'; return; }
  OBB_DIR=""; do_splitset "$_dir"
}
do_batch() {   # a folder of INDEPENDENT apks: one install per apk
  _dir="$(jget "$ARGS" '.dir')"; [ -d "$_dir" ] || { finish_prog false 100 done '"error":"ERR_DIR","message":"folder not found"'; return; }
  _list="$STAGING/batch.$OPID"; find "$_dir" -maxdepth 1 -type f -iname '*.apk' 2>/dev/null | sort > "$_list"
  _total="$(wc -l < "$_list")"; [ "$_total" -gt 0 ] || { finish_prog false 100 done '"error":"ERR_NO_APK","message":"no .apk in folder"'; rm -f "$_list"; return; }
  verifier_apply; devverif_apply
  _ok=0; _n=0; _results=""
  while IFS= read -r _apk; do
    _n=$((_n+1)); set_prog $(( _n * 100 / (_total + 1) )) installing "$(basename "$_apk")" false
    _r="$(_res "$(install_one "$_apk")")"; case "$_r" in *'"ok":true'*) _ok=$((_ok+1)) ;; esac
    _results="${_results:+$_results,}{\"file\":\"$(jstr "$(basename "$_apk")")\",${_r#\{}"
  done < "$_list"
  verifier_finish; devverif_finish; rm -f "$_list"
  finish_prog $([ "$_ok" -eq "$_total" ] && echo true || echo false) 100 done \
    "\"installed\":$_ok,\"total\":$_total,\"results\":[$_results]"
}
do_uninstall() {
  _pkg="$(jget "$ARGS" '.pkg')"; valid_pkg "$_pkg" || { finish_prog false 100 done '"error":"ERR_PKG","message":"invalid package"'; return; }
  _keep="$(jget "$ARGS" '.keep_data')"; _kf=""; [ "$_keep" = true ] && _kf="-k"
  set_prog 50 uninstalling "$_pkg" false
  _o="$(fw pm uninstall $_kf $(user_flag) "$_pkg" 2>&1)"
  audit "uninstall $_pkg keep_data=${_keep:-false} -> $_o"
  case "$_o" in *Success*) finish_prog true 100 done "\"package\":\"$(jstr "$_pkg")\"" ;; *) finish_prog false 100 done "\"error\":\"ERR_UNINSTALL\",\"message\":\"$(jstr "$_o")\"" ;; esac
}
# Spoof the install-source of an ALREADY-INSTALLED app to look Play-installed. pm set-installer is refused
# for uid 0, so installer+initiator are written in packages.xml (install_source_set store, insert-if-absent),
# applying after the next reboot. System apps are refused: a store installer on a pre-installed app is a tell.
do_spoof_existing() {
  _pkg="$(jget "$ARGS" '.pkg')"; valid_pkg "$_pkg" || { finish_prog false 100 done '"error":"ERR_PKG","message":"invalid package"'; return; }
  pkg_paths "$_pkg" >/dev/null || { finish_prog false 100 done '"error":"ERR_NOT_INSTALLED","message":"package not installed"'; return; }
  if fw pm list packages -s -u 2>/dev/null | grep -qx "package:$_pkg"; then
    finish_prog false 100 done '"error":"ERR_SYSTEM_APP","message":"system app: a store installer would be a stealth tell"'; return
  fi
  _ip="$(arg_or_cfg .spoof_installer_pkg)"; { [ -z "$_ip" ] || [ "$_ip" = null ]; } && _ip=com.android.vending
  set_prog 40 spoofing "$_pkg" false
  if install_source_set "$_pkg" store "$_ip"; then
    verify_install_source "$_pkg"
    finish_prog true 100 done "\"package\":\"$(jstr "$_pkg")\",\"installer\":\"$(jstr "$_ip")\",\"reboot_needed\":true"
  else
    finish_prog false 100 done '"error":"ERR_SPOOF","message":"could not write install-source"'
  fi
}
# Mount an installed app's APK(s) as a system app through a VD-Installer-owned overlay sub-module (never
# touches the real /system). Copies from the live install path (pm path), relabels the tree as system_file,
# clears the install-source to the system-app pattern, and for priv-app emits the privapp-permissions
# allowlist. Injects live via NoMount on KSU when available, else at the next reboot. Verify with sysmount-verify.
do_make_system() {
  _pkg="$(jget "$ARGS" '.pkg')"; valid_pkg "$_pkg" || { finish_prog false 100 done '"error":"ERR_PKG","message":"invalid package"'; return; }
  _priv="$(jget "$ARGS" '.priv')"; _sub=app; [ "$_priv" = true ] && _sub=priv-app
  _sysmount_lock || { finish_prog false 100 done '"error":"ERR_BUSY","message":"sysmount busy"'; return; }
  if [ "$(jget "$ARGS" '.force')" != true ] && _col="$(_sysmount_collision "$_pkg")"; then
    finish_prog false 100 done "\"code\":\"ERR_ALREADY_MOUNTED\",\"by\":\"${_col%% *}\",\"sub\":\"${_col##* }\""; return
  fi
  _paths="$(pkg_paths "$_pkg")"
  _base="$(printf '%s\n' "$_paths" | grep '/base\.apk$' | head -1)"; [ -n "$_base" ] || _base="$(printf '%s\n' "$_paths" | head -1)"
  [ -n "$_base" ] || { finish_prog false 100 done '"error":"ERR_NO_APK","message":"not installed or no apk path"'; return; }
  _mm="$SMMOD"; _dir="$_mm/system/$_sub/$_pkg"
  set_prog 20 mounting "$_pkg" false
  _sysmount_seed
  [ -d "$_dir" ] || echo "$_dir" > "$STAGING/mount.$OPID"
  mkdir -p "$_dir" || { finish_prog false 100 done '"error":"ERR_SYSMOUNT","message":"cannot create module dir"'; return; }
  set_prog 40 mounting "$_pkg" false
  cp -f "$_base" "$_dir/$_pkg.apk" || { rm -rf "$_dir"; finish_prog false 100 done '"error":"ERR_SYSMOUNT","message":"could not stage apk"'; return; }
  _sysmount_meta "$_sub" "$_pkg"
  printf '%s\n' "$_paths" | grep '/split_' | while IFS= read -r _sp; do
    [ -f "$_sp" ] && cp -f "$_sp" "$_dir/$(basename "$_sp")" 2>/dev/null
  done
  rm -f "$STAGING/mount.$OPID"
  if [ "$_priv" = true ]; then
    _pdir="$_mm/system/etc/permissions"; mkdir -p "$_pdir"
    { printf '<?xml version="1.0" encoding="utf-8"?>\n<permissions>\n    <privapp-permissions package="%s">\n' "$_pkg"
      dumpsys package "$_pkg" 2>/dev/null | sed -n '/requested permissions:/,/^ *[A-Za-z][^:]*:$/p' \
        | grep -oE '[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z0-9_]+){2,}' | sort -u \
        | while IFS= read -r _perm; do printf '        <permission name="%s"/>\n' "$_perm"; done
      printf '    </privapp-permissions>\n</permissions>\n'; } > "$_pdir/privapp-permissions-$_pkg.xml"
  fi
  chmod 0755 "$_mm" "$_mm/system" "$_mm/system/$_sub" "$_dir" 2>/dev/null
  chmod 0644 "$_dir"/*.apk 2>/dev/null
  find "$_mm" -exec chown 0:0 {} + 2>/dev/null; restorecon -R "$_mm" 2>/dev/null
  chcon -R u:object_r:system_file:s0 "$_mm/system" 2>/dev/null
  set_prog 70 mounting "$_pkg" false
  if install_source_set "$_pkg" clear; then _cleared=true; else _cleared=false; fi
  set_prog 85 mounting "$_pkg" false
  _live=false
  if command -v nm >/dev/null 2>&1 && { [ -e /data/adb/ksud ] || [ -d /data/adb/ksu ]; }; then
    _ok=1
    for _apk in "$_dir"/*.apk; do [ -f "$_apk" ] || continue
      nm rule add "/system/$_sub/$_pkg/$(basename "$_apk")" "$_apk" >/dev/null 2>&1 || _ok=0
    done
    [ "$_ok" = 1 ] && _live=true
  fi
  audit "make-system $_pkg sub=$_sub live=$_live source_cleared=$_cleared priv=$_priv (applies after reboot; run verify to confirm)"
  finish_prog true 100 done "\"package\":\"$(jstr "$_pkg")\",\"hide_hint\":true,\"location\":\"/system/$_sub/$_pkg\",\"live\":$_live,\"source_cleared\":$_cleared,\"reboot_needed\":$([ "$_live" = true ] && echo false || echo true)"
}

rm -f "$PKGS_BEFORE" 2>/dev/null
OBB_DIR=""
# Revert the packages.xml install-source spoof. Restores a chosen backup (explicit .backup name, else
# the newest) atomically, owner/mode/SELinux preserved; applies after the next reboot (packages.xml is
# read at boot). SAFETY: the live packages.xml is snapshotted into the history BEFORE the overwrite, so
# the restore is itself reversible and audited; if that snapshot cannot be made, the restore aborts and
# the live file is left untouched (leave-as-found, never a silent unrecoverable change).
do_restore_source() {
  _bd="$STATE/pkgxml_backups"; _tgt=/data/system/packages.xml
  _sel="$(jget "$ARGS" '.backup')"
  case "$_sel" in
    ''|null) _bak="$(ls -1t "$_bd"/packages.xml_*.bak 2>/dev/null | head -1)" ;;
    packages.xml_*.bak)
      case "$_sel" in *[/\\]*|*..*) finish_prog false 100 done '"error":"ERR_BAD_BACKUP","message":"invalid backup name"'; return ;; esac
      _bak="$_bd/$_sel" ;;
    *) finish_prog false 100 done '"error":"ERR_BAD_BACKUP","message":"invalid backup name"'; return ;;
  esac
  [ -n "$_bak" ] && [ -f "$_bak" ] || { finish_prog false 100 done '"error":"ERR_NO_BACKUP","message":"no backup to restore"'; return; }
  [ -f "$_tgt" ] || { finish_prog false 100 done '"error":"ERR_NO_TARGET","message":"packages.xml not found"'; return; }
  set_prog 30 restoring "install-source" false
  mkdir -p "$_bd" 2>/dev/null; chmod 700 "$_bd" 2>/dev/null
  _pre="$_bd/$(basename "$_tgt")_$(date -u +%Y%m%dT%H%M%SZ)_${OPID}_prerestore.bak"
  if cp "$_tgt" "$_pre" 2>/dev/null; then audit "pre-restore snapshot of live packages.xml -> $(basename "$_pre")"
  else finish_prog false 100 done '"error":"ERR_PRESNAP","message":"could not snapshot current state; left untouched"'; return; fi
  set_prog 60 restoring "install-source" false
  _own="$(stat -c '%u:%g' "$_tgt" 2>/dev/null)"; _mode="$(stat -c '%a' "$_tgt" 2>/dev/null)"
  _tmp="$(dirname "$_tgt")/.vdi-restore.$OPID"
  if cp "$_bak" "$_tmp" 2>/dev/null; then
    case "$_own" in *[0-9]:*[0-9]) chown "$_own" "$_tmp" 2>/dev/null ;; esac
    [ -n "$_mode" ] && chmod "$_mode" "$_tmp" 2>/dev/null
    if mv -f "$_tmp" "$_tgt" 2>/dev/null; then
      restorecon "$_tgt" 2>/dev/null
      audit "install-source restored from $(basename "$_bak") (undo: $(basename "$_pre")) (applies after reboot)"
      finish_prog true 100 done "\"restored\":true,\"from\":\"$(jstr "$(basename "$_bak")")\",\"undo\":\"$(jstr "$(basename "$_pre")")\""
    else rm -f "$_tmp"; finish_prog false 100 done '"error":"ERR_RESTORE","message":"atomic swap failed"'; fi
  else rm -f "$_tmp"; finish_prog false 100 done '"error":"ERR_RESTORE","message":"copy failed"'; fi
}

case "$VERB" in
  install-single)   do_single ;;
  install-batch)    do_batch ;;
  install-archive)  do_archive ;;
  install-splitdir) do_splitdir ;;
  uninstall)        do_uninstall ;;
  restore-source)
    if _pkgxml_lock; then do_restore_source; _pkgxml_unlock
    else finish_prog false 100 done '"error":"ERR_BUSY","message":"packages.xml busy"'; fi ;;
  spoof-existing)   do_spoof_existing ;;
  make-system)      do_make_system ;;
  *) finish_prog false 100 done '"error":"ERR_VERB","message":"unknown worker verb"' ;;
esac
rm -f "$PKGS_BEFORE" 2>/dev/null
exit 0
