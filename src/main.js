import '@/login/assets/css/style.css'

import { createApp } from 'vue'
import App from './App.vue'

// Hydrate Keycloak context from strict-CSP-safe JSON script block and remove it from DOM
const kcContextEl = document.getElementById('kc-context')
if (kcContextEl && !window.kc_context) {
  try {
    window.kc_context = JSON.parse(kcContextEl.textContent || '{}')
  } catch (err) {
    console.error('[kc-context] Failed to parse context JSON:', err)
    window.kc_context = {}
  }
  kcContextEl.remove()
}

const app = createApp(App)
app.mount('#app')
