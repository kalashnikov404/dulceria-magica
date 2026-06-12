<template>
  <div class="min-h-screen px-4 py-8 max-w-7xl mx-auto">
    <!-- Header -->
    <div class="mb-10">
      <div class="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
        <div>
          <h1 class="font-display text-4xl text-white mb-1">Catálogo <span class="text-gradient">Mágico 🍬</span></h1>
          <p class="text-white/50 font-body">{{ products.filtered.length }} productos disponibles</p>
        </div>
        <div class="flex gap-3">
          <div class="relative flex-1 md:w-64">
            <span class="absolute left-4 top-1/2 -translate-y-1/2 text-white/40">🔍</span>
            <input v-model="products.searchQuery" type="text" placeholder="Buscar dulces..." class="input-candy pl-10 w-full" />
          </div>
        </div>
      </div>

      <!-- Category Filter -->
      <div class="flex gap-3 overflow-x-auto pb-2 scrollbar-hide">
        <button @click="products.selectedCategory='all'"
          :class="['px-5 py-2 rounded-full font-display text-sm font-bold transition-all whitespace-nowrap', products.selectedCategory==='all' ? 'text-white glow-pink' : 'text-white/50 hover:text-white bg-white/5']"
          :style="products.selectedCategory==='all' ? 'background:linear-gradient(135deg,#FF6B9D,#9B59B6)' : ''">
          🍬 Todos
        </button>
        <button v-for="cat in categoryOptions" :key="cat.value" @click="products.selectedCategory=cat.value"
          :class="['px-5 py-2 rounded-full font-display text-sm font-bold transition-all whitespace-nowrap', products.selectedCategory===cat.value ? 'text-white glow-pink' : 'text-white/50 hover:text-white bg-white/5']"
          :style="products.selectedCategory===cat.value ? 'background:linear-gradient(135deg,#FF6B9D,#9B59B6)' : ''">
          {{ cat.icon }} {{ cat.label }}
        </button>
      </div>
    </div>

    <!-- Loading -->
    <div v-if="products.loading" class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-5">
      <div v-for="i in 8" :key="i" class="card-glass h-64 shimmer"></div>
    </div>

    <!-- Empty state (demo products) -->
    <div v-else>
      <div v-if="products.filtered.length === 0 && !demoProducts.length" class="text-center py-24">
        <div class="text-6xl mb-4 animate-bounce-slow">🍬</div>
        <p class="text-white/50 font-body text-lg">No hay productos disponibles aún</p>
        <p class="text-white/30 font-body text-sm mt-2">¡Vuelve pronto, los vendedores están preparando sus dulces!</p>
      </div>

      <!-- Products Grid -->
      <div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-5">
        <div v-for="product in displayProducts" :key="product.id"
          class="card-glass product-card cursor-pointer overflow-hidden group"
          @click="router.push(`/product/${product.id}`)">
          <!-- Product image -->
          <div class="h-40 rounded-2xl mb-4 flex items-center justify-center text-6xl relative overflow-hidden" style="background:linear-gradient(135deg,rgba(255,107,157,0.15),rgba(155,89,182,0.15))">
            <span class="group-hover:scale-110 transition-transform duration-300">{{ product.emoji }}</span>
            <div v-if="product.stock <= 5 && product.stock > 0" class="absolute top-2 right-2 px-2 py-0.5 rounded-full text-xs font-bold text-white" style="background:#FF8C42">¡Últimos!</div>
            <div v-if="product.stock === 0" class="absolute inset-0 bg-black/50 flex items-center justify-center rounded-2xl">
              <span class="text-white/70 font-display text-sm">Agotado</span>
            </div>
            <div v-if="product.is_featured" class="absolute top-2 left-2 text-sm">⭐</div>
          </div>

          <div class="space-y-2">
            <h3 class="font-display text-white text-lg leading-tight">{{ product.name }}</h3>
            <p class="text-white/50 font-body text-xs line-clamp-2">{{ product.description }}</p>
            <div class="flex items-center justify-between">
              <span class="font-display text-2xl text-candy-yellow">${{ product.price.toFixed(2) }}</span>
              <span class="text-white/30 font-body text-xs">x{{ product.weight_g }}g</span>
            </div>
            <div class="flex items-center justify-between text-xs font-body text-white/40">
              <span>🏪 {{ product.vendor_name }}</span>
              <span class="flex items-center gap-1">⭐ {{ product.rating || '4.8' }}</span>
            </div>
          </div>

          <button @click.stop="addToCart(product)" :disabled="product.stock===0"
            class="mt-4 w-full py-2.5 rounded-xl font-display text-sm font-bold transition-all duration-200 text-white"
            :style="product.stock===0 ? 'background:rgba(255,255,255,0.1);color:rgba(255,255,255,0.3)' : 'background:linear-gradient(135deg,#FF6B9D,#9B59B6)'"
            :class="product.stock>0 ? 'hover:shadow-lg hover:scale-[1.02] active:scale-95' : 'cursor-not-allowed'">
            {{ product.stock===0 ? 'Agotado' : '🛒 Agregar' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useProductsStore } from '@/stores/products'
import { useCartStore } from '@/stores/cart'

const router = useRouter()
const products = useProductsStore()
const cart = useCartStore()

const categoryOptions = [
  { value:'gomitas', label:'Gomitas', icon:'🍬' },
  { value:'chocolates', label:'Chocolates', icon:'🍫' },
  { value:'paletas', label:'Paletas', icon:'🍭' },
  { value:'cupcakes', label:'Cupcakes', icon:'🧁' },
  { value:'mochis', label:'Mochis', icon:'🍡' },
  { value:'galletas', label:'Galletas', icon:'🍪' },
]

const demoProducts = [
  { id:'d1', name:'Gomitas Enchiladas XL', emoji:'🍬', price:89, stock:50, description:'Las mejores gomitas enchiladas artesanales de CDMX', category:'gomitas', vendor_name:'La Tiendita de Mary', weight_g:200, is_featured:true, rating:'4.9' },
  { id:'d2', name:'Paleta de Tamarindo', emoji:'🍭', price:45, stock:30, description:'Paleta artesanal de tamarindo con chamoy', category:'paletas', vendor_name:'Dulces Lupita', weight_g:80, rating:'4.7' },
  { id:'d3', name:'Chocolate Artesanal Oscuro', emoji:'🍫', price:120, stock:20, description:'70% cacao, elaborado a mano con ingredientes premium', category:'chocolates', vendor_name:'ChocoArt MX', weight_g:100, is_featured:true, rating:'5.0' },
  { id:'d4', name:'Cupcake de Fresa', emoji:'🧁', price:65, stock:15, description:'Cupcake esponjoso con betún de fresa natural', category:'cupcakes', vendor_name:'Pastelería Dulce Hogar', weight_g:120, rating:'4.8' },
  { id:'d5', name:'Mochi de Mango', emoji:'🍡', price:55, stock:25, description:'Mochi japonés relleno de crema de mango Ataulfo', category:'mochis', vendor_name:'Sweet Japan MX', weight_g:60, rating:'4.9' },
  { id:'d6', name:'Galletas de Avena y Choco', emoji:'🍪', price:75, stock:40, description:'Galletas artesanales con chispas de chocolate belga', category:'galletas', vendor_name:'La Panadería de Ana', weight_g:150, rating:'4.6' },
  { id:'d7', name:'Gomitas de Sandía', emoji:'🍉', price:79, stock:3, description:'Gomitas con sabor intenso a sandía natural', category:'gomitas', vendor_name:'La Tiendita de Mary', weight_g:180, rating:'4.5' },
  { id:'d8', name:'Paleta de Chamoy Mega', emoji:'🌶️', price:55, stock:0, description:'Paleta gigante de chamoy para los valientes', category:'paletas', vendor_name:'Dulces Lupita', weight_g:120, rating:'4.3' },
]

const displayProducts = computed(() => {
  let list = products.filtered.length > 0 ? products.filtered : demoProducts
  if (products.selectedCategory !== 'all') {
    list = list.filter(p => p.category === products.selectedCategory)
  }
  if (products.searchQuery) {
    const q = products.searchQuery.toLowerCase()
    list = list.filter(p => p.name.toLowerCase().includes(q) || p.description?.toLowerCase().includes(q))
  }
  return list
})

function addToCart(product) {
  cart.addItem(product)
}

onMounted(() => products.fetchProducts())
</script>
