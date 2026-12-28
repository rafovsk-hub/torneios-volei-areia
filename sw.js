/* Um SW na raiz, caches separados por app (painel/admin/pontuador).
   Painel: app shell em cache p/ abrir offline apos 1a ativacao com internet.
   Pontuador: shell em cache so p/ mostrar a tela "sem internet" (exige rede).
   Atualizacao: nao chama skipWaiting sozinho; o painel mostra a barra com
   progresso e so aplica quando o organizador toca em "Atualizar agora". */
const SW_VERSION="2026.12.28.2";
const APPS={painel:{cache:"trn-painel-v4",files:["/","/index.html","/manifest-painel.webmanifest","/icons/icon-painel.svg","/icons/icon-painel-192.png","/icons/icon-painel-512.png"]},
admin:{cache:"trn-admin-v4",files:["/admin","/manifest-admin.webmanifest","/icons/icon-admin.svg","/icons/icon-admin-192.png","/icons/icon-admin-512.png"]},
pontuador:{cache:"trn-pontuador-v4",files:["/pontuador","/manifest-pontuador.webmanifest","/icons/icon-pontuador.svg","/icons/icon-pontuador-192.png","/icons/icon-pontuador-512.png"]}};
function appOf(url){const p=new URL(url).pathname;if(/\/pontuador\/?$/.test(p))return"pontuador";if(/\/admin\/?$/.test(p))return"admin";return"painel"}
async function notifyUpdateProgress(done,total){
  const percent=total?Math.round(done/total*100):100;
  const cs=await clients.matchAll({type:"window",includeUncontrolled:true}).catch(()=>[]);
  cs.forEach(c=>c.postMessage({type:"UPDATE_PROGRESS",percent,version:SW_VERSION}));
}
self.addEventListener("install",e=>{
  const jobs=[];
  Object.values(APPS).forEach(a=>a.files.forEach(f=>jobs.push({cache:a.cache,file:f})));
  let done=0;
  e.waitUntil((async()=>{
    await notifyUpdateProgress(0,jobs.length);
    await Promise.all(jobs.map(async j=>{
      try{const c=await caches.open(j.cache);await c.add(j.file)}catch(err){}
      done++;await notifyUpdateProgress(done,jobs.length);
    }));
  })());
});
self.addEventListener("message",e=>{
  if(e.data&&e.data.type==="SKIP_WAITING")self.skipWaiting();
});
self.addEventListener("activate",e=>e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k.startsWith("trn-")&&!Object.values(APPS).some(a=>a.cache===k)).map(k=>caches.delete(k)))).then(()=>clients.claim())));
self.addEventListener("fetch",e=>{
  if(e.request.method!=="GET"||e.request.url.includes("supabase.co"))return;
  if(new URL(e.request.url).pathname.endsWith("/sw.js"))return; // checagem de versao sempre da rede
  const app=APPS[appOf(e.request.url)];
  e.respondWith(fetch(e.request).then(r=>{if(r.ok&&new URL(e.request.url).origin===location.origin){const cp=r.clone();caches.open(app.cache).then(c=>c.put(e.request,cp))}return r})
  .catch(()=>caches.open(app.cache).then(c=>c.match(e.request).then(m=>m||c.match(app.files[0])||c.match("/")))));
});
