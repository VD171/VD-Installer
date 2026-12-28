#!/usr/bin/env python3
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
"""Drive the WebUI in a real browser against a stubbed ksu.exec. Usage: webui-flow-test.py [--layout] [webroot]. Needs playwright and Chrome."""
import os, re, sys, json, threading, http.server, functools, shutil
from playwright.sync_api import sync_playwright
LAYOUT='--layout' in sys.argv
ARGS=[a for a in sys.argv[1:] if a!='--layout']
ROOT=ARGS[0] if ARGS else 'module/webroot'
CHROME=os.environ.get('CHROME') or next((c for c in map(shutil.which,('google-chrome','chromium','chromium-browser')) if c),None)
MISS=[]
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(s,*a): pass
    def send_error(s,code,*a,**k):
        if code==404: MISS.append(s.path)
        return super().send_error(code,*a,**k)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(H,directory=ROOT)); threading.Thread(target=srv.serve_forever,daemon=True).start()
URL='http://127.0.0.1:%d/index.html'%srv.server_port
STUB='''
window.__calls=[];window.__ov=%s;window.__saved=[];
var CFG={spoof_installer:false,spoof_installer_pkg:"com.my.store",deep_spoof:false,verifier_mode:"always_on",devverif_mode:"restore",grant_all_perms:true,allow_test:false,bypass_low_target_sdk:false,target_user:10,language:"auto"};
window.ksu={exec:function(cmd,o,cb){
 var m=/helper\\.sh (\\S+) '([^']*)'/.exec(cmd),v=m?m[1]:"raw",a=null;if(m){try{a=decodeURIComponent(escape(atob(m[2])));a=JSON.parse(a);}catch(e){}}
 window.__t0=window.__t0||performance.now(); window.__calls.push([v,a]); (window.__raw=window.__raw||[]).push(cmd);
 var R={"config-get":CFG,"list-users":{ok:true,users:[{id:0,name:""},{id:10,name:"Work"}]},version:{ok:true,version:"v1",versionCode:"1"},
 "list-ops":{ok:true,ops:[]},"verifier-health":{ok:true,is_tell:false},"list-apps":{ok:true,apps:["com.a.b","com.c.d"]},"list-backups":{ok:true,backups:[]},
 browse:{ok:true,dir:(a&&a.dir)||"/sdcard",parent:"/",entries:[{name:"sub",type:"dir",size:0},{name:"x.apk",type:"apk",size:1}]},
 "sysmount-status":{ok:true},"sysmount-list":{ok:true,mounts:[]},"sysmount-verify":{ok:true,mounts:[]},history:{ok:true,entries:[]},"config-set":{ok:true,saved:true},install:{ok:true,opid:"o1"},progress:{ok:true,phase:"mounting",percent:40,done:false}};
 if(v=="config-set"){window.__saved.push(a);}
 if(window.__ov.BLOCK){var t0=performance.now();while(performance.now()-t0<window.__ov.BLOCK);} var ov=window.__ov[v];var out=(ov===undefined)?JSON.stringify(R[v]||{}):(typeof ov=="string"?ov:JSON.stringify(ov));
 var d=(window.__ov["delay:"+v]||5); if(ov==="HANG")return;
 if(window.__ov.SYNC){ if(window[cb]) window[cb](0,out,""); return; }
 setTimeout(function(){ if(window[cb]) window[cb](0,out,""); },d);
}};'''
res=[]
def ck(n,c,x=''): res.append(c); print(('PASS ' if c else 'FAIL ')+n+(('  -> '+str(x)) if not c else ''))
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=CHROME)
    if LAYOUT:
        c=b.new_context(viewport={'width':360,'height':800}); g=c.new_page(); g.add_init_script(STUB%'{}'); g.goto(URL); g.wait_for_timeout(300)
        wide=g.evaluate("""async()=>{const out=[],d=document.documentElement;
          for(const s of [0.85,1,1.2]){Shell.applyScale(s);
            for(const l of I18N.AVAILABLE){await I18N.init(l);
              for(const t of ['install','options','updates','about']){const e=document.getElementById('tabbtn-'+t);e.click();
                const o=d.scrollWidth-d.clientWidth; if(o>0)out.push([s,l,t,o]);
                const n=e.parentNode,r=e.getBoundingClientRect(),q=n.getBoundingClientRect(); if(r.right>q.right+1||r.left<q.left-1)out.push([s,l,t,'tab hidden']);}}}
          return out}""")
        ck('no sideways scroll and every tab in view on a 360px screen (3 scales, all languages)',not wide,str(len(wide))+' '+str(wide[:12]))
        b.close(); sys.exit(0 if all(res) else 1)
    def page(ov={},loc='en-US',init=''):
        c=b.new_context(locale=loc,viewport={'width':412,'height':900}); g=c.new_page(); g.errs=[]
        g.on('pageerror',lambda e:g.errs.append(str(e))); g.add_init_script(STUB%json.dumps(ov)+init); g.goto(URL); g.wait_for_timeout(500); return g
    g=page(); ck('no command runs with the manager\'s umask 0',g.evaluate("__raw.length>0&&__raw.every(c=>c.startsWith('umask 022; '))"))
    ck('boots without a JS error',not g.errs,g.errs)
    ck('the page asks for no file that is missing (icon included)',not MISS,MISS)
    g=page(init="window.__csp=[];document.addEventListener('securitypolicyviolation',e=>__csp.push(e.violatedDirective+' '+e.blockedURI));"); [g.click('#tabbtn-'+t) for t in ('options','updates','about')]; g.wait_for_timeout(300); own=g.evaluate("__csp.slice()")
    g.evaluate("(()=>{var s=document.createElement('script');s.textContent='window.__inl=1';document.head.appendChild(s)})()"); g.wait_for_timeout(100)
    ck('the page carries its own CSP: nothing of ours breaks it, an inline script never runs',not own and not g.evaluate("window.__inl||0") and g.evaluate("__csp.length>0"),(own,g.evaluate("window.__inl||0")))
    ck('saved config reaches the form',g.input_value('#o-spoofpkg')=='com.my.store' and g.evaluate("document.getElementById('o-user').value")=='10')
    g=page({'config-get':'garbage'}); g.click('#tabbtn-options'); g.evaluate("(()=>{var e=document.getElementById('o-grant');e.checked=!e.checked;e.dispatchEvent(new Event('change',{bubbles:true}))})()"); g.wait_for_timeout(500)
    ck('a failed config read is never written back',g.evaluate('__saved.length')==0,g.evaluate('JSON.stringify(__saved)'))
    g=page({'delay:config-get':1500}); g.click('#tabbtn-options'); g.evaluate("(()=>{var e=document.getElementById('o-grant');e.checked=!e.checked;e.dispatchEvent(new Event('change',{bubbles:true}))})()"); g.wait_for_timeout(500)
    ck('an early change never saves the form defaults',g.evaluate('__saved.length')==0,g.evaluate('JSON.stringify(__saved)'))
    g=page({'config-get':{'ok':True,'config':None}}); ck('no saved config shows the backend defaults',g.evaluate("document.getElementById('o-spoof').checked && document.getElementById('o-test').checked"))
    g=page({'delay:config-get':900}); g.click('.mode[data-mode=batch]'); g.wait_for_timeout(1300)
    ck('an early mode choice survives the boot',g.get_attribute('.mode[data-mode=batch]','aria-pressed')=='true')
    g=page(loc='de-DE'); g.wait_for_timeout(300)
    ck('theme trigger follows the language on first open',g.evaluate("(()=>{var s=document.getElementById('set-theme');return s._csTrig.textContent===s.options[s.selectedIndex].textContent})()"),g.evaluate("(()=>{var s=document.getElementById('set-theme');return [s._csTrig.textContent,s.options[s.selectedIndex].textContent]})()"))
    ck('nameless user is localized on first open',g.evaluate("document.getElementById('o-user').options[0].textContent")=='Nutzer 0',g.evaluate("document.getElementById('o-user').options[0].textContent"))
    g.evaluate("document.getElementById('path').value='/sdcard/x.apk'"); g.click('#install-btn'); g.wait_for_timeout(400)
    ck('every phase is localized',g.inner_text('#phase-text')!='mounting',g.inner_text('#phase-text'))
    en=page(); lab=en.evaluate("[...document.querySelectorAll('[role=tablist],[id$=-close]')].map(e=>e.getAttribute('aria-label'))"); de=g.evaluate("[...document.querySelectorAll('[role=tablist],[id$=-close]')].map(e=>e.getAttribute('aria-label'))")
    ck('aria labels are localized',all(a!=b for a,b in zip(lab,de)),de)
    g=page(); g.click('#browse-btn'); g.wait_for_timeout(200); g.focus('#browse-list .browse-row'); g.keyboard.press('Enter'); g.wait_for_timeout(200)
    esc=[]
    for i in range(8):
        g.keyboard.press('Tab'); esc.append(g.evaluate("!!document.activeElement.closest('#browse-modal')"))
    ck('Tab stays inside the dialog',all(esc),esc)
    g.keyboard.press('Escape'); ck('Escape closes and returns focus',g.evaluate("document.getElementById('browse-modal').classList.contains('hidden') && document.activeElement.id=='browse-btn'"),g.evaluate('document.activeElement.id'))
    g=page({'progress':{'ok':True,'phase':'done','done':True,'result':{'ok':True,'systemed':True,'hide_hint':True}},'delay:progress':400}); g.evaluate("document.getElementById('path').value='/x.apk'"); g.click('#install-btn'); g.click('#browse-btn'); g.wait_for_timeout(900); g.keyboard.press('Escape')
    ck('Escape closes the top dialog only',g.evaluate("document.getElementById('confirm-modal').classList.contains('hidden') && !document.getElementById('browse-modal').classList.contains('hidden')"))
    g=page({'list-apps':'garbage'}); g.click('#tabbtn-options'); g.click('#make-system-btn'); g.wait_for_timeout(200)
    ck('a list error is not shown as an empty list',g.inner_text('#app-list').strip() not in ('','No apps found.'),g.inner_text('#app-list'))
    g=page(); g.click('#tabbtn-options'); g.wait_for_timeout(100)
    miss=g.evaluate("""()=>{function nm(e){if(e.getAttribute('aria-label'))return 1;var l=e.getAttribute('aria-labelledby');if(l&&l.split(' ').some(i=>document.getElementById(i)&&document.getElementById(i).textContent.trim()))return 1;if(e.labels&&[...e.labels].some(x=>x.textContent.trim()))return 1;return (e.tagName=='BUTTON'&&!e.classList.contains('cs-trigger')&&(e.textContent.trim()||e.title))?1:0}
      return [...document.querySelectorAll('input,button')].filter(e=>!nm(e)&&e.id!='confirm-check'&&!e.closest('#tab-updates')).map(e=>e.id||e.className+':'+e.textContent)}""")
    ck('every control has an accessible name',not miss,miss)
    g=page({'SYNC':1}); ck('dropdowns are named even when the backend answers before the page is ready',g.evaluate("['set-theme','o-user'].every(i=>(document.getElementById(i)._csTrig.getAttribute('aria-labelledby')||'').length>0)"))
    ck('tabs use a roving tabindex',g.evaluate("[...document.querySelectorAll('[role=tab]')].filter(t=>t.tabIndex==0).length")==1)
    g=page({'progress':{'ok':True,'phase':'done','done':True,'error':'ERR_PATH','message':'apk not found'}},'de-DE'); g.wait_for_timeout(200); g.evaluate("document.getElementById('path').value='/x.apk'"); g.click('#install-btn'); g.wait_for_timeout(300)
    ck('a failed install says why, never Done',g.evaluate("I18N.t('err_path')") in g.inner_text('#log') and g.inner_text('#phase-text')!=g.evaluate("I18N.t('phase_done')") and g.is_enabled('#install-btn'),g.inner_text('#log'))
    g=page(init='(()=>{var o=setTimeout;window.setTimeout=(f,d)=>o(f,d==60000?300:d)})();',ov={'list-apps':'HANG'}); g.click('#tabbtn-options'); g.click('#make-system-btn'); g.wait_for_timeout(700)
    ck('a hung helper ends as an error',g.inner_text('#app-list')==g.evaluate("I18N.t('err_timeout')")!='err_timeout' and not g.errs,(g.inner_text('#app-list'),g.errs))
    g=page(); g.click('#tabbtn-options'); g.click('#make-system-btn'); g.wait_for_timeout(200); g.focus('#app-list .browse-row'); g.keyboard.press('Enter'); g.wait_for_timeout(100)
    ck('picker to confirm works by keyboard',g.is_visible('#confirm-check-wrap') and g.evaluate("document.getElementById('confirm-check-label').textContent.length>0"))
    g.keyboard.press('Escape'); ck('focus returns after picker and confirm',g.evaluate('document.activeElement.id')=='make-system-btn')
    g=page({'progress':{'ok':False,'phase':'done','done':True,'error':'ERR_CANCELLED','message':'cancelled'}}); g.evaluate("document.getElementById('path').value='/x.apk'"); g.click('#install-btn'); g.wait_for_timeout(300)
    ck('a cancelled install leaves no full bar and nothing to cancel',g.evaluate("document.getElementById('bar').parentNode.getAttribute('aria-valuenow')=='0'&&document.getElementById('cancel-btn').disabled"))
    ck('the end of the log is on screen',g.evaluate("document.getElementById('log').getBoundingClientRect().bottom<=innerHeight"))
    ck('a cancelled install ends as cancelled',g.inner_text('#phase-text')=='Cancelled.' and g.is_enabled('#install-btn'),g.inner_text('#phase-text'))
    g=page(); g.click('.mode[data-mode=batch]'); g.click('#browse-btn'); g.wait_for_timeout(200); ready=g.is_enabled('#browse-usefolder'); g.evaluate("window.__ov['delay:browse']=600"); g.click('#browse-list .browse-row'); g.wait_for_timeout(100)
    ck('a folder cannot be used before it is listed',ready and g.is_disabled('#browse-usefolder'))
    g.wait_for_timeout(700); g.click('#browse-usefolder'); ck('the listed folder is the one used',g.input_value('#path')=='/sdcard/sub',g.input_value('#path'))
    g=page({'list-users':{'ok':False}}); g.click('#tabbtn-options'); g.evaluate("(()=>{var e=document.getElementById('o-grant');e.checked=!e.checked;e.dispatchEvent(new Event('change',{bubbles:true}))})()"); g.wait_for_timeout(500)
    ck('a failed user list keeps the saved target user',g.evaluate('__saved.length&&__saved[0].target_user')==10,g.evaluate('JSON.stringify(__saved)'))
    g=page({'list-ops':{'ok':True,'ops':[{'opid':'a','progress':{'verb':'spoof-existing','phase':'spoofing','done':False}},{'opid':'b','progress':{'verb':'install-single','phase':'installing','done':False}}]}}); g.wait_for_timeout(200)
    ck('reattach follows the install, not another op',g.evaluate("__calls.filter(c=>c[0]=='progress').map(c=>c[1])[0]")=='b',g.evaluate("JSON.stringify(__calls.filter(c=>c[0]=='progress'))"))
    g=page({'progress':{'ok':False,'phase':'done','done':True,'installed':1,'total':2,'results':[{'file':'a.apk','ok':True},{'file':'b.apk','ok':False,'message':'INSTALL_FAILED_X'}]}}); g.evaluate("document.getElementById('path').value='/d'"); g.click('#install-btn'); g.wait_for_timeout(300)
    ck('a partial batch names the failed file and why','b.apk: INSTALL_FAILED_X' in g.inner_text('#log'),g.inner_text('#log'))
    g=page({'config-set':{'ok':False}}); g.click('#tabbtn-options'); g.evaluate("(()=>{var e=document.getElementById('o-grant');e.checked=!e.checked;e.dispatchEvent(new Event('change',{bubbles:true}))})()"); g.wait_for_timeout(600)
    ck('a failed save is announced and the stored value shown',g.is_visible('#notice') and g.evaluate("document.getElementById('o-grant').checked"))
    g=page({'progress':{'ok':False,'phase':'done','done':True,'result':{'ok':False,'code':'ERR_ALREADY_MOUNTED','by':'vdbackup'}},'delay:progress':700}); g.evaluate("document.getElementById('path').value='/x.apk'"); g.click('#install-btn'); g.click('#tabbtn-options'); g.click('#spoof-existing-btn'); g.wait_for_timeout(100); g.click('#app-list .browse-row'); q=g.inner_text('#confirm-msg'); g.wait_for_timeout(1000)
    ck('a second question waits for the first',g.inner_text('#confirm-msg')==q and 'com.a.b' in q,g.inner_text('#confirm-msg'))
    g.click('#confirm-ok'); g.wait_for_timeout(200); ck('OK answers its own question, then the next one shows',g.evaluate("__calls.filter(c=>c[0]=='spoof-source').length==1&&__calls.filter(c=>c[0]=='install').length==1") and g.is_visible('#confirm-modal') and g.inner_text('#confirm-msg')!=q)
    g=page({'sysmount-list':{'ok':True,'mounts':[{'package':'com.a.b','sub':'app'}]}}); g.click('#tabbtn-options'); g.wait_for_timeout(200); g.click('#sysmount-list button'); n=g.evaluate("__calls.filter(c=>c[0]=='sysmount-del').length"); g.click('#confirm-ok'); g.wait_for_timeout(100)
    ck('unmounting asks first',n==0 and g.evaluate("__calls.filter(c=>c[0]=='sysmount-del').length")==1)
    g=page({'BLOCK':300},init="(()=>{window.__gap=0;let l=performance.now();const f=()=>{const n=performance.now();__gap=Math.max(__gap,n-l);l=n;requestAnimationFrame(f)};requestAnimationFrame(f)})();"); g.wait_for_timeout(3500)
    first=g.evaluate("__calls.map(c=>c[0])"); gap=round(g.evaluate("__gap")); ck('on a blocking manager the page freezes for one command at a time, never several',300<=gap<550,gap)
    ck('commands still run in the order they were asked',first[:4]==['config-get','list-users','version','list-ops'],first)
    g=page(loc='pt-BR'); g.evaluate("document.getElementById('path').value='/x.apk'"); g.evaluate("document.getElementById('install-btn').click()"); g.wait_for_timeout(300)
    ck('starting an install brings its progress and Cancel into view',g.evaluate("(()=>{var r=document.getElementById('cancel-btn').getBoundingClientRect();return r.height>0&&r.top>=0&&r.bottom<=innerHeight})()"))
    g=page({'config-get':'garbage'}); g.click('#tabbtn-options'); was=g.evaluate("document.getElementById('o-grant').checked"); g.evaluate("(()=>{var e=document.getElementById('o-grant');e.checked=!e.checked;e.dispatchEvent(new Event('change',{bubbles:true}))})()"); g.wait_for_timeout(300)
    ck('a change that cannot be saved is announced and undone',g.is_visible('#notice') and g.evaluate("document.getElementById('o-grant').checked")==was)
    g=page({'progress':{'ok':False,'phase':'done','done':True,'installed':0,'total':1,'results':[{'file':'b.apk','ok':False,'code':'ERR_ALREADY_MOUNTED','by':'vdbackup'}]}}); g.evaluate("document.getElementById('path').value='/d'"); g.click('#install-btn'); g.wait_for_timeout(300)
    ck('a batch says who already mounted the app','b.apk: already mounted by VDBackup' in g.inner_text('#log'),g.inner_text('#log'))
    g=page({'sysmount-status':'garbage','hma-status':'garbage','sysmount-list':{'ok':True,'mounts':[{'package':'com.a.b','sub':'app'}]}}); g.click('#tabbtn-options'); g.wait_for_timeout(400)
    said=[g.inner_text('#sysmount-cap'),g.inner_text('#sysmount-list')]; ck('a failed read never claims something is missing','No mount metamodule' not in said[0] and said[0].strip() and 'not installed' not in said[1],said)
    g=page(init='window.ksu=undefined;',loc='de-DE'); g.click('#tabbtn-options'); g.click('#restore-source-btn'); g.wait_for_timeout(300)
    ck('without ksu.exec every read ends as an error, in the device language',g.inner_text('#restore-list').strip()==g.evaluate("I18N.t('err_bridge')")!=g.evaluate("window.__I18N_EN.err_bridge") and not g.errs and g.get_attribute('html','lang')=='de',(g.inner_text('#restore-list'),g.errs))
    g=page({'list-ops':{'ok':True,'ops':[{'opid':'b','progress':{'verb':'install-single','phase':'installing','done':False}}]},'delay:list-ops':1200,'install':{'ok':False,'code':'ERR_BUSY'},'delay:install':2000}); g.evaluate("document.getElementById('path').value='/x.apk'"); g.click('#install-btn'); g.wait_for_timeout(2800)
    ck('a refused install never frees the button of the one still running',g.is_disabled('#install-btn'))
    g=page({'sysmount-list':{'ok':True,'mounts':[{'package':'com.a.b','sub':'app'}]}}); g.click('#tabbtn-options'); g.wait_for_timeout(200); g.focus('#sysmount-list button'); g.keyboard.press('Enter'); g.click('#confirm-ok'); g.wait_for_timeout(300)
    ck('focus is not lost when the mount list is rebuilt',g.evaluate("!!document.activeElement.closest('#sysmount-list')||document.activeElement.id=='make-system-btn'"),g.evaluate('document.activeElement.tagName+"#"+document.activeElement.id'))
    g=page({'list-apps':'x'*5000}); g.click('#tabbtn-options'); g.click('#make-system-btn'); g.wait_for_timeout(200)
    ck('a reply that is not JSON is never dumped whole',0<len(g.inner_text('#app-list'))<=200,len(g.inner_text('#app-list')))
    en=page(); en.click('#tabbtn-updates'); en.wait_for_timeout(300); g=page(loc='de-DE'); g.click('#tabbtn-updates'); g.wait_for_timeout(300)
    ck('the updates panel follows the language',g.inner_text('#vdlu-updates').strip() and g.inner_text('#vdlu-updates')!=en.inner_text('#vdlu-updates') and not g.errs,g.inner_text('#vdlu-updates')[:80])
    g=page({'progress':'garbage'}); g.evaluate("document.getElementById('path').value='/x.apk'"); g.click('#install-btn'); g.wait_for_timeout(3600)
    n=g.evaluate("__calls.filter(c=>c[0]=='install').length"); ck('unreadable progress never ends a running install on screen',g.is_disabled('#install-btn') and g.is_enabled('#cancel-btn') and n==1,(g.inner_text('#phase-text'),n))
    g.evaluate("window.__ov.progress={ok:true,phase:'done',done:true,result:{ok:true,package:'com.a.b'}}"); g.wait_for_timeout(3400)
    ck('and the install is followed to its real end',g.is_enabled('#install-btn') and 'com.a.b' in g.inner_text('#log'),g.inner_text('#log'))
    g=page({'config-set':{'ok':False}}); g.click('#tabbtn-options'); g.wait_for_timeout(200); tog="(i=>{var e=document.getElementById(i);e.checked=!e.checked;e.dispatchEvent(new Event('change',{bubbles:true}))})"
    was=g.evaluate("document.getElementById('o-test').checked"); g.evaluate("window.__ov['delay:config-get']=900"); g.evaluate(tog+"('o-grant')"); g.wait_for_timeout(450)
    g.evaluate("window.__ov['config-set']={ok:true,saved:true}"); g.evaluate(tog+"('o-test')"); g.wait_for_timeout(1700)
    ck('a change made while a failed save is being read back is kept and saved',g.evaluate("document.getElementById('o-test').checked")==(not was) and g.evaluate("__saved[__saved.length-1].allow_test")==(not was),(was,g.evaluate("JSON.stringify(__saved.map(s=>s.allow_test))")))
    g=page({'progress':{'ok':True,'phase':'done','done':True,'result':{'ok':False,'message':'INSTALL_FAILED_X'}}}); src=open(ROOT+'/../scripts/worker.sh',encoding='utf-8').read() if __import__('os').path.isfile(ROOT+'/../scripts/worker.sh') else ''
    hints=set(re.findall(r'\) echo ([a-z_]+) ;;',src[src.find('install_hint() {'):][:1600])); bad=[h for h in hints if g.evaluate("k=>I18N.t(k)",'hint_'+h)=='hint_'+h]
    ck('every hint the backend can send has a text',not src or (len(hints)>5 and not bad),(hints,bad))
    c=b.new_context(locale='pt-BR'); g=c.new_page(); g.add_init_script(STUB%'{}'); g.goto(URL); g.wait_for_timeout(400)
    st=c.storage_state(); c2=b.new_context(locale='de-DE',storage_state=st); g=c2.new_page(); g.add_init_script(STUB%'{}'); g.goto(URL); g.wait_for_timeout(400)
    ck('follows a device language change',g.get_attribute('html','lang')=='de',g.get_attribute('html','lang'))
    c3=b.new_context(locale='de-DE',storage_state=st); g=c3.new_page(); g.add_init_script(STUB%json.dumps({'delay:config-get':900})); g.goto(URL); g.click('#tabbtn-options'); g.wait_for_timeout(1600)
    ck('texts written before the language was known are rewritten in it',g.inner_text('#sysmount-list').strip()==g.evaluate("I18N.t('sysmount_none')") and g.get_attribute('html','lang')=='de' and g.inner_text('#sysmount-cap').strip()==g.evaluate("I18N.t('ui_sysmount_nonomount')"),(g.inner_text('#sysmount-list'),g.inner_text('#sysmount-cap')))
    b.close()
print('%d/%d'%(sum(res),len(res)))
sys.exit(0 if all(res) else 1)
