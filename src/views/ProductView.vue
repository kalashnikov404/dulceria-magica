<template>
  <div class="min-h-screen px-4 py-8 max-w-5xl mx-auto">
    <button @click="router.back()" class="flex items-center gap-2 text-white/50 hover:text-candy-pink transition-colors mb-8 font-body">
      ← Volver al catálogo
    </button>

    <div v-if="loading" class="grid grid-cols-1 md:grid-cols-2 gap-10">
      <div class="h-80 rounded-3xl shimmer"></div>
      <div class="space-y-4">
        <div class="h-10 rounded-2xl shimmer w-3/4"></div>
        <div class="h-6 rounded-xl shimmer w-1/2"></div>
        <div class="h-20 rounded-2xl shimmer"></div>
      </div>
    </div>

    <div v-else-if="product" class="grid grid-cols-1 md:grid-cols-2 gap-10">
      <!-- Image -->
      <div>
        <div class="h-80 rounded-3xl flex items-center justify-center text-[8rem] relative overflow-hidden group" style="background:linear-gradient(135deg,rgba(255,107,157,0.2),rgba(155,89,182,0.2))">
          <span class="group-hover:scale-110 transition-transform duration-500">{{ product.emoji || '🍬' }}</span>
          <div v-if="product.is_featured" class="absolute top-4 left-4 px-3 py-1 rounded-full text-sm font-bold text-white" style="background:linear-gradient(135deg,#FFD93D,#FF8C42)">⭐ Destacado</div>
        </div>
        <div class="flex gap-3 mt-4">
          <div v-for="i in 4" :key="i" class="h-16 flex-1 rounded-2xl flex items-center justify-center text-3xl" style="background:rgba(255,255,255,0.05);border:1px solid rgba(255,255,255,0.1)">
            {{ product.emoji }}
          </div>
        </div>
      </div>

      <!-- Info -->
      <div class="space-y-5">
        <div>
          <div class="flex items-center gap-3 mb-2">
            <span class="badge-role-buyer capitalize">{{ product.category }}</span>
            <span class="flex items-center gap-1 text-candy-yellow text-sm">⭐ {{ product.rating || '4.8' }} ({{ Math.floor(Math.random()*50)+10 }} reseñas)</span>
          </div>
          <h1 class="font-display text-4xl text-white">{{ product.name }}</h1>
          <p class="text-white/50 font-body mt-1">por <span class="text-candy-pink font-bold">{{ product.vendor_name || 'Vendedor verificado' }}</span></p>
        </div>

        <p class="text-white/70 font-body leading-relaxed">{{ product.description }}</p>

        <div class="flex items-center gap-4">
          <span class="font-display text-5xl text-candy-yellow">${{ product.price?.toFixed(2) }}</span>
          <div>
            <div class="text-white/40 text-xs font-body">Peso</div>
            <div class="text-white font-body font-bold">{{ product.weight_g }}g</div>
          </div>
        </div>

        <div class="p-4 rounded-2xl" style="background:rgba(255,255,255,0.04);border:1px solid rgba(255,255,255,0.08)">
          <div class="flex items-center justify-between text-sm font-body">
            <span class="text-white/50">Stock disponible</span>
            <span :class="product.stock > 10 ? 'text-candy-mint' : product.stock > 0 ? 'text-candy-yellow' : 'text-candy-coral'" class="font-bold">
              {{ product.stock > 0 ? `${product.stock} unidades` : 'Agotado' }}
            </span>
          </div>
        </div>

        <div class="flex items-center gap-4">
          <div class="flex items-center gap-2">
            <button @click="qty = Math.max(1, qty-1)" class="w-10 h-10 rounded-full bg-white/10 hover:bg-candy-pink/30 flex items-center justify-center text-white font-bold transition-colors">−</button>
            <span class="text-white font-display text-xl w-8 text-center">{{ qty }}</span>
            <button @click="qty = Math.min(product.stock, qty+1)" class="w-10 h-10 rounded-full bg-white/10 hover:bg-candy-pink/30 flex items-center justify-center text-white font-bold transition-colors">+</button>
          </div>
          <button @click="addToCart" :disabled="product.stock === 0" class="btn-candy flex-1 py-3" :class="product.stock===0 ? 'opacity-50 cursor-not-allowed' : ''">
            🛒 Agregar al carrito
          </button>
        </div>

        <div class="grid grid-cols-3 gap-3">
          <div v-for="ft in features" :key="ft.label" class="text-center p-3 rounded-2xl" style="background:rgba(255,255,255,0.04)">
            <div class="text-2xl mb-1">{{ ft.icon }}</div>
            <div class="text-white/60 font-body text-xs">{{ ft.label }}</div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { supabase } from '@/lib/supabase'
import { useCartStore } from '@/stores/cart'

const route = useRoute()
const router = useRouter()
const cart = useCartStore()
const product = ref(null)
const loading = ref(true)
const qty = ref(1)

const features = [
  { icon: '🌿', label: 'Artesanal' },
  { icon: '🚚', label: 'Envío rápido' },
  { icon: '✅', label: 'Verificado' },
]

function addToCart() {
  for (let i = 0; i < qty.value; i++) cart.addItem(product.value)
}

onMounted(async () => {
  const { data } = await supabase.from('products').select('*').eq('id', route.params.id).single()
  // Demo fallback
  product.value = data || {
    id: route.params.id, name: 'Producto de demostración', emoji: '🍬',
    price: 89, stock: 50, description: 'Producto artesanal de alta calidad elaborado con ingredientes naturales.',
    category: 'gomitas', weight_g: 200, vendor_name: 'Vendedor Demo', is_featured: true, rating: '4.9'
  }
  loading.value = false
})
</script>
