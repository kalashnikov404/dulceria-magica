<template>
  <div class="min-h-screen px-4 py-8 max-w-4xl mx-auto">
    <h1 class="font-display text-4xl text-white mb-8">Tu Carrito 🛒</h1>

    <div v-if="cart.items.length === 0" class="text-center py-24">
      <div class="text-7xl mb-4 animate-bounce-slow">🛒</div>
      <p class="text-white/50 font-body text-lg mb-6">Tu carrito está vacío</p>
      <router-link to="/catalog" class="btn-candy">Explorar Catálogo 🍬</router-link>
    </div>

    <div v-else class="grid grid-cols-1 lg:grid-cols-3 gap-8">
      <div class="lg:col-span-2 space-y-4">
        <div v-for="item in cart.items" :key="item.id" class="card-glass flex items-center gap-5 p-5">
          <div class="w-20 h-20 rounded-2xl flex items-center justify-center text-4xl flex-shrink-0" style="background:rgba(255,107,157,0.1)">{{ item.emoji }}</div>
          <div class="flex-1 min-w-0">
            <h3 class="font-display text-white text-xl">{{ item.name }}</h3>
            <p class="text-candy-pink font-bold text-lg">${{ item.price.toFixed(2) }} c/u</p>
          </div>
          <div class="flex items-center gap-3">
            <button @click="cart.updateQty(item.id, item.qty-1)" class="w-9 h-9 rounded-full bg-white/10 hover:bg-candy-pink/30 flex items-center justify-center text-white font-bold transition-colors">−</button>
            <span class="text-white font-display text-xl w-8 text-center">{{ item.qty }}</span>
            <button @click="cart.updateQty(item.id, item.qty+1)" class="w-9 h-9 rounded-full bg-white/10 hover:bg-candy-pink/30 flex items-center justify-center text-white font-bold transition-colors">+</button>
          </div>
          <div class="text-right">
            <div class="font-display text-candy-yellow text-xl">${{ (item.price*item.qty).toFixed(2) }}</div>
            <button @click="cart.removeItem(item.id)" class="text-white/30 hover:text-red-400 transition-colors text-sm mt-1">Eliminar</button>
          </div>
        </div>
      </div>
      <div class="card-glass h-fit sticky top-24 space-y-4">
        <h2 class="font-display text-xl text-white">Resumen</h2>
        <div class="flex justify-between text-white/60 font-body text-sm"><span>Subtotal ({{ cart.count }} items)</span><span>${{ cart.total.toFixed(2) }}</span></div>
        <div class="flex justify-between text-white/60 font-body text-sm"><span>Envío</span><span>Se calcula al pagar</span></div>
        <div class="flex justify-between font-display text-xl pt-3 border-t border-white/10"><span class="text-white">Total</span><span class="text-candy-yellow">${{ cart.total.toFixed(2) }}</span></div>
        <router-link to="/checkout" class="btn-candy block text-center w-full">Ir a pagar 💳</router-link>
        <button @click="cart.clearCart()" class="btn-secondary w-full text-sm">Vaciar carrito</button>
      </div>
    </div>
  </div>
</template>
<script setup>
import { useCartStore } from '@/stores/cart'
const cart = useCartStore()
</script>
