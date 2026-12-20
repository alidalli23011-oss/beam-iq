'use strict';

const BUILD_ID = '__BUILD_ID__';
const CACHE_NAME = 'beam-cache-2026-12-17-v4';
const NETWORK_FIRST_PATHS = new Set([
  '/',
  '/index.html',
  '/version.json',
  '/flutter_service_worker.js',
  '/flutter_bootstrap.js',
  '/main.dart.js'
]);

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil((async () => {
    try {
      const manifestUrl = new URL('pwa-assets.json', self.registration.scope);
      const manifestResponse = await fetch(manifestUrl, {cache: 'no-store'});
      if (manifestResponse.ok) {
        const manifest = await manifestResponse.json();
        if (Array.isArray(manifest.files)) {
          const cache = await caches.open(CACHE_NAME);
          await Promise.all(manifest.files.map(async (file) => {
            try {
              const url = new URL(file, self.registration.scope);
              const response = await fetch(url, {cache: 'reload'});
              if (response.ok) {
                await cache.put(url.href, response);
              }
            } catch (_) {}
          }));
        }
      }
    } catch (_) {}
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const cacheNames = await caches.keys();
    await Promise.all(cacheNames
      .filter((name) => name !== CACHE_NAME)
      .map((name) => caches.delete(name)));
    await self.clients.claim();
  })());
});

self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'SKIP_WAITING') {
    self.skipWaiting();
  }
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== 'GET' || url.origin !== self.location.origin) return;

  const path = url.pathname.slice(self.registration.scope.replace(self.location.origin, '').length) || '/';
  const cleanPath = `/${path.replace(/^\/+/, '')}`;
  if (request.mode === 'navigate' || NETWORK_FIRST_PATHS.has(cleanPath)) {
    event.respondWith(networkFirst(request));
    return;
  }
  event.respondWith(cacheFirst(request));
});

async function networkFirst(request) {
  const cache = await caches.open(CACHE_NAME);
  try {
    const response = await fetch(request, {cache: 'no-store'});
    if (response.ok) await cache.put(request, response.clone());
    return response;
  } catch (error) {
    const cached = await cache.match(request) || await cache.match(new URL('index.html', self.registration.scope));
    if (cached) return cached;
    throw error;
  }
}

async function cacheFirst(request) {
  const cached = await caches.match(request, {cacheName: CACHE_NAME});
  if (cached) return cached;
  const response = await fetch(request);
  if (response.ok) {
    const cache = await caches.open(CACHE_NAME);
    await cache.put(request, response.clone());
  }
  return response;
}
