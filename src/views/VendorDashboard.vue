<template>
  <div class="min-h-screen px-4 py-8 max-w-7xl mx-auto">
    <div class="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-10">
      <div>
        <h1 class="font-display text-4xl text-white mb-1">Mi Tienda 🏪</h1>
        <p class="text-white/50 font-body">Bienvenido, <span class="text-candy-pink font-bold">{{ auth.profile?.full_name }}</span></p>
      </div>
      <div class="flex gap-3">
        <button @click="showInviteModal=true" class="btn-secondary px-5 py-2.5 text-sm">💌 Invitar Comprador</button>
        <button @click="showProductModal=true; editingProduct=null" class="btn-candy px-5 py-2.5 text-sm">+ Nuevo Producto</button>
      </div>
    </div>

    <!-- Subscription Alert -->
    <div v-if="!auth.profile?.subscription_active" class="card-glass p-5 mb-8 flex items-start gap-4" style="border-color:rgba(255,217,61,0.4);background:rgba(255,217,61,0.08)">
      <span class="text-3xl">⚠️</span>
      <div class="flex-1">
        <h3 class="font-display text-candy-yellow text-lg mb-1">Suscripción inactiva</h3>
        <p class="text-white/60 font-body text-sm">Para publicar productos necesitas una suscripción activa. Tu tienda está en pausa.</p>
      </div>
      <button @click="handleSubscribe" class="btn-candy px-5 py-2 text-sm">Activar — $299/mes</button>
    </div>

    <!-- Stats -->
    <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-10">
      <div v-for="stat in stats" :key="stat.label" class="card-glass text-center">
        <div class="text-3xl mb-2">{{ stat.icon }}</div>
        <div class="font-display text-3xl text-white">{{ stat.value }}</div>
        <div class="text-white/50 font-body text-sm">{{ stat.label }}</div>
      </div>
    </div>

    <!-- Products Table -->
    <div class="card-glass mb-8">
      <div class="flex items-center justify-between mb-6">
        <h2 class="font-display text-2xl text-white">Mis Productos</h2>
        <span class="badge-role-vendor">{{ vendorProducts.length }} productos</span>
      </div>

      <div v-if="loadingProducts" class="space-y-3">
        <div v-for="i in 4" :key="i" class="h-16 rounded-2xl shimmer"></div>
      </div>

      <div v-else-if="vendorProducts.length === 0" class="text-center py-12">
        <div class="text-5xl mb-3">📦</div>
        <p class="text-white/50 font-body">No tienes productos aún</p>
        <button @click="showProductModal=true" class="btn-candy mt-4 text-sm px-6">Agregar primer producto</button>
      </div>

      <div v-else class="overflow-x-auto">
        <table class="w-full">
          <thead>
            <tr class="text-white/40 font-body text-sm border-b border-white/10">
              <th class="text-left py-3 px-4">Producto</th>
              <th class="text-left py-3 px-4">Categoría</th>
              <th class="text-left py-3 px-4">Precio</th>
              <th class="text-left py-3 px-4">Stock</th>
              <th class="text-left py-3 px-4">Estado</th>
              <th class="text-right py-3 px-4">Acciones</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="p in vendorProducts" :key="p.id" class="border-b border-white/5 hover:bg-white/3 transition-colors">
              <td class="py-4 px-4">
                <div class="flex items-center gap-3">
                  <span class="text-2xl">{{ p.emoji || '🍬' }}</span>
                  <div>
                    <div class="font-body font-bold text-white text-sm">{{ p.name }}</div>
                    <div class="text-white/40 text-xs">{{ p.weight_g }}g</div>
                  </div>
                </div>
              </td>
              <td class="py-4 px-4 text-white/60 font-body text-sm capitalize">{{ p.category }}</td>
              <td class="py-4 px-4 font-display text-candy-yellow">${{ p.price }}</td>
              <td class="py-4 px-4">
                <span class="font-body text-sm" :class="p.stock > 10 ? 'text-candy-mint' : p.stock > 0 ? 'text-candy-yellow' : 'text-candy-coral'">{{ p.stock }} uds.</span>
              </td>
              <td class="py-4 px-4">
                <span class="px-2 py-0.5 rounded-full text-xs font-bold" :style="p.is_active ? 'background:rgba(78,205,196,0.2);color:#4ECDC4' : 'background:rgba(255,107,107,0.2);color:#FF6B6B'">
                  {{ p.is_active ? '✓ Activo' : '✗ Pausado' }}
                </span>
              </td>
              <td class="py-4 px-4 text-right">
                <div class="flex items-center justify-end gap-2">
                  <button @click="editProduct(p)" class="w-8 h-8 rounded-xl bg-white/10 hover:bg-white/20 flex items-center justify-center text-sm transition-colors">✏️</button>
                  <button @click="toggleProduct(p)" class="w-8 h-8 rounded-xl bg-white/10 hover:bg-white/20 flex items-center justify-center text-sm transition-colors">{{ p.is_active ? '⏸' : '▶' }}</button>
                  <button @click="confirmDelete(p)" class="w-8 h-8 rounded-xl hover:bg-red-500/20 flex items-center justify-center text-sm transition-colors">🗑️</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Recent Orders -->
    <div class="card-glass">
      <h2 class="font-display text-2xl text-white mb-6">Pedidos Recientes 📋</h2>
      <div class="text-center py-10">
        <div class="text-4xl mb-3">📭</div>
        <p class="text-white/40 font-body">Los pedidos aparecerán aquí cuando tengas ventas</p>
      </div>
    </div>

    <!-- Invite Modal -->
    <teleport to="body">
      <div v-if="showInviteModal" class="fixed inset-0 z-50 flex items-center justify-center px-4 modal-backdrop" @click.self="showInviteModal=false">
        <div class="card-glass w-full max-w-md">
          <h2 class="font-display text-2xl text-white mb-2">💌 Invitar Comprador</h2>
          <p class="text-white/50 font-body text-sm mb-6">Genera un token para que un comprador pueda registrarse</p>
          <div class="mb-4">
            <label class="text-white/60 text-sm font-body mb-1.5 block">Email del invitado (opcional)</label>
            <input v-model="inviteEmail" type="email" placeholder="amigo@email.com" class="input-candy" />
          </div>
          <button @click="generateInvite" :disabled="generatingInvite" class="btn-candy w-full mb-3">
            <span v-if="!generatingInvite">Generar Token 🎲</span>
            <span v-else class="flex items-center gap-2 justify-center"><span class="animate-spin">🍭</span> Generando...</span>
          </button>
          <div v-if="generatedToken" class="p-4 rounded-2xl mb-4" style="background:rgba(78,205,196,0.1);border:1px solid rgba(78,205,196,0.3)">
            <p class="text-candy-mint text-xs mb-2 font-body">Link de invitación:</p>
            <p class="text-white font-body text-sm break-all">{{ inviteLink }}</p>
            <button @click="copyInvite" class="mt-3 text-candy-pink text-sm font-bold hover:text-candy-yellow transition-colors">{{ copied ? '✓ Copiado!' : '📋 Copiar link' }}</button>
          </div>
          <button @click="showInviteModal=false; generatedToken=''" class="btn-secondary w-full">Cerrar</button>
        </div>
      </div>
    </teleport>

    <!-- Product Modal -->
    <teleport to="body">
      <div v-if="showProductModal" class="fixed inset-0 z-50 flex items-center justify-center px-4 modal-backdrop overflow-y-auto py-8" @click.self="showProductModal=false">
        <div class="card-glass w-full max-w-lg my-auto">
          <h2 class="font-display text-2xl text-white mb-6">{{ editingProduct ? 'Editar Producto' : 'Nuevo Producto' }} 🍬</h2>
          <div class="space-y-4">
            <div class="grid grid-cols-2 gap-4">
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Emoji</label>
                <input v-model="productForm.emoji" class="input-candy text-2xl" placeholder="🍬" maxlength="2" />
              </div>
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Categoría</label>
                <select v-model="productForm.category" class="input-candy">
                  <option value="">Seleccionar...</option>
                  <option v-for="c in categoryOptions" :key="c" :value="c">{{ c }}</option>
                </select>
              </div>
            </div>
            <div>
              <label class="text-white/60 text-sm font-body mb-1.5 block">Nombre del producto</label>
              <input v-model="productForm.name" class="input-candy" placeholder="Ej. Gomitas Enchiladas XL" />
            </div>
            <div>
              <label class="text-white/60 text-sm font-body mb-1.5 block">Descripción</label>
              <textarea v-model="productForm.description" class="input-candy resize-none" rows="2" placeholder="Describe tu producto..."></textarea>
            </div>
            <div class="grid grid-cols-3 gap-4">
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Precio ($MXN)</label>
                <input v-model.number="productForm.price" type="number" class="input-candy" placeholder="89" min="0" />
              </div>
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Stock</label>
                <input v-model.number="productForm.stock" type="number" class="input-candy" placeholder="50" min="0" />
              </div>
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Peso (g)</label>
                <input v-model.number="productForm.weight_g" type="number" class="input-candy" placeholder="200" min="0" />
              </div>
            </div>
            <div class="flex items-center gap-3">
              <input type="checkbox" v-model="productForm.is_featured" id="featured" class="w-5 h-5 accent-pink-500" />
              <label for="featured" class="text-white/70 font-body text-sm cursor-pointer">⭐ Marcar como producto destacado</label>
            </div>
          </div>
          <div class="flex gap-3 mt-6">
            <button @click="showProductModal=false" class="btn-secondary flex-1">Cancelar</button>
            <button @click="saveProduct" :disabled="savingProduct" class="btn-candy flex-1">
              <span v-if="!savingProduct">{{ editingProduct ? 'Guardar cambios' : 'Publicar producto' }}</span>
              <span v-else class="flex items-center gap-2 justify-center"><span class="animate-spin">🍭</span></span>
            </button>
          </div>
        </div>
      </div>
    </teleport>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useAuthStore } from '@/stores/auth'
import { useProductsStore } from '@/stores/products'
import { supabase } from '@/lib/supabase'
import { useToast } from 'vue-toastification'

const auth = useAuthStore()
const productsStore = useProductsStore()
const toast = useToast()

const vendorProducts = ref([])
const loadingProducts = ref(false)
const showInviteModal = ref(false)
const showProductModal = ref(false)
const editingProduct = ref(null)
const inviteEmail = ref('')
const generatedToken = ref('')
const generatingInvite = ref(false)
const copied = ref(false)
const savingProduct = ref(false)

const categoryOptions = ['gomitas','chocolates','paletas','cupcakes','mochis','galletas','pasteles','otro']
const productForm = ref({ name:'', description:'', price:0, stock:0, weight_g:0, category:'', emoji:'🍬', is_featured:false, is_active:true })
const stats = ref([
  { icon:'📦', label:'Productos', value:0 },
  { icon:'🛍️', label:'Pedidos', value:0 },
  { icon:'💰', label:'Ventas totales', value:'$0' },
  { icon:'⭐', label:'Calificación', value:'—' },
])

const inviteLink = ref('')

async function loadProducts() {
  loadingProducts.value = true
  vendorProducts.value = await productsStore.fetchVendorProducts(auth.user?.id)
  stats.value[0].value = vendorProducts.value.length
  loadingProducts.value = false
}

async function generateInvite() {
  generatingInvite.value = true
  const token = crypto.randomUUID()
  const expiresAt = new Date(Date.now() + 7*24*60*60*1000).toISOString()
  await supabase.from('invitations').insert({
    token, created_by: auth.user?.id, invited_email: inviteEmail.value || null, expires_at: expiresAt, used: false
  })
  generatedToken.value = token
  inviteLink.value = `${window.location.origin}/invite/${token}`
  generatingInvite.value = false
}

async function copyInvite() {
  await navigator.clipboard.writeText(inviteLink.value)
  copied.value = true
  setTimeout(() => copied.value=false, 2000)
}

function editProduct(p) { editingProduct.value=p; Object.assign(productForm.value, p); showProductModal.value=true }

async function saveProduct() {
  savingProduct.value = true
  const payload = { ...productForm.value, vendor_id: auth.user?.id }
  if (editingProduct.value) payload.id = editingProduct.value.id
  const { error } = await productsStore.saveProduct(payload)
  if (!error) {
    toast.success(editingProduct.value ? 'Producto actualizado' : 'Producto publicado 🎉')
    showProductModal.value = false
    await loadProducts()
  } else {
    toast.error('Error al guardar')
  }
  savingProduct.value = false
}

async function toggleProduct(p) {
  await supabase.from('products').update({ is_active: !p.is_active }).eq('id', p.id)
  await loadProducts()
}

async function confirmDelete(p) {
  if (confirm(`¿Eliminar "${p.name}"?`)) {
    await productsStore.deleteProduct(p.id)
    await loadProducts()
    toast.info('Producto eliminado')
  }
}

function handleSubscribe() {
  toast.info('Redirigiendo a Mercado Pago... (integración pendiente de credenciales)')
}

onMounted(loadProducts)
</script>
