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

# WebUI contract: `helper.sh <verb> <base64(JSON args)>` -> exactly one JSON line on stdout.
# Short verbs run inline; long ones (install/uninstall) detach a worker and return an opid the
# UI polls with `progress`. POSIX sh, no bashisms.

MODDIR=${0%/*}; MODDIR=${MODDIR%/scripts}
. "$MODDIR/scripts/common.sh"
# Folders, APKs and archives of a folder. One stat for all of it: one per file took over a minute with 1700 of them.
# A name holding a newline cannot be listed, it is skipped.
dir_json() {
  find -L "$1" -maxdepth 1 -mindepth 1 ! -name '.*' ! -name '*
*' -exec stat -L -c '%F/%s/%n' {} + 2>/dev/null | "$JQ" -Rnc '[inputs | split("/") | . as $p | .[-1] as $n
    | (if $p[0] == "directory" then "dir" elif ($n | test("\\.apk$"; "i")) then "apk"
       elif ($n | test("\\.(xapk|apkm|apks|zip)$"; "i")) then "archive" else empty end) as $t
    | {name: $n, type: $t, size: (if $t == "dir" then 0 else ($p[1] | tonumber) end)}]'
}

VERB="$1"; ARGS_B64="$2"
ARGS="$(printf '%s' "$ARGS_B64" | base64 -d 2>/dev/null)"; [ -n "$ARGS" ] || ARGS='{}'

# --- detach a long operation (survives WebUI close) ---------------------
detach() {               # <opid> <worker-verb> <b64args>
  _o="$1"; _w="$2"; _a="$3"
  case "$_o" in ''|*[!A-Za-z0-9._-]*) return 1 ;; esac
  printf '{"opid":"%s","verb":"%s","percent":0,"phase":"starting","done":false}\n' "$_o" "$_w" > "$LOGS/progress-$_o.json"
  : > "$STATE/apply.busy" 2>/dev/null   # before the worker: its own end is what removes it
  # named interpreter: a worker that lost its x bit (a copy, a restore) would fail every operation without a reason
  setsid nohup /system/bin/sh "$MODDIR/scripts/worker.sh" "$_w" "$_o" "$_a" >"$LOGS/$_o.out" 2>&1 </dev/null &
  return 0   # the worker writes its own pid: $! is setsid's, and Android 11's one forks, so that pid is already dead
}
# The worker of <opid> still runs. A pid alone does not say so: after a kill the number goes to another process,
# and that one would look like the op (and take its cancel). The start time of the process, noted when the op
# began, tells them apart.
op_alive() {   # <opid>
  _oap="$(cat "$LOGS/$1.pid" 2>/dev/null)"; case "$_oap" in ''|*[!0-9]*) return 1 ;; esac
  kill -0 "$_oap" 2>/dev/null || return 1
  # No start file: an op begun by an older version, the pid is all there is. An empty one: the worker was gone
  # before its start could be read, so whoever has that pid now is somebody else.
  [ -e "$LOGS/$1.start" ] || return 0
  _oaw="$(cat "$LOGS/$1.start" 2>/dev/null)"; _oas="$(_pid_start "$_oap")"
  case "$_oaw" in ''|*[!0-9]*) return 1 ;; esac
  [ "$_oas" = "$_oaw" ]
}
log_prune() { find "$LOGS" -maxdepth 1 -type f \( -name 'progress-*.json' -o -name '*.out' -o -name '*.pid' -o -name '*.start' \) -mtime +2 -delete 2>/dev/null; }

case "$VERB" in
  version)
    ok "\"version\":\"$(jstr "$(sed -n 's/^version=//p' "$MODDIR/module.prop")")\",\"versionCode\":\"$(jstr "$(sed -n 's/^versionCode=//p' "$MODDIR/module.prop")")\"" ;;
  verifier-restore-boot)
    _vs="$STATE/verifier.snap"   # snapshot of an older version, kept per module: move it to the shared state
    if [ -f "$_vs" ]; then
      [ "$(sed -n 's/^mode=//p' "$_vs")" = restore ] && [ ! -s "$VFDIR/snap" ] && mkdir -p "$VFDIR/holders" \
        && _vf_snap "$(sed -n 's/^adb=//p' "$_vs")" "$(sed -n 's/^consent=//p' "$_vs")"
      rm -f "$_vs"
    fi
    if verifier_release; then audit "verifier restored after an interrupted op"; ok '"restored":true'; else ok '"restored":false'; fi ;;
  list-ops)
    _lo=""; _lf=0
    for _p in "$LOGS"/*.pid; do
      [ -e "$_p" ] || continue
      _loid="$(basename "$_p" .pid)"; op_alive "$_loid" || continue
      _lpr="$(cat "$LOGS/progress-$_loid.json" 2>/dev/null)"; [ -n "$_lpr" ] || _lpr=null
      [ "$_lf" = 1 ] && _lo="$_lo,"; _lf=1
      _lo="$_lo{\"opid\":\"$(jstr "$_loid")\",\"progress\":$_lpr}"
    done
    ok "\"ops\":[$_lo]" ;;
  verifier-health)
    _vhe="$(fw settings get global package_verifier_enable 2>/dev/null)"
    _vhc="$(fw settings get global package_verifier_user_consent 2>/dev/null)"
    _vha="$(fw settings get global verifier_verify_adb_installs 2>/dev/null)"
    [ -n "$_vhe" ] || { err ERR_SETTINGS "cannot read the settings"; exit 0; }   # unset reads as null: empty means the read failed
    _vht=false; case "$_vhe" in null|1) ;; *) _vht=true ;; esac
    ok "\"enable\":\"$(jstr "$_vhe")\",\"consent\":\"$(jstr "$_vhc")\",\"adb\":\"$(jstr "$_vha")\",\"is_tell\":$_vht" ;;
  verifier-clean)
    fw settings delete global package_verifier_enable >/dev/null 2>&1
    audit "verifier-clean deleted residual package_verifier_enable"
    ok "\"cleaned\":true" ;;

  config-get)
    if [ ! -s "$CONFIG" ]; then ok '"config":null'
    elif "$JQ" -e 'type == "object"' "$CONFIG" >/dev/null 2>&1; then cat "$CONFIG"
    elif "$JQ" -n 1 >/dev/null 2>&1; then   # jq works, so the file is damaged: set it aside, or no option could ever be saved again
      mv -f "$CONFIG" "$CONFIG.bad"; audit "damaged config set aside as config.json.bad"; ok '"config":null'
    else err ERR_CONFIG "cannot read the configuration"; fi ;;
  config-set)
    _tmp="$STAGING/cfg.$$.json"
    [ -s "$CONFIG" ] || { echo '{}' > "$CONFIG"; chmod 600 "$CONFIG"; }
    if "$JQ" --argjson a "$ARGS" '. + $a' "$CONFIG" > "$_tmp" 2>/dev/null && "$JQ" -e 'type == "object"' "$_tmp" >/dev/null 2>&1; then   # read back: a full disk leaves half a file
      mv -f "$_tmp" "$CONFIG"; chmod 600 "$CONFIG" 2>/dev/null; ok '"saved":true'
    else rm -f "$_tmp"; err ERR_CONFIG "invalid configuration"; fi ;;

  scan)
    _dir="$(jget "$ARGS" '.dir')"; [ -d "$_dir" ] || { err ERR_DIR "folder not found"; exit 0; }
    ok "\"dir\":\"$(jstr "$_dir")\",\"items\":$(dir_json "$_dir" | "$JQ" -c 'map(select(.type != "dir"))')" ;;

  browse)
    _dir="$(jget "$ARGS" '.dir')"; case "$_dir" in ''|null) _dir=/sdcard ;; esac
    [ -d "$_dir" ] || _dir=/sdcard; [ -d "$_dir" ] || _dir=/
    _dir="$(cd "$_dir" 2>/dev/null && pwd)"; [ -n "$_dir" ] || _dir=/
    case "$_dir" in /) _parent=/ ;; *) _parent="$(dirname "$_dir")" ;; esac
    _ents="$(dir_json "$_dir")"
    ok "\"dir\":\"$(jstr "$_dir")\",\"parent\":\"$(jstr "$_parent")\",\"entries\":${_ents:-[]}" ;;

  install)
    case "$(jget "$ARGS" '.mode')" in
      single)   _w=install-single ;;
      batch)    _w=install-batch ;;
      archive)  _w=install-archive ;;
      splitdir) _w=install-splitdir ;;
      *) err ERR_MODE "unknown install mode"; exit 0 ;;
    esac
    _o="$(new_opid)"; detach "$_o" "$_w" "$ARGS_B64" && ok "\"opid\":\"$_o\"" || err ERR_DETACH "failed to start installer" ;;

  uninstall)
    _o="$(new_opid)"; detach "$_o" uninstall "$ARGS_B64" && ok "\"opid\":\"$_o\"" || err ERR_DETACH "failed to start" ;;
  restore-source)
    _o="$(new_opid)"; detach "$_o" restore-source "$ARGS_B64" && ok "\"opid\":\"$_o\"" || err ERR_DETACH "failed to start" ;;
  spoof-source)
    _o="$(new_opid)"; detach "$_o" spoof-existing "$ARGS_B64" && ok "\"opid\":\"$_o\"" || err ERR_DETACH "failed to start" ;;
  make-system)
    _o="$(new_opid)"; detach "$_o" make-system "$ARGS_B64" && ok "\"opid\":\"$_o\"" || err ERR_DETACH "failed to start" ;;
  sysmount-status)
    _nomount=false; [ -d /data/adb/modules/nomount ] && _nomount=true
    _nm=false; command -v nm >/dev/null 2>&1 && _nm=true
    _ksu=false; { [ -e /data/adb/ksud ] || [ -d /data/adb/ksu ]; } && _ksu=true
    _live=false; [ "$_nm" = true ] && [ "$_ksu" = true ] && _live=true
    _meta=""
    for _mm in nomount hybrid_mount magic_mount magic_mount_rs meta-magic_mount-rs meta-hybrid_mount; do
      _md="/data/adb/modules/$_mm"
      [ -d "$_md" ] && [ ! -f "$_md/disable" ] && [ ! -f "$_md/remove" ] && { _meta="$_mm"; break; }
    done
    ok "\"nomount\":$_nomount,\"nm\":$_nm,\"ksu\":$_ksu,\"live_capable\":$_live,\"metamodule\":\"$(jstr "$_meta")\"" ;;
  hma-status)
    _want="$(printf '%s' "$ARGS" | "$JQ" -c '.packages // []' 2>/dev/null)"; [ -n "$_want" ] || _want='[]'
    _hinst=false; pm path org.frknkrc44.hma_oss >/dev/null 2>&1 && _hinst=true
    _hcfg="$(ls /data/misc/hide_my_applist_*/config.json 2>/dev/null | head -1)"
    if [ "$_hinst" = true ] && [ -n "$_hcfg" ] && [ -r "$_hcfg" ]; then
      "$JQ" -c --argjson want "$_want" \
        '([.templates[]?|select(.isWhitelist==false)|.appList[]?]+[.scope[]?.extraAppList[]?]) as $h
         | {ok:true,hma_installed:true,config:true,results:($want|map({package:.,hidden:(. as $p|($h|index($p))!=null)}))}' \
        "$_hcfg" 2>/dev/null \
        || "$JQ" -nc --argjson want "$_want" '{ok:true,hma_installed:true,config:false,results:($want|map({package:.,hidden:false}))}'
    else
      "$JQ" -nc --argjson inst "$_hinst" --argjson want "$_want" \
        '{ok:true,hma_installed:$inst,config:false,results:($want|map({package:.,hidden:false}))}'
    fi ;;
  sysmount-list)
    _mm=$SMMOD; _arr=""
    for _d in "$_mm"/system/app/* "$_mm"/system/priv-app/*; do
      [ -d "$_d" ] || continue
      _p="$(basename "$_d")"; _s="$(basename "$(dirname "$_d")")"
      _arr="${_arr:+$_arr,}{\"package\":\"$(jstr "$_p")\",\"sub\":\"$_s\"}"
    done
    ok "\"mounts\":[$_arr]" ;;
  sysmount-del)
    _pkg="$(jget "$ARGS" '.pkg')"; case "$_pkg" in ''|null|.|..|*[!A-Za-z0-9._-]*) err ERR_PKG "invalid name"; exit 0 ;; esac
    _sysmount_lock || { err ERR_BUSY "sysmount busy"; exit 0; }
    _mm=$SMMOD; _any=0
    for _sub in app priv-app; do
      _d="$_mm/system/$_sub/$_pkg"; [ -d "$_d" ] || continue
      _any=1
      if command -v nm >/dev/null 2>&1; then
        for _apk in "$_d"/*.apk; do [ -f "$_apk" ] && nm rule del "/system/$_sub/$_pkg/$(basename "$_apk")" >/dev/null 2>&1; done
      fi
      rm -rf "$_d"
      rm -f "$_mm/.vdmeta/$_sub/$_pkg" "$_mm/system/etc/permissions/privapp-permissions-$_pkg.xml" 2>/dev/null
    done
    _cr=false; _sysmount_prune_if_empty || _cr=true
    audit "sysmount-del $_pkg found=$_any container_removed=$_cr"
    _sysmount_unlock
    ok "\"removed\":\"$(jstr "$_pkg")\",\"found\":$([ "$_any" = 1 ] && echo true || echo false),\"container_removed\":$_cr" ;;
  sysmount-migrate)
    OLD=/data/adb/modules/vdinstaller_sysmount
    [ -d "$OLD" ] || { ok '"migrated":0'; exit 0; }
    _sysmount_lock || { err ERR_BUSY "sysmount busy"; exit 0; }
    _sysmount_seed
    _n=0
    for _sub in app priv-app; do
      [ -d "$OLD/system/$_sub" ] || continue
      mkdir -p "$SMMOD/system/$_sub"
      for _d in "$OLD/system/$_sub"/*; do
        [ -d "$_d" ] || continue
        _p="$(basename "$_d")"
        if [ ! -e "$SMMOD/system/$_sub/$_p" ]; then
          cp -a "$_d" "$SMMOD/system/$_sub/$_p" 2>/dev/null && { _sysmount_meta "$_sub" "$_p"; _n=$((_n+1)); }
        fi
      done
    done
    if [ -d "$OLD/system/etc/permissions" ]; then
      mkdir -p "$SMMOD/system/etc/permissions"
      cp -a "$OLD/system/etc/permissions/privapp-permissions-"*.xml "$SMMOD/system/etc/permissions/" 2>/dev/null
    fi
    find "$SMMOD" -exec chown 0:0 {} + 2>/dev/null; restorecon -R "$SMMOD" 2>/dev/null
    chcon -R u:object_r:system_file:s0 "$SMMOD/system" 2>/dev/null
    if command -v nm >/dev/null 2>&1 && { [ -e /data/adb/ksud ] || [ -d /data/adb/ksu ]; }; then
      for _sub in app priv-app; do for _d in "$SMMOD/system/$_sub"/*; do [ -d "$_d" ] || continue
        _p="$(basename "$_d")"
        for _apk in "$_d"/*.apk; do [ -f "$_apk" ] || continue
          _t="/system/$_sub/$_p/$(basename "$_apk")"; nm rule del "$_t" >/dev/null 2>&1; nm rule add "$_t" "$_apk" >/dev/null 2>&1
        done
      done; done
      rm -rf "$OLD"
    else
      : > "$OLD/remove" 2>/dev/null
    fi
    audit "sysmount-migrate migrated=$_n"
    _sysmount_unlock
    ok "\"migrated\":$_n" ;;
  sysmount-gc)
    _sysmount_lock || { err ERR_BUSY "sysmount busy"; exit 0; }
    _cr=false; _sysmount_prune_if_empty || _cr=true
    _sysmount_unlock
    ok "\"container_removed\":$_cr" ;;

  sysmount-verify)
    _mm=$SMMOD; _arr=""
    for _d in "$_mm"/system/app/* "$_mm"/system/priv-app/*; do
      [ -d "$_d" ] || continue
      _vn="$(basename "$_d")"; _vs="$(basename "$(dirname "$_d")")"; _vi=""
      _vapk="$(ls -1 "$_d"/*.apk 2>/dev/null | head -1)"
      if [ -n "$_vapk" ]; then
        [ "$(head -c2 "$_vapk" 2>/dev/null)" = "PK" ] || _vi="${_vi}bad-apk "
        ls -Zd "$_vapk" 2>/dev/null | grep -q 'system_file' || _vi="${_vi}bad-context "
      else _vi="${_vi}no-apk "; fi
      [ "$_vs" = priv-app ] && [ ! -f "$_mm/system/etc/permissions/privapp-permissions-$_vn.xml" ] && _vi="${_vi}no-allowlist "
      _vsrc="$(dumpsys package "$_vn" 2>/dev/null | grep -E 'Package \[|nstallerPackageName=|nitiatingPackageName=')"   # the whole text passes 2 MB for some apps
      if printf '%s' "$_vsrc" | grep -q "Package \[$_vn\]"; then
        # Android 11 does not print the installer in dumpsys
        { printf '%s' "$_vsrc" | grep -q 'installerPackageName=com' || fw pm list packages -i "$_vn" 2>/dev/null | grep -qE "^package:$(printf '%s' "$_vn" | sed 's/\./\\./g') +installer=com"; } && _vi="${_vi}has-installer "
        printf '%s' "$_vsrc" | grep -qE '[iI]nitiatingPackageName=com' && _vi="${_vi}has-initiator "
      fi
      _vok=true; [ -n "$_vi" ] && _vok=false
      _arr="${_arr:+$_arr,}{\"name\":\"$(jstr "$_vn")\",\"sub\":\"$_vs\",\"ok\":$_vok,\"issues\":\"$(jstr "$(printf '%s' "$_vi" | sed 's/ *$//')")\"}"
    done
    ok "\"mounts\":[$_arr]" ;;
  history)
    _hn="$(jget "$ARGS" '.n')"; case "$_hn" in ''|*[!0-9]*) _hn=50 ;; esac
    # a line cut short by a power loss is skipped, or it would spoil the whole reply
    _he="$(tail -n "$_hn" "$LOGS/audit.jsonl" 2>/dev/null | "$JQ" -Rnc '[inputs | (try fromjson catch null) | select(type == "object")]' 2>/dev/null)"
    ok "\"entries\":${_he:-[]}" ;;

  list-backups)
    _bd="$STATE/pkgxml_backups"; _al="$LOGS/audit.jsonl"; _arr=""
    for _f in $(ls -1t "$_bd"/packages.xml_*.bak 2>/dev/null); do
      _bn="$(basename "$_f")"
      _ts="$(printf '%s' "$_bn" | sed -n 's/^packages\.xml_\([0-9]\{8\}T[0-9]\{6\}Z\)_.*/\1/p')"
      _sz="$(stat -c '%s' "$_f" 2>/dev/null)"; case "$_sz" in ''|*[!0-9]*) _sz=0 ;; esac
      case "$_bn" in *_prerestore.bak) _kind=prerestore ;; *) _kind=spoof ;; esac
      _note="$(grep -F "$_bn" "$_al" 2>/dev/null | head -1 | "$JQ" -r '.msg // empty' 2>/dev/null)"
      _arr="${_arr:+$_arr,}{\"name\":\"$(jstr "$_bn")\",\"ts\":\"$(jstr "$_ts")\",\"size\":$_sz,\"kind\":\"$_kind\",\"note\":\"$(jstr "$_note")\"}"
    done
    ok "\"backups\":[$_arr]" ;;

  progress)
    _o="$(printf '%s' "$ARGS_B64" | base64 -d 2>/dev/null)"
    case "$_o" in ''|*[!A-Za-z0-9._-]*) err ERR_BAD_OPID "invalid opid"; exit 0 ;; esac
    # Unfinished progress of a worker that is gone (killed, or pruned) must end, or the UI would wait forever.
    # The state is read BEFORE and again AFTER the pid check: a worker may finish in between.
    _f="$LOGS/progress-$_o.json"; _pj="$(cat "$_f" 2>/dev/null)"; _pp="$(cat "$LOGS/$_o.pid" 2>/dev/null)"
    case "$_pp" in *[!0-9]*) _pp="" ;; esac
    case "$_pj" in *'"done":true'*) : ;; *)
      if ! op_alive "$_o"; then
        _pa=$(( $(date +%s) - $(stat -c %Y "$_f" 2>/dev/null || echo 0) )); _pj="$(cat "$_f" 2>/dev/null)"
        case "$_pj" in *'"done":true'*) : ;; *)
          [ -n "$_pj" ] && [ -z "$_pp" ] && [ "$_pa" -lt 60 ] || { verifier_release; _pj="{\"ok\":false,\"opid\":\"$(jstr "$_o")\",\"percent\":100,\"phase\":\"done\",\"done\":true,\"error\":\"ERR_VANISHED\",\"message\":\"\"}"; } ;;
        esac
      fi ;;
    esac
    printf '%s\n' "$_pj" ;;
  cancel)
    _o="$(printf '%s' "$ARGS_B64" | base64 -d 2>/dev/null)"
    case "$_o" in ''|*[!A-Za-z0-9._-]*) err ERR_BAD_OPID "invalid opid"; exit 0 ;; esac
    # just started: the worker has not said who it is yet
    _cw=0; while [ ! -e "$LOGS/$_o.pid" ] && [ "$_cw" -lt 10 ] && grep -q '"phase":"starting","done":false' "$LOGS/progress-$_o.json" 2>/dev/null; do sleep 0.3; _cw=$((_cw+1)); done
    if [ -s "$LOGS/$_o.start" ] && op_alive "$_o"; then _p="$(cat "$LOGS/$_o.pid" 2>/dev/null)"; kill -TERM -"$_p" 2>/dev/null; kill -TERM "$_p" 2>/dev/null; fi
    ok "\"cancelled\":\"$(jstr "$_o")\"" ;;

  verifier-status)
    ok "\"verifier_verify_adb_installs\":\"$(jstr "$(fw settings get global verifier_verify_adb_installs 2>/dev/null)")\",\"package_verifier_user_consent\":\"$(jstr "$(fw settings get global package_verifier_user_consent 2>/dev/null)")\",\"package_verifier_enable\":\"$(jstr "$(fw settings get global package_verifier_enable 2>/dev/null)")\"" ;;

  list-users)
    _u=""
    while IFS= read -r _ln; do
      case "$_ln" in *UserInfo{*) ;; *) continue ;; esac
      _uid="$(printf '%s' "$_ln" | sed -n 's/.*UserInfo{\([0-9][0-9]*\):.*/\1/p')"
      _unm="$(printf '%s' "$_ln" | sed -n 's/.*UserInfo{[0-9][0-9]*:\([^:]*\):.*/\1/p')"
      [ -n "$_uid" ] || continue
      [ "$_unm" = null ] && _unm=""   # a profile with no name prints a literal null
      _u="${_u:+$_u,}{\"id\":$_uid,\"name\":\"$(jstr "$_unm")\"}"
    done <<EOF
$(pm list users 2>/dev/null)
EOF
    ok "\"users\":[$_u]" ;;

  list-apps)
    _u="$(cfg '.target_user')"; case "$_u" in ''|*[!0-9]*) _u=0 ;; esac
    # one jq for the whole list: some managers block the page until the command ends
    _l="$(pm list packages -3 --user "$_u" 2>/dev/null)" || { err ERR_PM "cannot list the apps"; exit 0; }   # a failed read is not an empty list
    _a="$(printf '%s\n' "$_l" | sed -n 's/^package://p' | sort | "$JQ" -Rnc '[inputs | select(. != "")]')"
    ok "\"apps\":${_a:-[]}" ;;

  hma-hint)
    ok '"recommend":true' ;;

  sanitize)
    log_prune; ok '' ;;

  *)
    err ERR_VERB "unknown verb: $VERB" ;;
esac
