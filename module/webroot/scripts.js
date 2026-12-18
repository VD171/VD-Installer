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
(function () {
  "use strict";
  var MOD = "/data/adb/modules/vdinstaller";
  var HELPER = "sh " + MOD + "/scripts/helper.sh";
  var T = window.I18N.t;

  function shq(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }
  function b64(s) { return btoa(unescape(encodeURIComponent(String(s)))); }
  function $(id) { return document.getElementById(id); }
  var Shell = window.Shell;
  function updateDensityLabel(pct) { var e = $("set-density-val"); if (e) e.textContent = Math.round(pct) + "%"; }

  function execCommand(cmd) {
    return new Promise(function (resolve, reject) {
      try {
        var cb = "__vdi_cb_" + Math.random().toString(36).slice(2);
        window[cb] = function (errno, stdout, stderr) {
          delete window[cb];
          resolve({ errno: errno, stdout: stdout || "", stderr: stderr || "" });
        };
        if (window.ksu && typeof ksu.exec === "function") ksu.exec(cmd, "{}", cb);
        else reject(new Error("ksu.exec unavailable"));
      } catch (e) { reject(e); }
    });
  }
  function parse(r) { try { return JSON.parse(String(r.stdout).trim()); } catch (e) { return { ok: false, code: "ERR_PARSE", message: (r.stderr || r.stdout || "no response") }; } }
  function api(verb, args) { return execCommand(HELPER + " " + verb + " " + shq(b64(JSON.stringify(args || {})))).then(parse); }
  function apiRaw(verb, raw) { return execCommand(HELPER + " " + verb + " " + shq(b64(String(raw)))).then(parse); }

  // --- VDLU updater bridge ----------------------------------------------
  var VDLU_STATE_DIR = "/data/adb/vdinstaller/vdlu";
  var _vdluReady = false, _vdluPanelMounted = false;
  function currentUiLang() { return document.documentElement.getAttribute("lang") || "en"; }
  function vdluExec(cmd) {
    return execCommand(cmd).then(function (r) {
      if (r.errno === 0) return r.stdout;
      throw new Error(r.stderr || r.stdout || ("rc=" + r.errno));
    });
  }
  function loadVdluI18n(lang) {
    return new Promise(function (resolve) {
      if (!lang || lang === "en") return resolve(null);
      var file = (lang === "pt") ? "pt-BR" : lang;
      var g = "VDLU_I18N_" + file.toUpperCase().replace(/-/g, "_");
      if (typeof window[g] !== "undefined") return resolve(window[g]);
      var s = document.createElement("script");
      s.src = "vdlu-i18n/" + file + ".js";
      s.onload = function () { resolve((typeof window[g] !== "undefined") ? window[g] : null); };
      s.onerror = function () { resolve(null); };
      document.head.appendChild(s);
    });
  }
  function initVdlu() {
    if (_vdluReady || !window.VDLU) return;
    _vdluReady = true;
    loadVdluI18n(currentUiLang()).then(function (dict) {
      var opts = { exec: vdluExec, moduleDir: MOD, vdluDir: VDLU_STATE_DIR, modid: "vdinstaller", module: "VD Installer" };
      if (dict) opts.i18n = dict;
      VDLU.init(opts);
      VDLU.onWebUIOpen().catch(function () {});
    });
  }
  function openUpdatesPanel() {
    if (!window.VDLU) return;
    initVdlu();
    if (!_vdluPanelMounted) { _vdluPanelMounted = true; VDLU.mountUpdatesPanel("vdlu-updates"); }
  }

  // --- tabs -------------------------------------------------------------
  document.querySelectorAll("nav button").forEach(function (b) {
    b.addEventListener("click", function () {
      document.querySelectorAll("nav button").forEach(function (x) { x.classList.remove("active"); });
      document.querySelectorAll(".tab").forEach(function (x) { x.classList.remove("active"); });
      b.classList.add("active");
      var tab = b.getAttribute("data-tab");
      $("tab-" + tab).classList.add("active");
      if (tab === "updates") openUpdatesPanel();
      if (tab === "about") loadActivity();
      if (tab === "options") loadSysmounts();
    });
  });

  // --- mode selection ---------------------------------------------------
  var mode = "single";
  function isFolderMode(m) { return m === "batch" || m === "splitdir"; }
  function selectMode(m) {
    mode = m;
    document.querySelectorAll(".mode").forEach(function (e) { e.classList.toggle("sel", e.getAttribute("data-mode") === m); });
    $("path-label").textContent = T(isFolderMode(m) ? "lbl_path_folder" : "lbl_path_file");
    $("path").setAttribute("placeholder", T(isFolderMode(m) ? "ph_path_folder" : "ph_path_file"));
  }
  document.querySelectorAll(".mode").forEach(function (e) {
    e.addEventListener("click", function () { selectMode(e.getAttribute("data-mode")); });
  });
  $("o-install-system").addEventListener("change", function () {
    $("install-system-priv-row").classList.toggle("hidden", !this.checked);
  });

  // --- scan -------------------------------------------------------------
  function dirOf(p) { p = String(p || "").replace(/\/+$/, ""); var i = p.lastIndexOf("/"); return i > 0 ? p.slice(0, i) : "/"; }
  var browseDir = "/sdcard", browseParent = "/";
  function openBrowse() {
    $("browse-usefolder").classList.toggle("hidden", !isFolderMode(mode));
    $("browse-title").textContent = T(isFolderMode(mode) ? "browse_title_folder" : "browse_title_file");
    var p = $("path").value.trim();
    loadBrowse(p ? (isFolderMode(mode) ? p : dirOf(p)) : "/sdcard");
    $("browse-modal").classList.remove("hidden");
  }
  function closeBrowse() { $("browse-modal").classList.add("hidden"); }
  function loadBrowse(dir) {
    api("browse", { dir: dir }).then(function (r) {
      if (!r.ok) { if (dir !== "/sdcard") loadBrowse("/sdcard"); return; }
      browseDir = r.dir; browseParent = r.parent || "/";
      $("browse-path").textContent = r.dir;
      var list = $("browse-list"); list.innerHTML = "";
      var ents = (r.entries || []).filter(function (e) { return !isFolderMode(mode) || e.type === "dir"; }).slice().sort(function (a, b) {
        if ((a.type === "dir") !== (b.type === "dir")) return a.type === "dir" ? -1 : 1;
        return a.name < b.name ? -1 : (a.name > b.name ? 1 : 0);
      });
      if (!ents.length) {
        var em = document.createElement("div"); em.className = "browse-row muted"; em.textContent = T("browse_empty"); list.appendChild(em);
      }
      ents.forEach(function (e) {
        var row = document.createElement("div"); row.className = "browse-row";
        row.textContent = (e.type === "dir" ? "📁 " : "📄 ") + e.name;
        row.addEventListener("click", function () {
          if (e.type === "dir") loadBrowse(browseDir.replace(/\/+$/, "") + "/" + e.name);
          else if (!isFolderMode(mode)) { $("path").value = browseDir.replace(/\/+$/, "") + "/" + e.name; closeBrowse(); }
        });
        list.appendChild(row);
      });
      $("browse-up").disabled = (r.dir === "/");
    });
  }
  $("browse-btn").addEventListener("click", openBrowse);
  $("path").addEventListener("click", openBrowse);
  $("browse-close").addEventListener("click", closeBrowse);
  $("browse-modal").addEventListener("click", function (e) { if (e.target === $("browse-modal")) closeBrowse(); });
  $("browse-up").addEventListener("click", function () { loadBrowse(browseParent); });
  $("browse-usefolder").addEventListener("click", function () { $("path").value = browseDir; closeBrowse(); });

  // --- install + progress ----------------------------------------------
  var timer = null, curOpid = null, lastItemLog = "";
  function setBusy(on) { $("install-btn").disabled = on; $("progress-card").classList.toggle("hidden", !on && !curOpid); }
  function logLine(s) { var l = $("log"); l.textContent += (l.textContent ? "\n" : "") + s; l.scrollTop = l.scrollHeight; }
  function phaseText(p) { var k = "phase_" + (p || "starting"); var s = T(k); return s === k ? (p || "") : s; }

  function finishInstall(p) {
    clearTimeout(timer); timer = null; curOpid = null;
    $("bar").style.width = "100%";
    $("phase-text").textContent = T("phase_done");
    $("install-btn").disabled = false;
    if (p.results !== undefined) { logLine(T("msg_batch_done", { ok: p.installed, total: p.total })); }
    else if (p.result) {
      if (p.result.ok) {
        if (p.result.systemed) {
          logLine(T("msg_install_systemed", { loc: p.result.location || "" }));
          if (p.result.apks) logLine(T("msg_detail_apks", { n: p.result.apks }));
          if (p.result.hide_hint) showMountHide();
        } else {
          logLine(p.result.updated ? (p.result.package && p.result.package !== "unknown" ? T("msg_installed_updated") + " (" + p.result.package + ")" : T("msg_installed_updated")) : T("msg_installed_ok", { pkg: p.result.package || "" }));
          if (p.result.installer) logLine(T("msg_detail_source", { installer: p.result.installer, initiating: p.result.initiating || "none" }));
          if (p.result.deep) logLine(T("msg_detail_deep"));
          if (p.result.apks) logLine(T("msg_detail_apks", { n: p.result.apks }));
        }
      } else if (p.result.code === "ERR_ALREADY_MOUNTED") {
        confirmDialog({ title: T("opt_make_system"), msg: T("ui_sm_collision", { tool: toolLabel(p.result.by) }), onOk: function () { runInstall(true); } });
      } else if (p.result.code === "ERR_BUSY") { logLine(T("ui_sm_busy")); }
      else { logLine(T("msg_installed_fail", { msg: p.result.message || "" })); if (p.result.hint) logLine("💡 " + T("hint_" + p.result.hint)); }
    } else if (p.error) { logLine(T("msg_installed_fail", { msg: p.message || p.error })); }
  }
  function poll(opid, miss) {
    miss = miss || 0;
    apiRaw("progress", opid).then(function (p) {
      if (!p || (!p.phase && !p.done)) {   // op vanished (finished + cleaned, or worker died): stop after a few misses
        if (miss + 1 >= 3) { finishInstall({ error: T("err_generic") }); return; }
        timer = setTimeout(function () { poll(opid, miss + 1); }, 800); return;
      }
      $("bar").style.width = (p.percent || 0) + "%";
      $("phase-text").textContent = phaseText(p.phase);
      if (p.item) { var ln = phaseText(p.phase) + ": " + p.item; if (ln !== lastItemLog) { logLine(ln); lastItemLog = ln; } }
      if (p.done) finishInstall(p);
      else timer = setTimeout(function () { poll(opid, 0); }, 800);
    });
  }
  function toolLabel(by) { return by === "vdbackup" ? "VDBackup" : by === "vdinstaller" ? "VDInstaller" : (by || "?"); }
  var lastInstallArgs = null;
  function runInstall(force) {
    var args;
    if (force && lastInstallArgs) { args = lastInstallArgs; args.force = true; }
    else {
      var p = $("path").value.trim(); if (!p) { $("scan-out").textContent = T("msg_need_path"); return; }
      args = { mode: mode }; if (isFolderMode(mode)) args.dir = p; else args.path = p;
      if ($("o-install-system").checked) { args.make_system = true; args.sys_priv = $("o-install-system-priv").checked; }
      lastInstallArgs = args;
    }
    $("log").textContent = ""; lastItemLog = ""; $("bar").style.width = "0"; $("progress-card").classList.remove("hidden");
    $("install-btn").disabled = true; $("phase-text").textContent = T("phase_starting");
    api("install", args).then(function (r) {
      if (!r.ok || !r.opid) { $("install-btn").disabled = false; logLine(r.message || T("err_generic")); return; }
      curOpid = r.opid; poll(r.opid);
    });
  }
  $("install-btn").addEventListener("click", function () { runInstall(false); });
  $("cancel-btn").addEventListener("click", function () {
    if (curOpid) apiRaw("cancel", curOpid).then(function () { logLine(T("msg_cancelled")); });
  });

  // --- options (persisted in config.json) -------------------------------
  function loadUsers() {
    return api("list-users", {}).then(function (r) {
      var sel = $("o-user"); if (!sel) return;
      var users = (r && r.users && r.users.length) ? r.users : [{ id: 0, name: "" }];
      sel.innerHTML = "";
      users.forEach(function (u) {
        var o = document.createElement("option");
        o.value = u.id; o.textContent = u.name ? (u.name + " (" + u.id + ")") : ("User " + u.id);
        sel.appendChild(o);
      });
    }).catch(function () {}).then(function () { loadOptions(); });
  }
  function loadOptions() {
    if ($("set-theme")) $("set-theme").value = Shell.getTheme();
    var _ds = $("set-density");
    if (_ds) { var _pct = Math.round(Shell.getScale() * 100); _ds.value = _pct; updateDensityLabel(_pct); }
    api("config-get", {}).then(function (c) {
      if (!c || c.config === null) return;
      $("o-spoof").checked = c.spoof_installer !== false;
      $("o-spoofpkg").value = c.spoof_installer_pkg || "com.android.vending";
      $("o-deepspoof").checked = c.deep_spoof !== false;
      $("o-grant").checked = !!c.grant_all_perms;
      $("o-test").checked = c.allow_test !== false;
      $("o-lowsdk").checked = c.bypass_low_target_sdk !== false;
      $("o-user").value = (c.target_user != null ? c.target_user : 0);
      setRadio("verifier", c.verifier_mode || "restore");
      setRadio("devverif", c.devverif_mode || "restore");
      updateVerifierWarn();
    });
    checkVerifierResidue();
  }
  function setRadio(name, val) {
    document.querySelectorAll('input[name="' + name + '"]').forEach(function (r) { r.checked = (r.value === val); });
  }
  function getRadio(name) {
    var r = document.querySelector('input[name="' + name + '"]:checked'); return r ? r.value : "restore";
  }
  function updateVerifierWarn() { $("verifier-warn").classList.toggle("hidden", getRadio("verifier") !== "always_off"); }
  // verify-and-nag: surface the residual Play Protect verifier tell and let the user restore the stock
  // default. Never cleaned automatically (the user decides); the nag shows only when a residue is present.
  function checkVerifierResidue() {
    api("verifier-health", {}).then(function (h) {
      var box = $("verifier-residue"); if (box) box.classList.toggle("hidden", !(h && h.is_tell));
    });
  }
  $("verifier-clean-btn").addEventListener("click", function () {
    confirmDialog({ title: T("opt_verifier_head"), msg: T("verifier_residue_confirm"), onOk: function () {
      api("verifier-clean", {}).then(function () { checkVerifierResidue(); });
    } });
  });
  if ($("set-theme")) $("set-theme").onchange = function () { Shell.applyTheme(this.value); };
  if ($("set-density")) $("set-density").oninput = function () { var pct = +this.value; Shell.applyScale(pct / 100); updateDensityLabel(pct); };
  var saveTimer = null;
  function saveOptions() {
    clearTimeout(saveTimer);
    saveTimer = setTimeout(function () {
      var u = parseInt($("o-user").value, 10); if (isNaN(u) || u < 0) u = 0;
      api("config-set", {
        spoof_installer: $("o-spoof").checked,
        spoof_installer_pkg: ($("o-spoofpkg").value.trim() || "com.android.vending"),
        deep_spoof: $("o-deepspoof").checked,
        grant_all_perms: $("o-grant").checked,
        allow_test: $("o-test").checked,
        bypass_low_target_sdk: $("o-lowsdk").checked,
        target_user: u,
        verifier_mode: getRadio("verifier"),
        devverif_mode: getRadio("devverif")
      });
    }, 300);
  }
  $("tab-options").addEventListener("change", function () { updateVerifierWarn(); saveOptions(); });
  $("o-spoofpkg").addEventListener("input", saveOptions);
  $("o-user").addEventListener("input", saveOptions);

  // --- about ------------------------------------------------------------
  function loadAbout() { api("version", {}).then(function (r) { if (r.version) $("ver").textContent = r.version + " (" + r.versionCode + ")"; }); }

  // --- restore install-source + activity log ----------------------------
  function pollSimple(opid, done, miss) {
    miss = miss || 0;
    apiRaw("progress", opid).then(function (p) {
      if (!p || (!p.phase && !p.done)) {   // op vanished: stop after a few misses
        if (miss + 1 >= 3) { done({ error: "vanished" }); return; }
        setTimeout(function () { pollSimple(opid, done, miss + 1); }, 800); return;
      }
      if (p.done) done(p); else setTimeout(function () { pollSimple(opid, done, 0); }, 800);
    });
  }
  var restoreSel = null;
  function fmtTs(ts) {
    var m = /^(\d{4})(\d{2})(\d{2})T(\d{2})(\d{2})/.exec(ts || "");
    return m ? (m[1] + "-" + m[2] + "-" + m[3] + " " + m[4] + ":" + m[5]) : (ts || "");
  }
  function closeRestore() { $("restore-modal").classList.add("hidden"); }
  function openRestore() {
    restoreSel = null; $("restore-confirm").disabled = true;
    $("restore-modal").classList.remove("hidden");
    var list = $("restore-list"); list.innerHTML = "";
    var loading = document.createElement("div"); loading.className = "browse-row muted"; loading.textContent = T("phase_starting"); list.appendChild(loading);
    api("list-backups", {}).then(function (r) {
      var bks = (r && r.backups) ? r.backups : [];
      list.innerHTML = "";
      if (!bks.length) { var em = document.createElement("div"); em.className = "browse-row muted"; em.textContent = T("restore_empty"); list.appendChild(em); return; }
      bks.forEach(function (bk) {
        var row = document.createElement("div"); row.className = "browse-row";
        var head = document.createElement("div");
        var st = document.createElement("strong"); st.textContent = fmtTs(bk.ts);
        head.appendChild(st);
        head.appendChild(document.createTextNode(" · " + T(bk.kind === "prerestore" ? "restore_kind_prerestore" : "restore_kind_spoof")));
        var note = document.createElement("div"); note.className = "muted"; note.style.fontSize = "11px"; note.textContent = bk.note || "";
        row.appendChild(head); row.appendChild(note);
        row.addEventListener("click", function () {
          restoreSel = bk.name;
          Array.prototype.forEach.call(list.children, function (c) { c.classList.remove("sel"); });
          row.classList.add("sel"); $("restore-confirm").disabled = false;
        });
        list.appendChild(row);
      });
    });
  }
  $("restore-source-btn").addEventListener("click", openRestore);
  $("restore-close").addEventListener("click", closeRestore);
  $("restore-cancel").addEventListener("click", closeRestore);
  $("restore-modal").addEventListener("click", function (e) { if (e.target === $("restore-modal")) closeRestore(); });
  $("restore-confirm").addEventListener("click", function () {
    if (!restoreSel) return;
    closeRestore(); $("restore-status").textContent = T("phase_starting");
    api("restore-source", { backup: restoreSel }).then(function (r) {
      if (!r.ok || !r.opid) { $("restore-status").textContent = r.message || T("err_generic"); return; }
      pollSimple(r.opid, function (p) {
        if (p.restored) { $("restore-status").textContent = T("msg_restore_ok"); loadActivity(); }
        else if (p.error === "ERR_NO_BACKUP") $("restore-status").textContent = T("msg_restore_none");
        else $("restore-status").textContent = T("msg_restore_fail", { msg: (p.message || p.error || "") });
      });
    });
  });
  // --- app picker (spoof existing source / make system) -----------------
  var appPickCb = null, appList = [];
  function closeAppPicker() { $("app-modal").classList.add("hidden"); }
  function renderApps(filter) {
    var list = $("app-list"); list.innerHTML = "";
    var f = (filter || "").toLowerCase();
    var shown = appList.filter(function (p) { return !f || p.toLowerCase().indexOf(f) >= 0; });
    if (!shown.length) { var em = document.createElement("div"); em.className = "browse-row muted"; em.textContent = T("app_empty"); list.appendChild(em); return; }
    shown.forEach(function (p) {
      var row = document.createElement("div"); row.className = "browse-row"; row.textContent = p;
      row.addEventListener("click", function () { var cb = appPickCb; closeAppPicker(); if (cb) cb(p); });
      list.appendChild(row);
    });
  }
  function openAppPicker(titleKey, cb) {
    appPickCb = cb; $("app-title").textContent = T(titleKey);
    $("app-filter").value = ""; $("app-filter").setAttribute("placeholder", T("app_filter"));
    $("app-modal").classList.remove("hidden");
    var list = $("app-list"); list.innerHTML = "";
    var loading = document.createElement("div"); loading.className = "browse-row muted"; loading.textContent = T("phase_starting"); list.appendChild(loading);
    api("list-apps", {}).then(function (r) { appList = (r && r.apps) ? r.apps : []; renderApps(""); });
  }
  $("app-close").addEventListener("click", closeAppPicker);
  $("app-modal").addEventListener("click", function (e) { if (e.target === $("app-modal")) closeAppPicker(); });
  $("app-filter").addEventListener("input", function () { renderApps($("app-filter").value); });

  function confirmDialog(opts) {
    $("confirm-title").textContent = opts.title || "";
    $("confirm-msg").textContent = opts.msg || "";
    var wrap = $("confirm-check-wrap"), chk = $("confirm-check");
    if (opts.checkLabel) { $("confirm-check-label").textContent = opts.checkLabel; chk.checked = false; wrap.classList.remove("hidden"); }
    else wrap.classList.add("hidden");
    var cancel = $("confirm-cancel"), okb = $("confirm-ok");
    if (opts.info) { cancel.classList.add("hidden"); okb.textContent = opts.okLabel || T("confirm_ok"); }
    else { cancel.classList.remove("hidden"); okb.textContent = T("confirm_ok"); }
    function close() { $("confirm-modal").classList.add("hidden"); }
    okb.onclick = function () { close(); if (opts.onOk) opts.onOk(chk.checked); };
    cancel.onclick = close; $("confirm-close").onclick = close;
    $("confirm-modal").onclick = function (e) { if (e.target === $("confirm-modal")) close(); };
    $("confirm-modal").classList.remove("hidden");
  }
  function showMountHide() {
    confirmDialog({ title: T("ui_mount_hide_title"), msg: T("ui_mount_hide_body"), info: true, okLabel: T("ui_mount_hide_got") });
  }

  $("spoof-existing-btn").addEventListener("click", function () {
    openAppPicker("opt_spoof_existing", function (pkg) {
      confirmDialog({ title: T("opt_spoof_existing"), msg: T("confirm_spoof", { pkg: pkg }), onOk: function () {
        $("spoof-existing-status").textContent = T("phase_starting");
        api("spoof-source", { pkg: pkg }).then(function (r) {
          if (!r.ok || !r.opid) { $("spoof-existing-status").textContent = r.message || T("err_generic"); return; }
          pollSimple(r.opid, function (p) {
            if (p.package && !p.error) $("spoof-existing-status").textContent = T("msg_spoof_ok", { pkg: p.package });
            else if (p.error === "ERR_SYSTEM_APP") $("spoof-existing-status").textContent = T("msg_spoof_system");
            else $("spoof-existing-status").textContent = T("msg_spoof_fail", { msg: (p.message || p.error || "") });
          });
        });
      } });
    });
  });

  function loadSysmounts() {
    var cap = $("sysmount-cap");
    if (cap) api("sysmount-status", {}).then(function (s) {
      cap.textContent = (s && s.live_capable) ? T("ui_sysmount_live") : (s && s.metamodule) ? T("ui_sysmount_reboot") : T("ui_sysmount_nonomount");
    });
    api("sysmount-list", {}).then(function (r) {
      var el = $("sysmount-list"); if (!el) return; el.innerHTML = "";
      var ms = (r && r.mounts) ? r.mounts : [];
      if (!ms.length) { var em = document.createElement("div"); em.className = "muted"; em.style.fontSize = "12px"; em.textContent = T("sysmount_none"); el.appendChild(em); return; }
      var rowHma = {};
      ms.forEach(function (m) {
        var row = document.createElement("div"); row.className = "switch";
        var box = document.createElement("div"); box.style.flex = "1";
        var lbl = document.createElement("span"); lbl.className = "lbl"; lbl.textContent = m.package + " (" + m.sub + ")";
        var hma = document.createElement("div"); hma.className = "muted"; hma.style.fontSize = "11px"; rowHma[m.package] = hma;
        box.appendChild(lbl); box.appendChild(hma);
        var del = document.createElement("button"); del.className = "btn sec"; del.textContent = "✕"; del.title = T("sysmount_remove");
        del.addEventListener("click", function () { del.disabled = true; api("sysmount-del", { pkg: m.package }).then(function () { loadSysmounts(); }); });
        row.appendChild(box); row.appendChild(del); el.appendChild(row);
      });
      var pkgs = ms.map(function (m) { return m.package; });
      if (pkgs.length) api("hma-status", { packages: pkgs }).then(function (h) {
        var inst = h && h.hma_installed, map = {};
        ((h && h.results) || []).forEach(function (x) { map[x.package] = x.hidden; });
        Object.keys(rowHma).forEach(function (p) {
          rowHma[p].textContent = !inst ? T("ui_sm_hma_noapp") : map[p] ? T("ui_sm_hma_ok") : T("ui_sm_hma_warn");
        });
      });
    });
  }
  $("sysmount-verify-btn").addEventListener("click", function () {
    var out = $("sysmount-verify-out"); out.textContent = T("phase_starting");
    api("sysmount-verify", {}).then(function (r) {
      out.innerHTML = ""; var ms = (r && r.mounts) ? r.mounts : [];
      if (!ms.length) { var e = document.createElement("div"); e.className = "muted"; e.style.fontSize = "12px"; e.textContent = T("sysmount_none"); out.appendChild(e); return; }
      ms.forEach(function (m) {
        var row = document.createElement("div"); row.className = "muted"; row.style.fontSize = "12px"; row.style.padding = "3px 0";
        row.textContent = (m.ok ? "✅ " : "⚠️ ") + m.name + " (" + m.sub + ")" + (m.issues ? ": " + m.issues : "");
        out.appendChild(row);
      });
    });
  });
  function runMakeSystem(pkg, priv, force) {
    $("make-system-status").textContent = T("phase_starting");
    var a = { pkg: pkg, priv: priv }; if (force) a.force = true;
    api("make-system", a).then(function (r) {
      if (!r.ok || !r.opid) { $("make-system-status").textContent = r.message || T("err_generic"); return; }
      pollSimple(r.opid, function (p) {
        if (p.code === "ERR_ALREADY_MOUNTED") {
          confirmDialog({ title: T("opt_make_system"), msg: T("ui_sm_collision", { tool: toolLabel(p.by) }), onOk: function () { runMakeSystem(pkg, priv, true); } });
        } else if (p.code === "ERR_BUSY" || p.error === "ERR_BUSY") { $("make-system-status").textContent = T("ui_sm_busy"); }
        else if (p.package && !p.error) { $("make-system-status").textContent = T(p.live ? "msg_system_ok_live" : "msg_system_ok_reboot", { pkg: p.package }); loadSysmounts(); if (p.hide_hint) showMountHide(); }
        else $("make-system-status").textContent = T("msg_system_fail", { msg: (p.message || p.error || "") });
      });
    });
  }
  $("make-system-btn").addEventListener("click", function () {
    openAppPicker("opt_make_system", function (pkg) {
      confirmDialog({ title: T("opt_make_system"), msg: T("confirm_system", { pkg: pkg }), checkLabel: T("opt_system_priv"), onOk: function (priv) {
        runMakeSystem(pkg, priv, false);
      } });
    });
  });

  function loadActivity() {
    api("history", { n: 50 }).then(function (r) {
      var el = $("activity"); if (!el) return;
      var ents = (r && r.entries) ? r.entries : [];
      if (!ents.length) { el.textContent = T("about_activity_empty"); return; }
      el.textContent = ents.slice().reverse().map(function (e) {
        return (e.ts ? e.ts.replace("T", " ").replace("Z", "") + "  " : "") + (e.msg || "");
      }).join("\n");
    });
  }

  // reattach to a still-running detached op after the WebUI is reopened, so a long install the user
  // navigated away from keeps showing progress instead of a blank card.
  function reattachOps() {
    api("list-ops", {}).then(function (r) {
      if (!r || !r.ops) return;
      for (var i = 0; i < r.ops.length; i++) {
        var o = r.ops[i];
        if (!o.opid || (o.progress && o.progress.done)) continue;
        curOpid = o.opid; $("progress-card").classList.remove("hidden"); $("install-btn").disabled = true; poll(o.opid); break;
      }
    });
  }

  // --- boot -------------------------------------------------------------
  if (window.I18N.primeFromCache) window.I18N.primeFromCache();   // paint the saved language before the async config-get (no English flash)
  Shell.applyTheme(Shell.getTheme());
  Shell.applyScale(Shell.getScale());
  api("config-get", {}).then(function (c) {
    var lang = (c && c.language && c.language !== "auto") ? c.language : null;
    window.I18N.init(lang).then(function () { selectMode("single"); });
  });
  loadUsers();
  loadAbout();
  initVdlu();
  document.addEventListener("webui:i18n-applied", function () {
    if (window.VDLU && VDLU.applyI18n) loadVdluI18n(currentUiLang()).then(function (d) { VDLU.applyI18n(d || {}); });
  });
  reattachOps();
})();
