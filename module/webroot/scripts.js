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

  // --- modal a11y: Esc closes, focus-trap, focus returns to the opener on close ---
  // A stack, because a finished install can raise the confirm dialog over an open picker.
  var _modals = [];
  function focusables(el) {
    return Array.prototype.slice.call(el.querySelectorAll('a[href],button:not([disabled]),input:not([disabled]),select:not([disabled]),textarea,[tabindex]:not([tabindex="-1"])')).filter(function (n) { return n.offsetParent !== null; });
  }
  function openModal(m) {
    if (!_modals.some(function (x) { return x.m === m; })) _modals.push({ m: m, opener: document.activeElement });
    m.classList.remove("hidden");
    var f = focusables(m); if (f.length) f[0].focus();
  }
  function closeModal(m) {
    m.classList.add("hidden");
    for (var i = _modals.length - 1; i >= 0; i--) if (_modals[i].m === m) {
      var o = _modals.splice(i, 1)[0].opener;
      if (o && o.focus) { try { o.focus(); } catch (e) {} }
      return;
    }
  }
  document.addEventListener("keydown", function (e) {
    if (!_modals.length) return;
    var m = _modals[_modals.length - 1].m;
    if (e.key === "Escape") { e.preventDefault(); var b = m.querySelector('[id$="-close"]'); if (b) b.click(); return; }
    if (e.key === "Tab") {
      var f = focusables(m); if (!f.length) { e.preventDefault(); return; }
      var first = f[0], last = f[f.length - 1], cur = document.activeElement;
      if (!m.contains(cur)) { e.preventDefault(); first.focus(); }
      else if (e.shiftKey && cur === first) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && cur === last) { e.preventDefault(); first.focus(); }
    }
  });
  // A clickable div/row needs keyboard parity: role=button + focusable + Enter/Space triggers the handler.
  function clickable(el, fn) {
    el.setAttribute("role", "button"); el.setAttribute("tabindex", "0");
    el.addEventListener("click", fn);
    el.addEventListener("keydown", function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); fn(); } });
  }

  var EXEC_TIMEOUT_MS = 60000;   // a hung helper must never leave a modal/op stuck forever; resolve as an error so the !r.ok path runs
  // Some managers block the page until ksu.exec's command ends, so nothing on screen changes meanwhile. Commands
  // therefore run one per painted frame, in the order they were asked: the first screen and every "starting"
  // text show before the wait. A hidden page paints no frames, so a timer covers it.
  var execQueue = [], execArmed = false;
  function execPump() {
    if (execArmed || !execQueue.length) return;
    execArmed = true;
    var ran = false, run = function () {
      if (ran) return;
      ran = true; execArmed = false;
      var job = execQueue.shift();
      try { job(); } finally { execPump(); }
    };
    if (window.requestAnimationFrame) requestAnimationFrame(function () { setTimeout(run, 0); });
    setTimeout(run, 100);
  }
  function execCommand(cmd) {
    return new Promise(function (resolve, reject) {
      execQueue.push(function () {
        try {
          if (!window.ksu || typeof ksu.exec !== "function") { reject(new Error("ksu.exec unavailable")); return; }
          var cb = "__vdi_cb_" + Math.random().toString(36).slice(2), to = null, done = false;
          window[cb] = function (errno, stdout, stderr) {
            done = true; clearTimeout(to); delete window[cb];
            resolve({ errno: errno, stdout: stdout || "", stderr: stderr || "" });
          };
          ksu.exec("umask 022; " + cmd, "{}", cb);   // the manager's own umask is 0
          // Counted from here: on a blocking manager the answer is already on its way, and must not lose to the timer.
          if (!done) to = setTimeout(function () { window[cb] = function () { delete window[cb]; }; resolve({ errno: 124, stdout: "", stderr: "" }); }, EXEC_TIMEOUT_MS);
        } catch (e) { reject(e); }
      });
      execPump();
    });
  }
  // A reply that is not JSON is a failure. Its text is cut short: it may be a whole dump.
  function parse(r) { try { return JSON.parse(String(r.stdout).trim()); } catch (e) { return { ok: false, code: r.errno === 124 ? "ERR_TIMEOUT" : "ERR_PARSE", message: String(r.stderr || r.stdout || "").trim().slice(0, 200) }; } }
  // A command that could not even start (no ksu.exec) is one more failed reply: every caller already shows those.
  function noExec(e) { return { ok: false, code: "ERR_EXEC", message: String((e && e.message) || e || "") }; }
  // Localized text for a failed reply: known codes first, then the backend detail, then the generic line.
  var ERR_KEYS = { ERR_PATH: "err_path", ERR_DIR: "err_dir", ERR_NO_APK: "err_no_apk", ERR_EXTRACT: "err_extract", ERR_BUSY: "ui_sm_busy", ERR_CANCELLED: "msg_cancelled", ERR_TIMEOUT: "err_timeout", ERR_EXEC: "err_bridge" };
  function errText(p) {
    var k = p && (ERR_KEYS[p.code] || ERR_KEYS[p.error]);
    return k ? T(k) : (p && p.message) || T("err_generic");
  }
  var noticeTimer = null;
  function notice(text) {
    var n = $("notice"); n.textContent = text; n.classList.remove("hidden");
    clearTimeout(noticeTimer); noticeTimer = setTimeout(function () { n.classList.add("hidden"); }, 6000);
  }
  function failed(r) { return !r || r.ok === false; }
  function mutedRow(list, text) {
    var d = document.createElement("div"); d.className = "browse-row muted"; d.textContent = text; list.appendChild(d);
  }
  function api(verb, args) { return execCommand(HELPER + " " + verb + " " + shq(b64(JSON.stringify(args || {})))).then(parse, noExec); }
  function apiRaw(verb, raw) { return execCommand(HELPER + " " + verb + " " + shq(b64(String(raw)))).then(parse, noExec); }

  // --- VDLU updater bridge ----------------------------------------------
  var VDLU_STATE_DIR = "/data/adb/vdinstaller/vdlu";
  var _vdluInit = null, _vdluPanelMounted = false;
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
    if (_vdluInit || !window.VDLU) return;
    _vdluInit = loadVdluI18n(currentUiLang()).then(function (dict) {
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
  function selectTab(b) {
    document.querySelectorAll("nav button").forEach(function (x) { x.classList.remove("active"); x.setAttribute("aria-selected", "false"); x.tabIndex = -1; });
    document.querySelectorAll(".tab").forEach(function (x) { x.classList.remove("active"); });
    b.classList.add("active"); b.setAttribute("aria-selected", "true"); b.tabIndex = 0; if (b.scrollIntoView) b.scrollIntoView({ block: "nearest", inline: "nearest" });
    var tab = b.getAttribute("data-tab");
    $("tab-" + tab).classList.add("active");
    if (tab === "updates") openUpdatesPanel();
    if (tab === "about") loadActivity();
    if (tab === "options") loadSysmounts();
  }
  (function () {
    var tabs = Array.prototype.slice.call(document.querySelectorAll('nav button[role="tab"]'));
    tabs.forEach(function (b, i) {
      b.addEventListener("click", function () { selectTab(b); });
      b.addEventListener("keydown", function (e) {   // ARIA tab: arrows/Home/End move + activate
        var n = null;
        if (e.key === "ArrowRight" || e.key === "ArrowDown") n = tabs[(i + 1) % tabs.length];
        else if (e.key === "ArrowLeft" || e.key === "ArrowUp") n = tabs[(i - 1 + tabs.length) % tabs.length];
        else if (e.key === "Home") n = tabs[0];
        else if (e.key === "End") n = tabs[tabs.length - 1];
        if (n) { e.preventDefault(); n.focus(); selectTab(n); }
      });
    });
  })();

  // --- mode selection ---------------------------------------------------
  var mode = "single";
  function isFolderMode(m) { return m === "batch" || m === "splitdir"; }
  function selectMode(m) {
    mode = m;
    document.querySelectorAll(".mode").forEach(function (e) { var on = e.getAttribute("data-mode") === m; e.classList.toggle("sel", on); e.setAttribute("aria-pressed", on ? "true" : "false"); });
    $("path-label").textContent = T(isFolderMode(m) ? "lbl_path_folder" : "lbl_path_file");
    $("path").setAttribute("placeholder", T(isFolderMode(m) ? "ph_path_folder" : "ph_path_file"));
  }
  document.querySelectorAll(".mode").forEach(function (e) {
    var act = function () { selectMode(e.getAttribute("data-mode")); };
    e.addEventListener("click", act);
    e.addEventListener("keydown", function (ev) { if (ev.key === "Enter" || ev.key === " ") { ev.preventDefault(); act(); } });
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
    openModal($("browse-modal"));
  }
  function closeBrowse() { closeModal($("browse-modal")); }
  var browseSeq = 0;
  function loadBrowse(dir) {
    // Until this folder is listed, browseDir is still the previous one: neither button may act on it.
    var seq = ++browseSeq; $("browse-usefolder").disabled = true; $("browse-up").disabled = true;
    api("browse", { dir: dir }).then(function (r) {
      if (seq !== browseSeq) return;
      if (failed(r)) {
        if (dir !== "/sdcard" && r.code !== "ERR_TIMEOUT") { loadBrowse("/sdcard"); return; }
        $("browse-list").innerHTML = ""; mutedRow($("browse-list"), errText(r)); return;
      }
      browseDir = r.dir; browseParent = r.parent || "/"; $("browse-usefolder").disabled = false;
      $("browse-path").textContent = r.dir;
      var list = $("browse-list"), hadFocus = list.contains(document.activeElement); list.innerHTML = "";
      var ents = (r.entries || []).filter(function (e) { return !isFolderMode(mode) || e.type === "dir"; }).slice().sort(function (a, b) {
        if ((a.type === "dir") !== (b.type === "dir")) return a.type === "dir" ? -1 : 1;
        return a.name < b.name ? -1 : (a.name > b.name ? 1 : 0);
      });
      if (!ents.length) mutedRow(list, T("browse_empty"));
      ents.forEach(function (e) {
        var row = document.createElement("div"); row.className = "browse-row";
        row.textContent = (e.type === "dir" ? "📁 " : "📄 ") + e.name;
        clickable(row, function () {
          if (e.type === "dir") loadBrowse(browseDir.replace(/\/+$/, "") + "/" + e.name);
          else if (!isFolderMode(mode)) { $("path").value = browseDir.replace(/\/+$/, "") + "/" + e.name; closeBrowse(); }
        });
        list.appendChild(row);
      });
      $("browse-up").disabled = (r.dir === "/");
      if (hadFocus) (list.querySelector('[role="button"]') || $("browse-close")).focus();   // the row that had focus is gone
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
  function logLine(s) { var l = $("log"); l.textContent += (l.textContent ? "\n" : "") + s; l.scrollTop = l.scrollHeight; }
  function phaseText(p) { var k = "phase_" + (p || "starting"); var s = T(k); return s === k ? (p || "") : s; }

  // The card opens below the Install button, off a phone's screen: bring it (and its Cancel) into view.
  function showProgress() {
    var c = $("progress-card"); c.classList.remove("hidden"); $("cancel-btn").disabled = false;
    c.scrollIntoView({ block: "end" });
  }
  function setBar(n) { $("bar").style.width = n + "%"; $("bar").parentNode.setAttribute("aria-valuenow", n); }

  function finishInstall(p) {
    clearTimeout(timer); timer = null; curOpid = null;
    var bad = p.error || (p.result && !p.result.ok) || (p.results && !p.installed);
    setBar(bad ? 0 : 100); $("cancel-btn").disabled = true;
    $("phase-text").textContent = T(p.error === "ERR_CANCELLED" ? "msg_cancelled" : bad ? "err_generic" : "phase_done");
    $("install-btn").disabled = false;
    if (p.results !== undefined) {
      logLine(T("msg_batch_done", { ok: p.installed, total: p.total }));
      p.results.forEach(function (r) {
        if (!r.ok) logLine("✕ " + (r.file || "") + ": " + (r.code === "ERR_ALREADY_MOUNTED" ? T("err_mounted", { tool: toolLabel(r.by) }) : errText(r)) + (r.hint ? "\n  💡 " + T("hint_" + r.hint) : ""));
      });
    }
    else if (p.result) {
      if (p.result.ok) {
        if (p.result.systemed) {
          logLine(T("msg_install_systemed", { loc: p.result.location || "" }));
          if (p.result.apks) logLine(T("msg_detail_apks", { n: p.result.apks }));
          if (p.result.hide_hint) showMountHide();
        } else {
          logLine(p.result.updated ? (p.result.package && p.result.package !== "unknown" ? T("msg_installed_updated") + " (" + p.result.package + ")" : T("msg_installed_updated")) : T("msg_installed_ok", { pkg: p.result.package || "" }));
          if (p.result.installer) logLine(T("msg_detail_source", { installer: p.result.installer, initiating: p.result.initiating || "-" }));
          if (p.result.deep) logLine(T("msg_detail_deep"));
          if (p.result.apks) logLine(T("msg_detail_apks", { n: p.result.apks }));
        }
      } else if (p.result.code === "ERR_ALREADY_MOUNTED") {
        confirmDialog({ title: T("opt_make_system"), msg: T("ui_sm_collision", { tool: toolLabel(p.result.by) }), onOk: function () { runInstall(true); } });
      } else if (p.result.code === "ERR_BUSY") { logLine(T("ui_sm_busy")); }
      else { logLine(T("msg_installed_fail", { msg: errText(p.result) })); if (p.result.hint) logLine("💡 " + T("hint_" + p.result.hint)); }
    } else if (p.error === "ERR_CANCELLED") { logLine(T("msg_cancelled")); }
    else if (p.error) { logLine(T("msg_installed_fail", { msg: errText(p) })); }
    $("progress-card").scrollIntoView({ block: "end" });   // the log has grown: show how it ended
  }
  function poll(opid, miss) {
    miss = miss || 0;
    apiRaw("progress", opid).then(function (p) {
      if (opid !== curOpid) return;   // another install took the card: this chain ends
      // An unreadable reply says nothing about the op, which may well be running: only the backend ends it
      // (it answers ERR_VANISHED for a dead worker). Keep asking, less often, with Cancel still there.
      if (!p || (!p.phase && !p.done)) { timer = setTimeout(function () { poll(opid, miss + 1); }, miss < 3 ? 800 : 3000); return; }
      if (!p.done) setBar(p.percent || 0);   // the end state is finishInstall's: a failure is not a full bar
      $("phase-text").textContent = phaseText(p.phase);
      if (p.item) { var ln = phaseText(p.phase) + ": " + p.item; if (ln !== lastItemLog) { logLine(ln); lastItemLog = ln; } }
      if (p.done) finishInstall(p);
      else { clearTimeout(timer); timer = setTimeout(function () { poll(opid, 0); }, 800); }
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
    $("log").textContent = ""; lastItemLog = ""; setBar(0); showProgress();
    $("install-btn").disabled = true; $("phase-text").textContent = T("phase_starting");
    api("install", args).then(function (r) {
      if (!r.ok || !r.opid) { if (!curOpid) $("install-btn").disabled = false; logLine(errText(r)); if (r.code === "ERR_TIMEOUT") reattachOps(); return; }
      curOpid = r.opid; poll(r.opid);
    });
  }
  $("install-btn").addEventListener("click", function () { runInstall(false); });
  $("cancel-btn").addEventListener("click", function () {
    if (curOpid) apiRaw("cancel", curOpid);   // the op reports its own end, after it has cleaned up
  });

  // --- options (persisted in config.json) -------------------------------
  // The shared cs-dropdown auto-enhances every data-cs select on load; a programmatic .value fires no
  // change/childList, so re-sync the themed trigger with csSync after setting a value.
  function csSyncSel(id) { var s = $(id); if (s && typeof csSync === "function") csSync(s); }
  var users = [{ id: 0, name: "" }];
  function renderUsers() {
    var sel = $("o-user"), cur = sel.value; sel.innerHTML = "";
    users.forEach(function (u) {
      var o = document.createElement("option");
      o.value = u.id; o.textContent = u.name ? (u.name + " (" + u.id + ")") : T("user_n", { id: u.id });
      sel.appendChild(o);
    });
    if (cur !== "") sel.value = cur;
  }
  function loadUsers() {
    return api("list-users", {}).then(function (r) { if (r && r.users && r.users.length) users = r.users; })
      .catch(function () {}).then(function () { renderUsers(); loadOptions(); });
  }
  // The form is only trustworthy once the saved config is in it. Until then nothing is written back, or a
  // failed read would overwrite the user's saved options with the form defaults.
  var optionsLoaded = false, formEdits = 0;   // formEdits: user changes so far, so a late read never undoes a newer one
  var savedConfig = {};
  function fillOptions(c) {
    $("o-spoof").checked = c.spoof_installer !== false;
    $("o-spoofpkg").value = c.spoof_installer_pkg || "com.android.vending";
    $("o-deepspoof").checked = c.deep_spoof !== false;
    $("o-grant").checked = !!c.grant_all_perms;
    $("o-test").checked = c.allow_test !== false;
    $("o-lowsdk").checked = c.bypass_low_target_sdk !== false;
    // The saved user may be missing from the list (it failed to load, or the profile is locked): keep it
    // selectable, or the next save would silently move the target to user 0.
    var tu = c.target_user != null ? c.target_user : 0;
    if (!users.some(function (u) { return String(u.id) === String(tu); })) { users = users.concat({ id: tu, name: "" }); renderUsers(); }
    $("o-user").value = tu;
    setRadio("verifier", c.verifier_mode || "restore");
    setRadio("devverif", c.devverif_mode || "restore");
    updateVerifierWarn();
    csSyncSel("o-user");
  }
  function loadOptions() {
    if ($("set-theme")) { $("set-theme").value = Shell.getTheme(); csSyncSel("set-theme"); }
    var edits = formEdits;
    api("config-get", {}).then(function (c) {
      if (failed(c)) return;
      savedConfig = c.config === null ? {} : c;   // nothing saved yet: show the backend defaults
      if (edits === formEdits) fillOptions(savedConfig);   // else the form holds a newer change, about to be saved
      optionsLoaded = true;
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
      if (failed(h)) return;   // unknown is not "clean": keep what is on screen
      var box = $("verifier-residue"); if (box) box.classList.toggle("hidden", !(h && h.is_tell));
    });
  }
  $("verifier-clean-btn").addEventListener("click", function () {
    confirmDialog({ title: T("opt_verifier_head"), msg: T("verifier_residue_confirm"), onOk: function () {
      api("verifier-clean", {}).then(function (r) { if (failed(r)) notice(errText(r)); checkVerifierResidue(); });
    } });
  });
  if ($("set-theme")) $("set-theme").onchange = function () { Shell.applyTheme(this.value); };
  // Say it, and put the switches back to what is stored: a change that was not saved must not look saved.
  function notSaved() { notice(T("err_save")); fillOptions(savedConfig); loadOptions(); }
  var saveTimer = null;
  function saveOptions() {
    clearTimeout(saveTimer);
    if (!optionsLoaded) { notSaved(); return; }
    formEdits++;
    saveTimer = setTimeout(function () {
      var u = parseInt($("o-user").value, 10); if (isNaN(u) || u < 0) u = 0;
      var c = {
        spoof_installer: $("o-spoof").checked,
        spoof_installer_pkg: ($("o-spoofpkg").value.trim() || "com.android.vending"),
        deep_spoof: $("o-deepspoof").checked,
        grant_all_perms: $("o-grant").checked,
        allow_test: $("o-test").checked,
        bypass_low_target_sdk: $("o-lowsdk").checked,
        target_user: u,
        verifier_mode: getRadio("verifier"),
        devverif_mode: getRadio("devverif")
      };
      api("config-set", c).then(function (r) { if (failed(r)) notSaved(); else savedConfig = Object.assign({}, savedConfig, c); });
    }, 300);
  }
  $("tab-options").addEventListener("change", function (e) {
    var t = e.target; if (t && (t.id === "set-theme" || t.id === "set-density")) return;   // appearance is Shell-handled, not config
    updateVerifierWarn(); saveOptions();
  });
  $("o-spoofpkg").addEventListener("input", saveOptions);

  // --- about ------------------------------------------------------------
  function loadAbout() { api("version", {}).then(function (r) { if (r.version) $("ver").textContent = r.version + " (" + r.versionCode + ")"; }); }

  // --- restore install-source + activity log ----------------------------
  function pollSimple(opid, done, miss) {
    miss = miss || 0;
    apiRaw("progress", opid).then(function (p) {
      // unreadable reply: the op may be running, so keep asking (the backend ends a dead one itself)
      if (!p || (!p.phase && !p.done)) { setTimeout(function () { pollSimple(opid, done, miss + 1); }, miss < 3 ? 800 : 3000); return; }
      if (p.done) done(p); else setTimeout(function () { pollSimple(opid, done, 0); }, 800);
    });
  }
  var restoreSel = null;
  function fmtTs(ts) {
    var m = /^(\d{4})(\d{2})(\d{2})T(\d{2})(\d{2})/.exec(ts || "");
    return m ? (m[1] + "-" + m[2] + "-" + m[3] + " " + m[4] + ":" + m[5]) : (ts || "");
  }
  function closeRestore() { closeModal($("restore-modal")); }
  function openRestore() {
    restoreSel = null; $("restore-confirm").disabled = true;
    openModal($("restore-modal"));
    var list = $("restore-list"); list.innerHTML = "";
    mutedRow(list, T("phase_starting"));
    api("list-backups", {}).then(function (r) {
      var bks = (r && r.backups) ? r.backups : [];
      list.innerHTML = "";
      if (!bks.length) { mutedRow(list, failed(r) ? errText(r) : T("restore_empty")); return; }
      bks.forEach(function (bk) {
        var row = document.createElement("div"); row.className = "browse-row";
        var head = document.createElement("div");
        var st = document.createElement("strong"); st.textContent = fmtTs(bk.ts);
        head.appendChild(st);
        head.appendChild(document.createTextNode(" · " + T(bk.kind === "prerestore" ? "restore_kind_prerestore" : "restore_kind_spoof")));
        var note = document.createElement("div"); note.className = "muted"; note.style.fontSize = "11px"; note.textContent = bk.note || "";
        row.appendChild(head); row.appendChild(note);
        clickable(row, function () {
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
      if (!r.ok || !r.opid) { $("restore-status").textContent = errText(r); return; }
      pollSimple(r.opid, function (p) {
        if (p.restored) { $("restore-status").textContent = T("msg_restore_ok"); loadActivity(); }
        else if (p.error === "ERR_NO_BACKUP") $("restore-status").textContent = T("msg_restore_none");
        else $("restore-status").textContent = T("msg_restore_fail", { msg: errText(p) });
      });
    });
  });
  // --- app picker (spoof existing source / make system) -----------------
  var appPickCb = null, appList = [];
  function closeAppPicker() { closeModal($("app-modal")); }
  function renderApps(filter) {
    var list = $("app-list"); list.innerHTML = "";
    var f = (filter || "").toLowerCase();
    var shown = appList.filter(function (p) { return !f || p.toLowerCase().indexOf(f) >= 0; });
    if (!shown.length) { mutedRow(list, T("app_empty")); return; }
    shown.forEach(function (p) {
      var row = document.createElement("div"); row.className = "browse-row"; row.textContent = p;
      clickable(row, function () { var cb = appPickCb; closeAppPicker(); if (cb) cb(p); });
      list.appendChild(row);
    });
  }
  function openAppPicker(titleKey, cb) {
    appPickCb = cb; $("app-title").textContent = T(titleKey);
    $("app-filter").value = ""; $("app-filter").setAttribute("placeholder", T("app_filter"));
    openModal($("app-modal"));
    var list = $("app-list"); list.innerHTML = "";
    mutedRow(list, T("phase_starting"));
    appList = [];
    api("list-apps", {}).then(function (r) {
      if (failed(r)) { list.innerHTML = ""; mutedRow(list, errText(r)); return; }
      appList = r.apps || []; renderApps($("app-filter").value);
    });
  }
  $("app-close").addEventListener("click", closeAppPicker);
  $("app-modal").addEventListener("click", function (e) { if (e.target === $("app-modal")) closeAppPicker(); });
  $("app-filter").addEventListener("input", function () { renderApps($("app-filter").value); });

  // One question at a time: a second one waits, it never replaces the text (and the OK action) of the first.
  var confirmOpen = false, confirmQueue = [];
  function confirmDialog(opts) {
    if (confirmOpen) { confirmQueue.push(opts); return; }
    confirmOpen = true;
    $("confirm-title").textContent = opts.title || "";
    $("confirm-msg").textContent = opts.msg || "";
    var wrap = $("confirm-check-wrap"), chk = $("confirm-check");
    if (opts.checkLabel) { $("confirm-check-label").textContent = opts.checkLabel; chk.checked = false; wrap.classList.remove("hidden"); }
    else wrap.classList.add("hidden");
    var cancel = $("confirm-cancel"), okb = $("confirm-ok");
    if (opts.info) { cancel.classList.add("hidden"); okb.textContent = opts.okLabel || T("confirm_ok"); }
    else { cancel.classList.remove("hidden"); okb.textContent = T("confirm_ok"); }
    function close() {
      if (!confirmOpen) return;
      confirmOpen = false; closeModal($("confirm-modal"));
      if (confirmQueue.length) setTimeout(function () { if (!confirmOpen && confirmQueue.length) confirmDialog(confirmQueue.shift()); }, 0);
    }
    okb.onclick = function () { close(); if (opts.onOk) opts.onOk(chk.checked); };
    cancel.onclick = close; $("confirm-close").onclick = close;
    $("confirm-modal").onclick = function (e) { if (e.target === $("confirm-modal")) close(); };
    openModal($("confirm-modal"));
  }
  function showMountHide() {
    confirmDialog({ title: T("ui_mount_hide_title"), msg: T("ui_mount_hide_body"), info: true, okLabel: T("ui_mount_hide_got") });
  }

  $("spoof-existing-btn").addEventListener("click", function () {
    openAppPicker("opt_spoof_existing", function (pkg) {
      confirmDialog({ title: T("opt_spoof_existing"), msg: T("confirm_spoof", { pkg: pkg }), onOk: function () {
        $("spoof-existing-status").textContent = T("phase_starting");
        api("spoof-source", { pkg: pkg }).then(function (r) {
          if (!r.ok || !r.opid) { $("spoof-existing-status").textContent = errText(r); return; }
          pollSimple(r.opid, function (p) {
            if (p.package && !p.error) $("spoof-existing-status").textContent = T("msg_spoof_ok", { pkg: p.package });
            else if (p.error === "ERR_SYSTEM_APP") $("spoof-existing-status").textContent = T("msg_spoof_system");
            else $("spoof-existing-status").textContent = T("msg_spoof_fail", { msg: errText(p) });
          });
        });
      } });
    });
  });

  var sysmountSeq = 0;
  function loadSysmounts(refocus) {   // refocus: the caller disabled the button that had focus, so it is nowhere now
    var cap = $("sysmount-cap"), seq = ++sysmountSeq;   // a late answer to an older call never repaints a newer one
    if (cap) api("sysmount-status", {}).then(function (s) {
      if (seq !== sysmountSeq) return;
      cap.textContent = failed(s) ? errText(s) : (s && s.live_capable) ? T("ui_sysmount_live") : (s && s.metamodule) ? T("ui_sysmount_reboot") : T("ui_sysmount_nonomount");
    });
    api("sysmount-list", {}).then(function (r) {
      var el = $("sysmount-list"); if (!el || seq !== sysmountSeq) return;
      var hadFocus = refocus || el.contains(document.activeElement); el.innerHTML = "";
      var ms = (r && r.mounts) ? r.mounts : [];
      if (!ms.length) { var em = document.createElement("div"); em.className = "muted"; em.style.fontSize = "12px"; em.textContent = failed(r) ? errText(r) : T("sysmount_none"); el.appendChild(em); if (hadFocus) $("make-system-btn").focus(); return; }
      var rowHma = {};
      ms.forEach(function (m) {
        var row = document.createElement("div"); row.className = "switch";
        var box = document.createElement("div"); box.style.flex = "1";
        var lbl = document.createElement("span"); lbl.className = "lbl"; lbl.textContent = m.package + " (" + m.sub + ")";
        var hma = document.createElement("div"); hma.className = "muted"; hma.style.fontSize = "11px"; rowHma[m.package] = hma;
        box.appendChild(lbl); box.appendChild(hma);
        var del = document.createElement("button"); del.className = "btn sec"; del.textContent = "✕"; del.title = T("sysmount_remove"); del.setAttribute("aria-label", T("sysmount_remove") + " " + m.package);
        del.addEventListener("click", function () {
          confirmDialog({ title: T("sysmount_remove"), msg: m.package + " (" + m.sub + ")", onOk: function () {
            del.disabled = true; api("sysmount-del", { pkg: m.package }).then(function (r) { if (failed(r)) notice(errText(r)); loadSysmounts(true); });
          } });
        });
        row.appendChild(box); row.appendChild(del); el.appendChild(row);
      });
      if (hadFocus) (el.querySelector("button") || $("make-system-btn")).focus();   // the button that had focus is gone
      var pkgs = ms.map(function (m) { return m.package; });
      if (pkgs.length) api("hma-status", { packages: pkgs }).then(function (h) {
        if (seq !== sysmountSeq) return;
        var inst = h && h.hma_installed, map = {};
        ((h && h.results) || []).forEach(function (x) { map[x.package] = x.hidden; });
        Object.keys(rowHma).forEach(function (p) {
          rowHma[p].textContent = failed(h) ? errText(h) : !inst ? T("ui_sm_hma_noapp") : map[p] ? T("ui_sm_hma_ok") : T("ui_sm_hma_warn");
        });
      });
    });
  }
  $("sysmount-verify-btn").addEventListener("click", function () {
    var out = $("sysmount-verify-out"); out.textContent = T("phase_starting");
    api("sysmount-verify", {}).then(function (r) {
      out.innerHTML = ""; var ms = (r && r.mounts) ? r.mounts : [];
      if (!ms.length) { var e = document.createElement("div"); e.className = "muted"; e.style.fontSize = "12px"; e.textContent = failed(r) ? errText(r) : T("sysmount_none"); out.appendChild(e); return; }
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
      if (!r.ok || !r.opid) { $("make-system-status").textContent = errText(r); return; }
      pollSimple(r.opid, function (p) {
        if (p.code === "ERR_ALREADY_MOUNTED") {
          confirmDialog({ title: T("opt_make_system"), msg: T("ui_sm_collision", { tool: toolLabel(p.by) }), onOk: function () { runMakeSystem(pkg, priv, true); } });
        } else if (p.code === "ERR_BUSY" || p.error === "ERR_BUSY") { $("make-system-status").textContent = T("ui_sm_busy"); }
        else if (p.package && !p.error) { $("make-system-status").textContent = T(p.live ? "msg_system_ok_live" : "msg_system_ok_reboot", { pkg: p.package }) + (p.source_cleared === false ? " " + T("msg_source_kept") : ""); loadSysmounts(); if (p.hide_hint) showMountHide(); }
        else $("make-system-status").textContent = T("msg_system_fail", { msg: errText(p) });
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
      if (!ents.length) { el.textContent = failed(r) ? errText(r) : T("about_activity_empty"); return; }
      el.textContent = ents.slice().reverse().map(function (e) {
        return (e.ts ? e.ts.replace("T", " ").replace("Z", "") + "  " : "") + (e.msg || "");
      }).join("\n");
    });
  }

  // reattach to a still-running detached op after the WebUI is reopened, so a long install the user
  // navigated away from keeps showing progress instead of a blank card.
  function reattachOps() {
    api("list-ops", {}).then(function (r) {
      if (!r || !r.ops || curOpid) return;
      // Only an install belongs on this card, and the newest one: other ops have their own status line.
      var live = r.ops.filter(function (o) { return o.opid && o.progress && !o.progress.done && /^install-/.test(o.progress.verb || ""); });
      if (!live.length) return;
      curOpid = live[live.length - 1].opid;
      showProgress(); $("install-btn").disabled = true; poll(curOpid);
    });
  }

  // --- boot -------------------------------------------------------------
  if (window.I18N.primeFromCache) window.I18N.primeFromCache();   // paint the saved language before the async config-get (no English flash)
  Shell.applyTheme(Shell.getTheme());
  api("config-get", {}).then(function (c) {
    var lang = (c && c.language && c.language !== "auto") ? c.language : null;
    // No picker here, so without an explicit choice the UI follows the device, not the last language painted.
    window.I18N.init(lang || "auto").then(function () { selectMode(mode); });
  });
  loadUsers();
  loadAbout();
  initVdlu();
  document.addEventListener("webui:i18n-applied", function () {
    renderUsers(); selectMode(mode);
    // Texts written from a read keep the language they were written in: read again for the tab on screen.
    var on = document.querySelector("nav button.active"), tab = on && on.getAttribute("data-tab");
    if (tab === "options") loadSysmounts(); else if (tab === "about") loadActivity();
    // After init, never before: init merges the language it was started with, and would put that one back on top.
    if (_vdluInit && VDLU.applyI18n) _vdluInit.then(function () { return loadVdluI18n(currentUiLang()); })
      .then(function (d) { VDLU.applyI18n(d || VDLU.i18n || {}); }).catch(function () {});
  });
  reattachOps();
})();
