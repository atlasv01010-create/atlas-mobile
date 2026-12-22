(() => {
  if (location.origin !== 'https://web.whatsapp.com') return;
  // No chat contents, credentials or linking codes cross into native code.
  let compact = true, chat = false, frame = 0, lastMain;
  const style = document.createElement('style');
  style.textContent = `
    html[data-atlas] #app {--unread-marker-background:#c6a1ff;--outgoing-background:#594089;--outgoing-background-deeper:#453364;--incoming-background:#282437;--conversation-panel-background:#110f1c}
    html[data-atlas] :is(#side,#main) header {background:#19152c!important}
    html[data-atlas] #main {background:radial-gradient(ellipse at 90% 16%,#463465,transparent 60%),#100e1b!important}
    html[data-atlas] :is(#app,#app>div,[data-atlas-path]) {min-width:0!important;max-width:100%!important}
    html[data-atlas] [data-atlas-path] {width:100%!important;flex-basis:auto!important}
    html[data-atlas] [data-atlas-hide] {display:none!important}
    html[data-atlas] #main [contenteditable=true] {font-size:16px!important}
  `;
  let viewport, original;
  function layout(){
    frame = 0;
    if(!document.head) return;
    if(!style.isConnected) document.head.append(style);
    const root=document.documentElement;
    root.toggleAttribute('data-atlas',compact);
    if(!viewport?.isConnected){
      viewport=document.querySelector('meta[name=viewport]');
      if(!viewport){
        viewport=document.createElement('meta');viewport.name='viewport';document.head.append(viewport);
      }
      original=viewport.content;
    }
    const wanted=compact?'width=device-width, initial-scale=1, viewport-fit=cover':original;
    if(viewport.content!==wanted) viewport.content=wanted;
    const main=document.getElementById('main'), side=document.getElementById('side');
    if(!main) chat=false;
    if(main && !lastMain) chat=true;
    lastMain=main;
    const path=new Set(),hide=new Set();
    if(compact && side){
      const active=chat&&main?main:side;
      for(let p=active;p&&p.id!=='app'&&p!==document.body;p=p.parentElement) path.add(p);
      if(main){
        let other=chat?side:main;
        while(other.parentElement && !path.has(other.parentElement) && other.parentElement.id!=='app' && other.parentElement!==document.body) other=other.parentElement;
        if(!path.has(other) && other.id!=='app') hide.add(other);
      }
    }
    for(const [attr,set] of [['data-atlas-hide',hide],['data-atlas-path',path]]){
      document.querySelectorAll('['+attr+']').forEach(n=>{if(!set.has(n))n.removeAttribute(attr)});
      for(const n of set)if(!n.hasAttribute(attr))n.setAttribute(attr,'');
    }
  }
  function schedule(){if(!frame)frame=requestAnimationFrame(layout)}
  window.atlasLayout=(mobile,showChat)=>{compact=mobile;chat=showChat;schedule()};
  document.addEventListener('click',e=>{
    if(e.target.closest?.('#pane-side [role=row],#pane-side [role=listitem],#pane-side [data-testid=cell-frame-container]')){
      chat=true;schedule();
    }
  },true);
  new MutationObserver(records=>{
    if(!lastMain?.isConnected && lastMain || records.some(r=>!r.target.closest?.('#main,#pane-side')))schedule();
  }).observe(document,{childList:true,subtree:true});
  document.addEventListener('DOMContentLoaded',schedule);
})();
