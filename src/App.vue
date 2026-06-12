<template>
  <div class="min-h-screen relative">
    <!-- Animated candy background particles -->
    <div class="candy-bg" aria-hidden="true">
      <span
        v-for="(p, i) in particles"
        :key="i"
        class="candy-particle"
        :style="p.style"
      >{{ p.emoji }}</span>
    </div>

    <!-- Global navbar (not on landing/auth) -->
    <Navbar v-if="showNav" />

    <!-- Cart drawer -->
    <CartDrawer />

    <!-- Main content -->
    <router-view v-slot="{ Component, route }">
      <transition :name="route.meta.transition || 'fade'" mode="out-in">
        <component :is="Component" :key="route.path" />
      </transition>
    </router-view>
  </div>
</template>

<script setup>
import { computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import Navbar from '@/components/Navbar.vue'
import CartDrawer from '@/components/CartDrawer.vue'

const route = useRoute()
const auth = useAuthStore()

const showNav = computed(() => !['Landing', 'Auth', 'Invite'].includes(route.name))

const emojis = ['🍬', '🍭', '🍫', '🧁', '🍡', '🍩', '🍪', '🎂', '🍰', '🧃', '🍮', '🍯']
const particles = Array.from({ length: 20 }, (_, i) => ({
  emoji: emojis[i % emojis.length],
  style: {
    left: `${Math.random() * 100}%`,
    animationDuration: `${8 + Math.random() * 12}s`,
    animationDelay: `${Math.random() * 10}s`,
    fontSize: `${1 + Math.random() * 1.5}rem`,
  }
}))

onMounted(() => auth.initialize())
</script>

<style>
.fade-enter-active, .fade-leave-active { transition: opacity 0.3s ease; }
.fade-enter-from, .fade-leave-to { opacity: 0; }
.slide-enter-active, .slide-leave-active { transition: all 0.35s cubic-bezier(.4,0,.2,1); }
.slide-enter-from { transform: translateX(40px); opacity: 0; }
.slide-leave-to { transform: translateX(-40px); opacity: 0; }
</style>
