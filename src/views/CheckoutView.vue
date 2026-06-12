<template>
  <div class="min-h-screen px-4 py-8 max-w-6xl mx-auto">
    <h1 class="font-display text-4xl text-white mb-8">Finalizar Compra 🛍️</h1>

    <div v-if="cart.items.length === 0" class="text-center py-24">
      <div class="text-6xl mb-4">🛒</div>
      <p class="text-white/50 font-body">Tu carrito está vacío</p>
      <router-link to="/catalog" class="btn-candy inline-block mt-6">Ver Catálogo</router-link>
    </div>

    <div v-else class="grid grid-cols-1 lg:grid-cols-3 gap-8">
      <!-- Left: Address + Shipping -->
      <div class="lg:col-span-2 space-y-6">

        <!-- Address Section -->
        <div class="card-glass">
          <h2 class="font-display text-2xl text-white mb-6">📍 Dirección de entrega</h2>
          <div class="space-y-4">
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Nombre del destinatario</label>
                <input v-model="form.name" class="input-candy" :placeholder="auth.profile?.full_name || 'Nombre completo'" />
              </div>
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Teléfono de contacto</label>
                <input v-model="form.phone" type="tel" class="input-candy" placeholder="55 1234 5678" />
              </div>
            </div>
            <div>
              <label class="text-white/60 text-sm font-body mb-1.5 block">Calle y número exterior/interior</label>
              <input v-model="form.street" class="input-candy" placeholder="Ej. Insurgentes Sur 1234, Int. 5" />
            </div>
            <div class="grid grid-cols-2 gap-4">
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Colonia</label>
                <input v-model="form.neighborhood" class="input-candy" placeholder="Colonia" />
              </div>
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Código Postal</label>
                <input v-model="form.cp" class="input-candy" placeholder="06600" maxlength="5" @input="onCpChange" />
              </div>
            </div>
            <div class="grid grid-cols-2 gap-4">
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Alcaldía / Municipio</label>
                <input v-model="form.municipality" class="input-candy" placeholder="Benito Juárez" />
              </div>
              <div>
                <label class="text-white/60 text-sm font-body mb-1.5 block">Ciudad</label>
                <input v-model="form.city" class="input-candy" placeholder="Ciudad de México" />
              </div>
            </div>
            <div>
              <label class="text-white/60 text-sm font-body mb-1.5 block">Referencias</label>
              <textarea v-model="form.notes" class="input-candy resize-none" rows="2" placeholder="Entre calles, color de la fachada, etc."></textarea>
            </div>
          </div>
        </div>

        <!-- Shipping Section -->
        <div class="card-glass">
          <h2 class="font-display text-2xl text-white mb-2">🚚 Método de envío</h2>
          <p class="text-white/50 font-body text-sm mb-6">Cotización basada en tu código postal</p>

          <button v-if="!shipping.quote" @click="calculateShipping" :disabled="!form.cp || form.cp.length < 5 || shipping.loading" class="btn-secondary w-full mb-4">
            <span v-if="!shipping.loading">Calcular envío 📦</span>
            <span v-else class="flex items-center justify-center gap-2"><span class="animate-spin">🍭</span> Calculando...</span>
          </button>

          <div v-if="shipping.quote" class="space-y-3">
            <div v-for="carrier in shipping.quote" :key="carrier.id"
              @click="selectCarrier(carrier)"
              class="p-4 rounded-2xl border-2 transition-all duration-200 cursor-pointer flex items-center gap-4"
              :style="selectedCarrier?.id === carrier.id ? 'border-color:#FF6B9D;background:rgba(255,107,157,0.1)' : 'border-color:rgba(255,255,255,0.1);background:rgba(255,255,255,0.03)'">
              <div class="text-3xl">{{ carrier.logo }}</div>
              <div class="flex-1">
                <div class="font-display text-white">{{ carrier.name }}</div>
                <div class="text-white/50 text-sm font-body">{{ carrier.time }}</div>
              </div>
              <div class="font-display text-xl text-candy-yellow">${{ carrier.price }}</div>
              <div class="w-5 h-5 rounded-full border-2 flex items-center justify-center flex-shrink-0" :style="selectedCarrier?.id === carrier.id ? 'border-color:#FF6B9D;background:#FF6B9D' : 'border-color:rgba(255,255,255,0.3)'">
                <div v-if="selectedCarrier?.id === carrier.id" class="w-2 h-2 rounded-full bg-white"></div>
              </div>
            </div>
          </div>
        </div>

        <!-- Payment Section -->
        <div class="card-glass">
          <h2 class="font-display text-2xl text-white mb-6">💳 Método de pago</h2>
          <div class="space-y-3">
            <div v-for="pm in paymentMethods" :key="pm.id" @click="selectedPayment=pm.id"
              class="p-4 rounded-2xl border-2 transition-all duration-200 cursor-pointer flex items-center gap-4"
              :style="selectedPayment===pm.id ? 'border-color:#FF6B9D;background:rgba(255,107,157,0.1)' : 'border-color:rgba(255,255,255,0.1)'">
              <div class="text-2xl">{{ pm.icon }}</div>
              <div class="flex-1">
                <div class="font-display text-white">{{ pm.name }}</div>
                <div class="text-white/40 text-xs font-body">{{ pm.desc }}</div>
              </div>
              <div class="w-5 h-5 rounded-full border-2 flex items-center justify-center" :style="selectedPayment===pm.id ? 'border-color:#FF6B9D;background:#FF6B9D' : 'border-color:rgba(255,255,255,0.3)'">
                <div v-if="selectedPayment===pm.id" class="w-2 h-2 rounded-full bg-white"></div>
              </div>
            </div>
          </div>

          <div v-if="selectedPayment==='card'" class="mt-5 space-y-4 p-4 rounded-2xl" style="background:rgba(255,255,255,0.03);border:1px solid rgba(255,255,255,0.1)">
            <p class="text-white/50 text-sm font-body flex items-center gap-2"><span>🔒</span> Pago seguro procesado por Mercado Pago</p>
            <input v-model="cardForm.number" class="input-candy" placeholder="Número de tarjeta" maxlength="19" />
            <div class="grid grid-cols-2 gap-4">
              <input v-model="cardForm.expiry" class="input-candy" placeholder="MM/AA" maxlength="5" />
              <input v-model="cardForm.cvv" class="input-candy" placeholder="CVV" maxlength="4" type="password" />
            </div>
            <input v-model="cardForm.name" class="input-candy" placeholder="Nombre en la tarjeta" />
          </div>
        </div>
      </div>

      <!-- Right: Order Summary -->
      <div class="space-y-6">
        <div class="card-glass sticky top-24">
          <h2 class="font-display text-xl text-white mb-5">Resumen de pedido</h2>

          <div class="space-y-3 mb-5">
            <div v-for="item in cart.items" :key="item.id" class="flex items-center gap-3">
              <div class="text-2xl w-10 h-10 rounded-xl flex items-center justify-center" style="background:rgba(255,107,157,0.1)">{{ item.emoji }}</div>
              <div class="flex-1 min-w-0">
                <div class="text-sm font-body text-white truncate">{{ item.name }}</div>
                <div class="text-xs text-white/40">x{{ item.qty }}</div>
              </div>
              <div class="text-sm font-bold text-candy-yellow">${{ (item.price * item.qty).toFixed(2) }}</div>
            </div>
          </div>

          <div class="border-t border-white/10 pt-4 space-y-2 mb-5">
            <div class="flex justify-between text-sm font-body">
              <span class="text-white/60">Subtotal</span>
              <span class="text-white">${{ cart.total.toFixed(2) }}</span>
            </div>
            <div class="flex justify-between text-sm font-body">
              <span class="text-white/60">Envío</span>
              <span class="text-white">{{ selectedCarrier ? `$${selectedCarrier.price}` : 'Por calcular' }}</span>
            </div>
            <div class="flex justify-between font-display text-xl pt-2 border-t border-white/10">
              <span class="text-white">Total</span>
              <span class="text-candy-yellow">${{ grandTotal.toFixed(2) }}</span>
            </div>
          </div>

          <button @click="placeOrder" :disabled="placing || !isFormValid" class="btn-candy w-full text-lg" :class="(!isFormValid) ? 'opacity-50 cursor-not-allowed' : ''">
            <span v-if="!placing">Confirmar Pedido 🎉</span>
            <span v-else class="flex items-center justify-center gap-2"><span class="animate-spin">🍭</span> Procesando...</span>
          </button>

          <p class="text-white/30 text-xs text-center mt-3 font-body">🔒 Pago seguro y encriptado</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useCartStore } from '@/stores/cart'
import { useShippingStore } from '@/stores/shipping'
import { useAuthStore } from '@/stores/auth'
import { supabase } from '@/lib/supabase'
import { useToast } from 'vue-toastification'

const cart = useCartStore()
const shipping = useShippingStore()
const auth = useAuthStore()
const router = useRouter()
const toast = useToast()

const form = ref({ name:'', phone:'', street:'', neighborhood:'', cp:'', municipality:'', city:'Ciudad de México', notes:'' })
const selectedCarrier = ref(null)
const selectedPayment = ref('mp')
const cardForm = ref({ number:'', expiry:'', cvv:'', name:'' })
const placing = ref(false)

const paymentMethods = [
  { id:'mp', icon:'💙', name:'Mercado Pago', desc:'Paga con tu cuenta de Mercado Pago' },
  { id:'card', icon:'💳', name:'Tarjeta de crédito/débito', desc:'Visa, Mastercard, American Express' },
  { id:'oxxo', icon:'🏪', name:'OXXO', desc:'Genera tu ficha y paga en cualquier OXXO' },
  { id:'transfer', icon:'🏦', name:'Transferencia SPEI', desc:'Pago inmediato por transferencia bancaria' },
]

const grandTotal = computed(() => cart.total + (selectedCarrier.value?.price || 0))
const isFormValid = computed(() => form.value.name && form.value.phone && form.value.street && form.value.cp && selectedCarrier.value && selectedPayment.value)

function onCpChange() {
  if (form.value.cp.length === 5) shipping.quote = null
}

async function calculateShipping() {
  await shipping.calculateShipping(form.value.cp)
}

function selectCarrier(carrier) {
  selectedCarrier.value = carrier
  shipping.setMethod(carrier)
}

async function placeOrder() {
  placing.value = true
  try {
    const { data, error } = await supabase.from('orders').insert({
      buyer_id: auth.user?.id,
      items: cart.items,
      shipping_address: form.value,
      carrier: selectedCarrier.value,
      payment_method: selectedPayment.value,
      subtotal: cart.total,
      shipping_cost: selectedCarrier.value?.price || 0,
      total: grandTotal.value,
      status: 'pending_payment'
    }).select().single()

    if (error) throw error

    cart.clearCart()
    toast.success('¡Pedido realizado! 🎉 Te enviaremos confirmación por email')
    router.push(`/catalog`)
  } catch (err) {
    toast.error('Error al procesar el pedido. Intenta de nuevo.')
  } finally {
    placing.value = false
  }
}
</script>
