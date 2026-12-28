/* Um SW na raiz, caches separados por app (painel/admin/pontuador).
   Painel: app shell em cache p/ abrir offline apos 1a ativacao com internet.
   Pontuador: shell em cache so p/ mostrar a tela "sem internet" (exige rede). */
const APPS={painel:{cache:"trn-painel-v3",files:["/","/index.html","/manifest-painel.webmanifest","/icons/icon-painel.svg","/icons/icon-painel-192.png","/icons/icon-painel-512.png"]},
admin:{cache:"trn-admin-v3",files:["/admin","/manifest-admin.webmanifest","/icons/icon-admin.svg","/icons/icon-admin-192.png","/icons/icon-admin-512.png"]},
pontuador:{cache:"trn-pontuador-v3",files:["/pontuador","/manifest-pontuador.webmanifest","/icons/icon-pontuador.svg","/icons/icon-pontuador-192.png","/icons/icon-pontuador-512.png"]}};
function appOf(url){const p=new URL(url).pathname;if(/\/pontuador\/?$/.test(p))return"pontuador";if(/\/admin\/?$/.test(p))return"admin";return"painel"}
self.addEventListener("install",e=>{e.waitUntil(Promise.all(Object.values(APPS).map(a=>caches.open(a.cache).then(c=>c.addAll(a.files).catch(()=>{})))));self.skipWaiting()});
self.addEventListener("activate",e=>e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k.startsWith("trn-")&&!Object.values(APPS).some(a=>a.cache===k)).map(k=>caches.delete(k)))).then(()=>clients.claim())));
self.addEventListener("fetch",e=>{if(e.request.method!=="GET"||e.request.url.includes("supabase.co"))return;
const app=APPS[appOf(e.request.url)];
e.respondWith(fetch(e.request).then(r=>{if(r.ok&&new URL(e.request.url).origin===location.origin){const cp=r.clone();caches.open(app.cache).then(c=>c.put(e.request,cp))}return r})
.catch(()=>caches.open(app.cache).then(c=>c.match(e.request).then(m=>m||c.match(app.files[0])||c.match("/")))))});
