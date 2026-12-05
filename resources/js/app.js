import { createApp } from 'vue'
import App from './App.vue'
import '../css/app.css'

createApp(App).mount('#app')

if (window.isSecureContext && 'serviceWorker' in navigator) {
    const workerUrl = document.querySelector('meta[name="service-worker-url"]').content
    navigator.serviceWorker.register(workerUrl).catch(error => console.warn('ASG service worker registration failed.', error))
}
