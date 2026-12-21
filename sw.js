/* SongGuess — service worker v3.6.9
   Cache versionado: a cada versão nova, troque o número abaixo para
   ninguém ficar preso numa versão velha. */
const CACHE = "songguess-v3.6.9";
const ARQUIVOS = [
  "./",
  "index.html",
  "manifest.webmanifest",
  "icon.svg",
  "Logo_SongGuess.png"
];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) => cache.addAll(ARQUIVOS))
  );
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys()
      .then((chaves) => Promise.all(
        chaves.filter((c) => c !== CACHE).map((c) => caches.delete(c))
      ))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("message", (event) => {
  if (event.data && event.data.tipo === "PULAR_ESPERA") self.skipWaiting();
});

self.addEventListener("fetch", (event) => {
  const url = new URL(event.request.url);
  // Só a casca do app (mesma origem) entra no cache.
  // YouTube, capas e efeitos sonoros vão direto para a rede.
  if (url.origin !== self.location.origin || event.request.method !== "GET") return;

  if (event.request.mode === "navigate") {
    // Página: rede primeiro (versão nova chega rápido), cache como reserva offline.
    event.respondWith(
      fetch(event.request)
        .then((resposta) => {
          const copia = resposta.clone();
          caches.open(CACHE).then((cache) => cache.put("index.html", copia));
          return resposta;
        })
        .catch(() => caches.match("index.html"))
    );
    return;
  }

  event.respondWith(
    caches.match(event.request).then((emCache) =>
      emCache || fetch(event.request).then((resposta) => {
        if (resposta.ok) {
          const copia = resposta.clone();
          caches.open(CACHE).then((cache) => cache.put(event.request, copia));
        }
        return resposta;
      })
    )
  );
});
