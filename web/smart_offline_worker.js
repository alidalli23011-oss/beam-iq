'use strict';

const BUILD_ID = '__BUILD_ID__';
const CACHE_NAME = `beam-offline-${BUILD_ID}`;
const CACHE_PREFIX = 'beam-offline-';
const NETWORK_FIRST_PATHS = new Set(['/','/index.html','/version.json']);

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const manifestUrl = new URL('pwa-assets.json', self.registration.scope);
    const manifestResponse = await fetch(manifestUrl, {cache: 'no-store'});
    if (!manifestResponse.ok) {
      throw new Error(`Could not load offline asset manifest: ${manifestResponse.status}`);
    }

    const manifest = await manifestResponse.json();
    if (manifest.buildId !== BUILD_ID || !Array.isArray(manifest.files)) {
      throw new Error('Offline asset manifest does not match this app build.');
    }

    const cache = await caches.open(CACHE_NAME);
    await Promise.all(manifest.files.map(async (file) => {
      const url = new URL(file, self.registration.scope);
      const response = await fetch(url, {cache: 'reload'});
      if (!response.ok) {
        throw new Error(`Could not cache offline asset ${url.pathname}: ${response.status}`);
      }
      await cache.put(url.href, response);
    }));
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const cacheNames = await caches.keys();
    await Promise.all(cacheNames
      .filter((name) => name.startsWith(CACHE_PREFIX) && name !== CACHE_NAME)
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
  if (request.mode === 'navigate' || NETWORK_FIRST_PATHS.has(`/${path.replace(/^\/+/, '')}`)) {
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
