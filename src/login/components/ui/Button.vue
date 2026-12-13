<script setup>
import { defineProps } from 'vue';
import { useKeycloakContext } from '@/login/core/adapters/kc-ctx';

const { config } = useKeycloakContext();
const common = config.common || {};

const props = defineProps({
  label: { type: String, required: true },
  loadingLabel: { type: String, default: '' },
  className: { type: String, default: '' },
  type: { type: String, default: 'button' },
  disabled: { type: Boolean, default: false },
  loading: { type: Boolean, default: false },
  onClick: { type: Function }
});
</script>

<template>
  <button
      :type="type"
      :class="[className, { 'is-loading': loading }]"
      :disabled="disabled || loading"
      @click="onClick ? onClick() : null">
    <svg v-if="loading" class="kc-btn-spinner" viewBox="0 0 24 24" fill="none">
      <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
      <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
    </svg>
    <span class="kc-btn-label">{{ loading ? (loadingLabel || common.loading || 'Procesando...') : label }}</span>
  </button>
</template>
