<template>
  <teleport to="body">
    <transition name="drawer-fade">
      <div v-if="cart.isOpen" class="fixed inset-0 z-50 flex justify-end modal-backdrop" @click.self="cart.isOpen=false">
        <transition name="drawer-slide">
          <div v-if="cart.isOpen" class="w-full max-w-md h-full flex flex-col" style="background:rgba(26,10,46,0.98);border-left:1px solid rgba(255,107,157,0.2);">
            <!-- Header -->
            <div class="flex items-center justify-between p-6 border-b border-white/10">
              <div>
                <h2 class="font-display text-2xl text-white">Tu Carrito 🛒</h2>
                <p class="text-white/50 text-sm">{{ cart.count }} producto{{ cart.count !== 1 ? 's' : '' }}</p>
              </div>
              <button @click="cart.isOpen=false" class="w-10 h-10 rounded-full bg-white/10 hover:bg-white/20 flex items-center justify-center text-white transition-colors">✕</button>
            </div>

            <!-- Items -->
            <div class="flex-1 overflow-y-auto p-4 space-y-3">
              <div v-if="cart.items.length === 0" class="flex flex-col items-center justify-center h-full gap-4 text-center">
                <div class="text-6xl animate-bounce-slow">🛒</div>
                <p class="text-white/50 font-body">Tu carrito está vacío</p>
                <button @click="cart.isOpen=false; router.push('/catalog')" class="btn-candy text-sm">Ver Catálogo</button>
              </div>
              <div v-for="item in cart.items" :key="item.id" class="card-glass p-4 flex gap-4">
                <div class="w-16 h-16 rounded-2xl flex items-center justify-center text-3xl flex-shrink-0" style="background:rgba(255,107,157,0.1)">
                  {{ item.emoji || '🍬' }}
                </div>
                <div class="flex-1 min-w-0">
                  <p class="font-body font-bold text-white truncate">{{ item.name }}</p>
                  <p class="text-candy-pink font-bold">${{ item.price.toFixed(2) }}</p>
                  <div class="flex items-center gap-2 mt-2">
                    <button @click="cart.updateQty(item.id, item.qty-1)" class="w-7 h-7 rounded-full bg-white/10 hover:bg-candy-pink/30 flex items-center justify-center text-white transition-colors">−</button>
                    <span class="text-white font-bold w-6 text-center">{{ item.qty }}</span>
                    <button @click="cart.updateQty(item.id, item.qty+1)" class="w-7 h-7 rounded-full bg-white/10 hover:bg-candy-pink/30 flex items-center justify-center text-white transition-colors">+</button>
                    <button @click="cart.removeItem(item.id)" class="ml-auto text-white/30 hover:text-red-400 transition-colors">🗑️</button>
                  </div>
                </div>
              </div>
            </div>

            <!-- Footer -->
            <div v-if="cart.items.length > 0" class="p-6 border-t border-white/10 space-y-4">
              <div class="flex justify-between items-center">
                <span class="text-white/70 font-body">Subtotal</span>
                <span class="text-2xl font-display text-candy-yellow">${{ cart.total.toFixed(2) }}</span>
              </div>
              <p class="text-white/40 text-xs text-center">Envío calculado al finalizar compra</p>
              <router-link to="/checkout" @click="cart.isOpen=false" class="btn-candy block text-center w-full">
                Finalizar Compra 🍬
              </router-link>
              <button @click="cart.clearCart()" class="btn-secondary w-full text-sm">Vaciar carrito</button>
            </div>
          </div>
        </transition>
      </div>
    </transition>
  </teleport>
</template>

<script setup>
import { useCartStore } from '@/stores/cart'
import { useRouter } from 'vue-router'
const cart = useCartStore()
const router = useRouter()
</script>

<style scoped>
.drawer-fade-enter-active,.drawer-fade-leave-active { transition:opacity 0.3s; }
.drawer-fade-enter-from,.drawer-fade-leave-to { opacity:0; }
.drawer-slide-enter-active,.drawer-slide-leave-active { transition:transform 0.35s cubic-bezier(.4,0,.2,1); }
.drawer-slide-enter-from,.drawer-slide-leave-to { transform:translateX(100%); }
</style>
