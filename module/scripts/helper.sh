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

VERB="$1"; ARGS_B64="$2"
ARGS="$(printf '%s' "$ARGS_B64" | base64 -d 2>/dev/null)"; [ -n "$ARGS" ] || ARGS='{}'

# --- detach a long operation (survives WebUI close) ---------------------
detach() {               # <opid> <worker-verb> <b64args>
  _o="$1"; _w="$2"; _a="$3"
  case "$_o" in ''|*[!A-Za-z0-9._-]*) return 1 ;; esac
  printf '{"opid":"%s","percent":0,"phase":"starting","done":false}\n' "$_o" > "$LOGS/progress-$_o.json"
  setsid nohup "$MODDIR/scripts/worker.sh" "$_w" "$_o" "$_a" >"$LOGS/$_o.out" 2>&1 </dev/null &
  echo "$!" > "$LOGS/$_o.pid"
  : > "$STATE/apply.busy" 2>/dev/null
}
log_prune() { find "$LOGS" -maxdepth 1 -type f \( -name 'progress-*.json' -o -name '*.out' -o -name '*.pid' \) -mtime +2 -delete 2>/dev/null; }

case "$VERB" in
  version)
    ok "\"version\":\"$(jstr "$(sed -n 's/^version=//p' "$MODDIR/module.prop")")\",\"versionCode\":\"$(jstr "$(sed -n 's/^versionCode=//p' "$MODDIR/module.prop")")\"" ;;
  verifier-restore-boot)
    _vs="$STATE/verifier.snap"
    if [ -f "$_vs" ]; then
      _vm="$(sed -n 's/^mode=//p' "$_vs")"
      if [ "$_vm" = restore ]; then
        _va="$(sed -n 's/^adb=//p' "$_vs")"; _vc="$(sed -n 's/^consent=//p' "$_vs")"
        case "$_va" in ''|null) fw settings delete global verifier_verify_adb_installs 2>/dev/null ;; *) fw settings put global verifier_verify_adb_installs "$_va" 2>/dev/null ;; esac
        case "$_vc" in ''|null) fw settings delete global package_verifier_user_consent 2>/dev/null ;; *) fw settings put global package_verifier_user_consent "$_vc" 2>/dev/null ;; esac
      fi
      rm -f "$_vs"; ok '"restored":true'
    else ok '"restored":false'; fi ;;
  list-ops)
    _lo=""; _lf=0
    for _p in "$LOGS"/*.pid; do
      [ -e "$_p" ] || continue
      _lpp="$(cat "$_p" 2>/dev/null)"; case "$_lpp" in ''|*[!0-9]*) continue ;; esac
      kill -0 "$_lpp" 2>/dev/null || continue
      _loid="$(basename "$_p" .pid)"
      _lpr="$(cat "$LOGS/progress-$_loid.json" 2>/dev/null)"; [ -n "$_lpr" ] || _lpr=null
      [ "$_lf" = 1 ] && _lo="$_lo,"; _lf=1
      _lo="$_lo{\"opid\":\"$(jstr "$_loid")\",\"progress\":$_lpr}"
    done
    ok "\"ops\":[$_lo]" ;;
  verifier-health)
    _vhe="$(fw settings get global package_verifier_enable 2>/dev/null)"
    _vhc="$(fw settings get global package_verifier_user_consent 2>/dev/null)"
    _vha="$(fw settings get global verifier_verify_adb_installs 2>/dev/null)"
    _vht=false; case "$_vhe" in ''|null|1) ;; *) _vht=true ;; esac
    ok "\"enable\":\"$(jstr "$_vhe")\",\"consent\":\"$(jstr "$_vhc")\",\"adb\":\"$(jstr "$_vha")\",\"is_tell\":$_vht" ;;
  verifier-clean)
    fw settings delete global package_verifier_enable 2>/dev/null
    audit "verifier-clean deleted residual package_verifier_enable"
    ok "\"cleaned\":true" ;;

  config-get)
    [ -s "$CONFIG" ] && cat "$CONFIG" || ok '"config":null' ;;
  config-set)
    _tmp="$STAGING/cfg.$$.json"
    if "$JQ" --argjson a "$ARGS" '. + $a' "$CONFIG" > "$_tmp" 2>/dev/null && [ -s "$_tmp" ]; then
      mv -f "$_tmp" "$CONFIG"; chmod 600 "$CONFIG" 2>/dev/null; ok '"saved":true'
    else rm -f "$_tmp"; err ERR_CONFIG "invalid configuration"; fi ;;

  scan)
    _dir="$(jget "$ARGS" '.dir')"; [ -d "$_dir" ] || { err ERR_DIR "folder not found"; exit 0; }
    _items=""
    for _f in "$_dir"/*; do
      [ -f "$_f" ] || continue
      case "$_f" in
        *.apk|*.APK) _t=apk ;;
        *.xapk|*.XAPK|*.apkm|*.APKM|*.apks|*.APKS|*.zip|*.ZIP) _t=archive ;;
        *) continue ;;
      esac
      _sz="$(stat -c %s "$_f" 2>/dev/null)"
      _items="${_items:+$_items,}$(printf '{"name":"%s","type":"%s","size":%s}' "$(jstr "$(basename "$_f")")" "$_t" "${_sz:-0}")"
    done
    ok "\"dir\":\"$(jstr "$_dir")\",\"items\":[$_items]" ;;

  browse)
    _dir="$(jget "$ARGS" '.dir')"; case "$_dir" in ''|null) _dir=/sdcard ;; esac
    [ -d "$_dir" ] || _dir=/sdcard; [ -d "$_dir" ] || _dir=/
    _dir="$(cd "$_dir" 2>/dev/null && pwd)"; [ -n "$_dir" ] || _dir=/
    case "$_dir" in /) _parent=/ ;; *) _parent="$(dirname "$_dir")" ;; esac
    _ents=""
    for _e in "$_dir"/*; do
      [ -e "$_e" ] || continue
      _bn="$(basename "$_e")"
      if [ -d "$_e" ]; then _et=dir; _es=0
      else
        case "$_e" in
          *.apk|*.APK) _et=apk ;;
          *.xapk|*.XAPK|*.apkm|*.APKM|*.apks|*.APKS|*.zip|*.ZIP) _et=archive ;;
          *) continue ;;
        esac
        _es="$(stat -c %s "$_e" 2>/dev/null)"
      fi
      _ents="${_ents:+$_ents,}$(printf '{"name":"%s","type":"%s","size":%s}' "$(jstr "$_bn")" "$_et" "${_es:-0}")"
    done
    ok "\"dir\":\"$(jstr "$_dir")\",\"parent\":\"$(jstr "$_parent")\",\"entries\":[$_ents]" ;;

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
      _vsrc="$(dumpsys package "$_vn" 2>/dev/null)"
      if printf '%s' "$_vsrc" | grep -q "Package \[$_vn\]"; then
        printf '%s' "$_vsrc" | grep -q 'installerPackageName=com' && _vi="${_vi}has-installer "
        printf '%s' "$_vsrc" | grep -qE '[iI]nitiatingPackageName=com' && _vi="${_vi}has-initiator "
      fi
      _vok=true; [ -n "$_vi" ] && _vok=false
      _arr="${_arr:+$_arr,}{\"name\":\"$(jstr "$_vn")\",\"sub\":\"$_vs\",\"ok\":$_vok,\"issues\":\"$(jstr "$(printf '%s' "$_vi" | sed 's/ *$//')")\"}"
    done
    ok "\"mounts\":[$_arr]" ;;
  history)
    _hn="$(jget "$ARGS" '.n')"; case "$_hn" in ''|*[!0-9]*) _hn=50 ;; esac
    _he="$(tail -n "$_hn" "$LOGS/audit.jsonl" 2>/dev/null | tr '\n' ',' | sed 's/,*$//')"
    ok "\"entries\":[$_he]" ;;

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
    _f="$LOGS/progress-$_o.json"; [ -s "$_f" ] && cat "$_f" || ok "\"opid\":\"$(jstr "$_o")\",\"percent\":0,\"phase\":\"starting\"" ;;
  cancel)
    _o="$(printf '%s' "$ARGS_B64" | base64 -d 2>/dev/null)"
    case "$_o" in ''|*[!A-Za-z0-9._-]*) err ERR_BAD_OPID "invalid opid"; exit 0 ;; esac
    _p="$(cat "$LOGS/$_o.pid" 2>/dev/null)"; case "$_p" in ''|*[!0-9]*) ;; *) kill -TERM -"$_p" 2>/dev/null; kill -TERM "$_p" 2>/dev/null ;; esac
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
      _u="${_u:+$_u,}{\"id\":$_uid,\"name\":\"$(jstr "$_unm")\"}"
    done <<EOF
$(pm list users 2>/dev/null)
EOF
    ok "\"users\":[$_u]" ;;

  list-apps)
    _u="$(cfg '.target_user')"; case "$_u" in ''|*[!0-9]*) _u=0 ;; esac
    _a=""; for _p in $(pm list packages -3 --user "$_u" 2>/dev/null | sed 's/^package://' | sort); do _a="${_a:+$_a,}\"$(jstr "$_p")\""; done
    ok "\"apps\":[$_a]" ;;

  hma-hint)
    ok '"recommend":true' ;;

  sanitize)
    log_prune; ok '' ;;

  *)
    err ERR_VERB "unknown verb: $VERB" ;;
esac
