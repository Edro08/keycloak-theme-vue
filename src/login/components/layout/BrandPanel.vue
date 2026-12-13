<script setup>
  import { useKeycloakContext } from '@/login/core/adapters/kc-ctx';

  const { realm } = useKeycloakContext();
</script>

<template>
  <div class="kc-brand-header kc-auth-brand-row">
    <div class="kc-brand-badge" aria-hidden="true">
      <svg class="kc-brand-pixel-svg" viewBox="0 0 8 8" fill="none">
        <rect x="2" y="1" width="4" height="1" fill="#93c5fd" />
        <rect x="2" y="2" width="1" height="2" fill="#93c5fd" />
        <rect x="5" y="2" width="1" height="2" fill="#93c5fd" />
        <rect x="1" y="4" width="6" height="3" fill="#3b82f6" />
        <rect x="3" y="5" width="2" height="1" fill="#ffffff" />
      </svg>
    </div>
    <span class="kc-brand-title">{{ realm.name || 'Auth' }}</span>
  </div>
</template>
