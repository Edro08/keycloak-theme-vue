<script setup>
  import { ref, computed, onMounted, onBeforeUnmount } from 'vue';
  import { useKeycloakContext } from '@/login/core/adapters/kc-ctx';

  const { locale } = useKeycloakContext();
  // Keep deterministic order across locales so buttons never swap positions on switch
  const supported = computed(() => {
    const list = [...(locale.supported || [])];
    return list.sort((a, b) => {
      const tagA = (a.languageTag || a.label || '').toLowerCase();
      const tagB = (b.languageTag || b.label || '').toLowerCase();
      if (tagA.startsWith('es') && !tagB.startsWith('es')) return -1;
      if (tagB.startsWith('es') && !tagA.startsWith('es')) return 1;
      return tagA.localeCompare(tagB, 'en');
    });
  });
  const currentTag = computed(() => (locale.current || 'es').substring(0, 2).toLowerCase());
  const pendingTag = ref(null);
  const activeTag = computed(() => pendingTag.value || currentTag.value);

  const activePillIndex = computed(() => {
    const idx = supported.value.findIndex(l =>
      (l.languageTag || '').toLowerCase().startsWith(activeTag.value)
    );
    return idx >= 0 ? idx : 0;
  });

  const handleLocaleClick = (e, item) => {
    const targetTag = (item.languageTag || '').substring(0, 2).toLowerCase();
    if (targetTag === currentTag.value) {
      e.preventDefault();
      closeDropdown();
      return;
    }

    e.preventDefault();
    pendingTag.value = targetTag;
    closeDropdown();

    try {
      sessionStorage.setItem('kc-locale-switch', '1');
    } catch {
      // Ignore storage errors
    }

    // Let the sliding pill glide smoothly before navigating
    setTimeout(() => {
      window.location.assign(item.url);
    }, 150);
  };
  
  const currentItem = computed(() => {
    return supported.value.find(l => (l.languageTag || '').toLowerCase().startsWith(currentTag.value)) || {
      label: locale.currentLabel || 'Español',
      languageTag: currentTag.value
    };
  });

  const isOpen = ref(false);
  const dropdownRef = ref(null);

  const toggleDropdown = () => {
    isOpen.value = !isOpen.value;
  };

  const closeDropdown = () => {
    isOpen.value = false;
  };

  const handleClickOutside = (e) => {
    if (dropdownRef.value && !dropdownRef.value.contains(e.target)) {
      isOpen.value = false;
    }
  };

  onMounted(() => {
    window.addEventListener('click', handleClickOutside);
  });

  onBeforeUnmount(() => {
    window.removeEventListener('click', handleClickOutside);
  });
</script>

<template>
  <header v-if="supported.length > 1" class="kc-top-bar">
    <div class="kc-locale-switcher" ref="dropdownRef">
      
      <!-- MODE A: Compact Pills (When exactly 2 languages: ES | EN) -->
      <div v-if="supported.length <= 2" class="kc-locale-pills">
        <svg class="kc-globe-icon" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3.055 11H5a2 2 0 012 2v1a2 2 0 002 2 2 2 0 012 2v2.945M8 3.935V5.5A2.5 2.5 0 0010.5 8h.5a2 2 0 012 2 2 2 0 104 0 2 2 0 012-2h1.064M15 20.488V18a2 2 0 012-2h3.064M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
        </svg>
        <div class="kc-locale-pills-track">
          <span
            class="kc-locale-slider"
            :style="{ transform: `translateX(${activePillIndex * 100}%)` }"
            aria-hidden="true"
          ></span>
          <a
            v-for="l in supported"
            :key="l.languageTag || l.label"
            :href="l.url"
            class="kc-locale-pill-btn"
            :class="{ 'is-active': (l.languageTag || '').toLowerCase().startsWith(activeTag) }"
            :title="l.label"
            @click="handleLocaleClick($event, l)"
          >
            {{ (l.languageTag || l.label).toUpperCase().substring(0, 2) }}
          </a>
        </div>
      </div>

      <!-- MODE B: Adaptive Dropdown (When N > 2 languages) -->
      <div v-else class="kc-locale-dropdown-wrapper">
        <button
          type="button"
          class="kc-locale-dropdown-trigger"
          @click.stop="toggleDropdown"
          :aria-expanded="isOpen"
        >
          <svg class="kc-globe-icon" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3.055 11H5a2 2 0 012 2v1a2 2 0 002 2 2 2 0 012 2v2.945M8 3.935V5.5A2.5 2.5 0 0010.5 8h.5a2 2 0 012 2 2 2 0 104 0 2 2 0 012-2h1.064M15 20.488V18a2 2 0 012-2h3.064M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
          <span class="kc-locale-trigger-label">{{ currentItem.label }}</span>
          <svg class="kc-dropdown-arrow" :class="{ 'is-open': isOpen }" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7" />
          </svg>
        </button>

        <!-- Dropdown Menu List with scroll for N items -->
        <transition name="kc-fade">
          <div v-if="isOpen" class="kc-locale-menu">
            <a
              v-for="l in supported"
              :key="l.languageTag || l.label"
              :href="l.url"
              class="kc-locale-menu-item"
              :class="{ 'is-active': (l.languageTag || '').toLowerCase().startsWith(activeTag) }"
              @click="handleLocaleClick($event, l)"
            >
              <span>{{ l.label }}</span>
              <svg
                v-if="(l.languageTag || '').toLowerCase().startsWith(currentTag)"
                class="kc-locale-check-icon"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
              </svg>
            </a>
          </div>
        </transition>
      </div>

    </div>
  </header>
</template>
