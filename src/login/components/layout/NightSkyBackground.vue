<script setup>
  const stars = [
    { top: '6%', left: '8%', size: 'sm', color: 'slate', delay: '0.2s', dur: '4.6s' },
    { top: '10%', left: '22%', size: 'md', color: 'cyan', delay: '1.4s', dur: '5.2s' },
    { top: '14%', left: '36%', size: 'sm', color: 'blue', delay: '2.8s', dur: '4.2s' },
    { top: '8%', left: '54%', size: 'sm', color: 'slate', delay: '0.8s', dur: '5.8s' },
    { top: '12%', left: '72%', size: 'md', color: 'violet', delay: '2.1s', dur: '4.8s' },
    { top: '7%', left: '88%', size: 'sm', color: 'cyan', delay: '3.5s', dur: '5.0s' },
    { top: '20%', left: '14%', size: 'sm', color: 'blue', delay: '1.9s', dur: '4.4s' },
    { top: '24%', left: '29%', size: 'md', color: 'slate', delay: '0.4s', dur: '6.0s' },
    { top: '19%', left: '64%', size: 'sm', color: 'blue', delay: '2.6s', dur: '4.9s' },
    { top: '26%', left: '82%', size: 'md', color: 'cyan', delay: '1.1s', dur: '5.4s' },
    { top: '32%', left: '6%', size: 'md', color: 'violet', delay: '3.1s', dur: '4.7s' },
    { top: '38%', left: '19%', size: 'sm', color: 'slate', delay: '0.7s', dur: '5.6s' },
    { top: '35%', left: '76%', size: 'sm', color: 'blue', delay: '2.2s', dur: '4.3s' },
    { top: '42%', left: '92%', size: 'md', color: 'cyan', delay: '1.5s', dur: '5.1s' },
    { top: '52%', left: '10%', size: 'sm', color: 'cyan', delay: '2.9s', dur: '4.8s' },
    { top: '58%', left: '24%', size: 'sm', color: 'slate', delay: '0.5s', dur: '6.2s' },
    { top: '55%', left: '84%', size: 'sm', color: 'violet', delay: '1.8s', dur: '4.5s' },
    { top: '64%', left: '94%', size: 'md', color: 'blue', delay: '3.3s', dur: '5.3s' },
    { top: '68%', left: '7%', size: 'md', color: 'blue', delay: '1.2s', dur: '4.9s' },
    { top: '74%', left: '18%', size: 'sm', color: 'violet', delay: '2.4s', dur: '5.5s' },
    { top: '72%', left: '78%', size: 'md', color: 'cyan', delay: '0.9s', dur: '4.6s' },
    { top: '80%', left: '88%', size: 'sm', color: 'slate', delay: '2.7s', dur: '5.7s' },
    { top: '84%', left: '12%', size: 'sm', color: 'cyan', delay: '1.6s', dur: '4.4s' },
    { top: '82%', left: '34%', size: 'sm', color: 'slate', delay: '3.0s', dur: '5.9s' },
    { top: '85%', left: '66%', size: 'sm', color: 'blue', delay: '0.3s', dur: '4.7s' }
  ];

  const crossStars = [
    { top: '13%', left: '16%', color: 'white', delay: '0.5s', dur: '4.4s' },
    { top: '22%', left: '86%', color: 'cyan', delay: '1.8s', dur: '5.2s' },
    { top: '62%', left: '14%', color: 'blue', delay: '2.7s', dur: '4.8s' },
    { top: '76%', left: '82%', color: 'violet', delay: '1.1s', dur: '5.4s' }
  ];

  const comets = [
    { top: '8%', left: '28%', delay: '1.5s', dur: '11s' },
    { top: '18%', left: '74%', delay: '6.2s', dur: '13s' },
    { top: '44%', left: '90%', delay: '9.8s', dur: '12s' }
  ];
</script>

<template>
  <div class="kc-sky-bg" aria-hidden="true">
    <!-- Subtle OLED edge glows -->
    <div class="kc-sky-glow-1"></div>
    <div class="kc-sky-glow-2"></div>

    <!-- Faint pixel dot matrix -->
    <div class="kc-sky-dot-grid"></div>

    <!-- Twinkling single-pixel stars -->
    <span
      v-for="(s, i) in stars"
      :key="'s-' + i"
      class="kc-sky-star"
      :class="['kc-sky-star--' + s.size, 'kc-sky-star--' + s.color]"
      :style="{
        top: s.top,
        left: s.left,
        animationDelay: s.delay,
        animationDuration: s.dur
      }"
    ></span>

    <!-- Crisp 5-pixel cross stars -->
    <svg
      v-for="(c, i) in crossStars"
      :key="'x-' + i"
      class="kc-sky-cross"
      :class="'kc-sky-cross--' + c.color"
      :style="{
        top: c.top,
        left: c.left,
        animationDelay: c.delay,
        animationDuration: c.dur
      }"
      viewBox="0 0 9 9"
      shape-rendering="crispEdges"
    >
      <rect x="4" y="1" width="1" height="7" />
      <rect x="1" y="4" width="7" height="1" />
      <rect x="4" y="4" width="1" height="1" fill="#ffffff" />
    </svg>

    <!-- Crisp 16x16 pixel crescent moon (upper right) -->
    <svg class="kc-sky-moon" viewBox="0 0 16 16" shape-rendering="crispEdges">
      <!-- Main silver-white crescent body -->
      <g fill="#e2e8f0">
        <rect x="5" y="1" width="4" height="1" />
        <rect x="4" y="2" width="3" height="1" />
        <rect x="3" y="3" width="3" height="1" />
        <rect x="2" y="4" width="4" height="1" />
        <rect x="1" y="5" width="4" height="4" />
        <rect x="1" y="9" width="5" height="1" />
        <rect x="1" y="10" width="6" height="1" />
        <rect x="2" y="11" width="6" height="1" />
        <rect x="13" y="11" width="1" height="1" />
        <rect x="3" y="12" width="10" height="1" />
        <rect x="4" y="13" width="8" height="1" />
        <rect x="5" y="14" width="6" height="1" />
      </g>
      <!-- Bright outer rim highlight -->
      <g fill="#ffffff">
        <rect x="3" y="3" width="1" height="1" />
        <rect x="2" y="4" width="1" height="1" />
        <rect x="1" y="5" width="1" height="5" />
        <rect x="2" y="10" width="1" height="1" />
        <rect x="3" y="12" width="1" height="1" />
      </g>
      <!-- Soft cool-blue inner edge shading -->
      <g fill="#94a3b8">
        <rect x="8" y="1" width="1" height="1" />
        <rect x="6" y="2" width="1" height="1" />
        <rect x="5" y="4" width="1" height="1" />
        <rect x="4" y="5" width="1" height="4" />
        <rect x="5" y="9" width="1" height="1" />
        <rect x="6" y="10" width="1" height="1" />
        <rect x="7" y="11" width="1" height="1" />
        <rect x="12" y="12" width="1" height="1" />
        <rect x="10" y="13" width="2" height="1" />
        <rect x="5" y="14" width="6" height="1" />
      </g>
    </svg>

    <!-- Diagonal falling pixel comets -->
    <div
      v-for="(cm, i) in comets"
      :key="'c-' + i"
      class="kc-sky-comet"
      :style="{
        top: cm.top,
        left: cm.left,
        animationDelay: cm.delay,
        animationDuration: cm.dur
      }"
    >
      <svg class="kc-sky-comet-svg" viewBox="0 0 36 36" shape-rendering="crispEdges">
        <!-- Dotted diagonal pixel tail (top-right to bottom-left) -->
        <rect x="32" y="2" width="2" height="2" fill="#3b82f6" opacity="0.22" />
        <rect x="28" y="6" width="2" height="2" fill="#3b82f6" opacity="0.35" />
        <rect x="24" y="10" width="2" height="2" fill="#60a5fa" opacity="0.52" />
        <rect x="20" y="14" width="2" height="2" fill="#60a5fa" opacity="0.7" />
        <rect x="16" y="18" width="2" height="2" fill="#93c5fd" opacity="0.88" />
        <rect x="12" y="22" width="2" height="2" fill="#bfdbfe" />
        <!-- Bright pixel cross head -->
        <rect x="8" y="24" width="2" height="6" fill="#e0f2fe" />
        <rect x="6" y="26" width="6" height="2" fill="#e0f2fe" />
        <rect x="8" y="26" width="2" height="2" fill="#ffffff" />
      </svg>
    </div>
  </div>
</template>
