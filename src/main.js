import '@/login/assets/css/style.css'

import { createApp } from 'vue'
import App from './App.vue'
import { initKeycloakContext } from '@/login/core/adapters/kc-ctx'

// Hydrate private Keycloak context from strict-CSP-safe JSON block before mounting
initKeycloakContext()

const app = createApp(App)
app.mount('#app')
