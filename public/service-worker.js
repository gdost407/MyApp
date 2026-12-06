const cachePrefix = 'asg-offline:' + self.registration.scope + ':'
const cacheName = cachePrefix + 'v2'
const offlinePage = new URL('offline.html', self.registration.scope).href

self.addEventListener('install', event => {
    event.waitUntil(caches.open(cacheName).then(cache => cache.add(new Request(offlinePage, { cache: 'reload' }))))
})

self.addEventListener('activate', event => {
    event.waitUntil((async () => {
        for (const key of await caches.keys()) {
            if (key.startsWith(cachePrefix) && key !== cacheName) await caches.delete(key)
        }
        await self.clients.claim()
    })())
})

self.addEventListener('fetch', event => {
    const { request } = event
    const url = new URL(request.url)
    if (request.method !== 'GET' || request.mode !== 'navigate' || !url.href.startsWith(self.registration.scope)) return

    const path = url.href.slice(self.registration.scope.length).split('?')[0]
    if (path === 'workspace' || path.startsWith('workspace/')) return

    event.respondWith(fetch(request).catch(async () => {
        const cache = await caches.open(cacheName)
        return await cache.match(offlinePage) || new Response('ASG is offline.', { status: 503 })
    }))
})

self.addEventListener('push', event => {
    if (!event.data) return
    const { title, body, tag } = event.data.json()
    event.waitUntil(self.registration.showNotification(title, {
        body, tag, icon: new URL('icons/asg-192-v3.png', self.registration.scope).href,
    }))
})

self.addEventListener('notificationclick', event => {
    event.notification.close()
    const calendar = new URL('calendar', self.registration.scope).href
    event.waitUntil((async () => {
        const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true })
        const existing = windows.find(client => client.url === calendar)
        return existing ? existing.focus() : self.clients.openWindow(calendar)
    })())
})
