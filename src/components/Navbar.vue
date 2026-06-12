<template>
  <nav class="fixed top-0 left-0 right-0 z-50 px-4 py-3" style="background:rgba(26,10,46,0.85);backdrop-filter:blur(20px);border-bottom:1px solid rgba(255,107,157,0.15);">
    <div class="max-w-7xl mx-auto flex items-center justify-between">
      <router-link to="/" class="flex items-center gap-2">
        <span class="text-2xl animate-bounce-slow">🍬</span>
        <div>
          <div class="font-accent text-candy-pink text-lg leading-none neon-pink">Dulcería Mágica</div>
          <div class="font-body text-white/50 text-xs">CDMX by Калашникова</div>
        </div>
      </router-link>
      <div class="hidden md:flex items-center gap-6">
        <router-link to="/catalog" class="nav-link">Catálogo</router-link>
        <router-link v-if="auth.isVendor || auth.isAdmin" to="/vendor" class="nav-link">Mi Tienda</router-link>
        <router-link v-if="auth.isAdmin" to="/admin" class="nav-link">Admin</router-link>
      </div>
      <div class="flex items-center gap-3">
        <button @click="cart.isOpen = true" class="relative p-2 rounded-full hover:bg-white/10 transition-colors">
          <span class="text-xl">🛒</span>
          <span v-if="cart.count > 0" class="absolute -top-1 -right-1 w-5 h-5 flex items-center justify-center text-xs font-bold text-white rounded-full" style="background:linear-gradient(135deg,#FF6B9D,#E91E8C)">{{ cart.count }}</span>
        </button>
        <div v-if="auth.isLoggedIn" class="relative" ref="menuRef">
          <button @click="menuOpen = !menuOpen" class="flex items-center gap-2 py-2 px-3 rounded-full hover:bg-white/10 transition-colors">
            <div class="w-8 h-8 rounded-full flex items-center justify-center font-bold text-sm text-white" style="background:linear-gradient(135deg,#FF6B9D,#9B59B6)">{{ initials }}</div>
            <span class="text-sm font-body text-white hidden sm:block">{{ auth.profile?.full_name?.split(' ')[0] }}</span>
            <span class="text-xs text-white/50">▼</span>
          </button>
          <transition name="dropdown">
            <div v-if="menuOpen" class="absolute right-0 top-full mt-2 w-52 rounded-2xl p-2 z-50" style="background:rgba(26,10,46,0.98);border:1px solid rgba(255,107,157,0.3);box-shadow:0 20px 60px rgba(0,0,0,0.5);">
              <div class="px-3 py-2 mb-1 border-b border-white/10">
                <div class="text-sm font-bold text-white">{{ auth.profile?.full_name }}</div>
                <span :class="`badge-role-${auth.profile?.role}`">{{ roleLabel }}</span>
              </div>
              <router-link to="/profile" class="menu-item" @click="menuOpen=false">👤 Mi Perfil</router-link>
              <router-link to="/catalog" class="menu-item" @click="menuOpen=false">🍬 Catálogo</router-link>
              <router-link v-if="auth.isVendor||auth.isAdmin" to="/vendor" class="menu-item" @click="menuOpen=false">🏪 Mi Tienda</router-link>
              <router-link v-if="auth.isAdmin" to="/admin" class="menu-item" @click="menuOpen=false">⚙️ Administración</router-link>
              <button @click="handleLogout" class="menu-item w-full text-left" style="color:#FF6B6B">🚪 Cerrar Sesión</button>
            </div>
          </transition>
        </div>
        <router-link v-else to="/auth" class="btn-candy py-2 px-5 text-sm">Entrar</router-link>
      </div>
    </div>
  </nav>
  <div class="h-16"></div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { onClickOutside } from '@vueuse/core'
import { useAuthStore } from '@/stores/auth'
import { useCartStore } from '@/stores/cart'
const auth = useAuthStore()
const cart = useCartStore()
const router = useRouter()
const menuOpen = ref(false)
const menuRef = ref(null)
onClickOutside(menuRef, () => { menuOpen.value = false })
const initials = computed(() => (auth.profile?.full_name||'').split(' ').map(n=>n[0]).join('').substring(0,2).toUpperCase())
const roleLabel = computed(() => ({admin:'👑 Administrador',vendor:'🏪 Vendedor',buyer:'🛍️ Comprador'}[auth.profile?.role]||''))
async function handleLogout() { menuOpen.value=false; await auth.logout(); router.push('/') }
</script>

<style scoped>
.nav-link { color:rgba(255,255,255,0.7); font-weight:600; transition:color 0.2s; position:relative; font-family:'Nunito',sans-serif; }
.nav-link:hover, .nav-link.router-link-active { color:#FF6B9D; }
.menu-item { display:block; padding:0.5rem 0.75rem; border-radius:0.75rem; font-size:0.875rem; color:rgba(255,255,255,0.8); transition:all 0.2s; cursor:pointer; }
.menu-item:hover { background:rgba(255,255,255,0.1); color:white; }
.dropdown-enter-active,.dropdown-leave-active { transition:all 0.2s; }
.dropdown-enter-from,.dropdown-leave-to { opacity:0; transform:translateY(-8px) scale(0.95); }
</style>
