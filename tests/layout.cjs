const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict");
const nodes=[];
function node(id,parentElement){
  const attrs=new Set();
  const n={id,parentElement,isConnected:true,hasAttribute:k=>attrs.has(k),
    setAttribute:k=>attrs.add(k),removeAttribute:k=>attrs.delete(k),
    toggleAttribute:(k,b)=>b?attrs.add(k):attrs.delete(k),append:()=>{}};
  nodes.push(n);return n;
}
const root=node("html"),body=node("body",root),app=node("app",body),split=node("split",app);
const left=node("left",split),side=node("side",left),right=node("right",split),main=node("main",right);
let frame,loaded;
const doc={documentElement:root,head:node("head"),body,createElement:()=>node(""),
  getElementById:id=>nodes.find(n=>n.id===id&&n.isConnected),querySelector:()=>null,
  querySelectorAll:sel=>nodes.filter(n=>n.hasAttribute(sel.slice(1,-1))),
  addEventListener:(event,fn)=>{if(event==="DOMContentLoaded")loaded=fn}};
const env={document:doc,window:{},location:{origin:'https://web.whatsapp.com'},
  requestAnimationFrame:f=>{frame=f;return 1},MutationObserver:class{observe(){}}};
const source=fs.readFileSync('App/Theme.js','utf8');
vm.runInNewContext(source,env);loaded();frame();
const hidden=n=>n.hasAttribute("data-atlas-hide");
assert(hidden(left)&&!hidden(right));
env.window.atlasLayout(true,false);frame();assert(!hidden(left)&&hidden(right));
env.window.atlasLayout(true,true);frame();assert(hidden(left)&&!hidden(right));
env.window.atlasLayout(false,false);frame();assert(!hidden(left)&&!hidden(right));
main.isConnected=false;
env.window.atlasLayout(true,true);frame();assert(!hidden(left)&&!hidden(right));
vm.runInNewContext(source,{location:{origin:'https://example.org'}});
console.log('Mock layout and origin checks passed');
