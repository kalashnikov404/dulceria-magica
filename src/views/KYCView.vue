<template>
  <div class="min-h-screen flex items-center justify-center px-4 py-12">
    <div class="w-full max-w-2xl">
      <div class="text-center mb-10">
        <div class="text-6xl mb-4 animate-bounce-slow">🪪</div>
        <h1 class="font-display text-4xl text-white mb-3">Verificación de <span class="text-gradient">Identidad</span></h1>
        <p class="text-white/60 font-body max-w-md mx-auto">Para proteger a nuestra comunidad, necesitamos verificar que eres una persona real. Es rápido y seguro.</p>
      </div>

      <!-- Progress -->
      <div class="flex items-center justify-center gap-2 mb-10">
        <div v-for="(s, i) in steps" :key="i" class="flex items-center gap-2">
          <div class="w-8 h-8 rounded-full flex items-center justify-center text-sm font-bold transition-all duration-300"
            :style="currentStep > i ? 'background:linear-gradient(135deg,#4ECDC4,#9B59B6)' : currentStep===i ? 'background:linear-gradient(135deg,#FF6B9D,#E91E8C)' : 'background:rgba(255,255,255,0.1)'">
            <span v-if="currentStep > i">✓</span>
            <span v-else class="text-white">{{ i+1 }}</span>
          </div>
          <span class="text-xs font-body hidden sm:block" :class="currentStep>=i ? 'text-white' : 'text-white/30'">{{ s }}</span>
          <div v-if="i < steps.length-1" class="w-8 h-px" :style="currentStep > i ? 'background:#4ECDC4' : 'background:rgba(255,255,255,0.1)'"></div>
        </div>
      </div>

      <!-- Step 1: INE -->
      <div v-if="currentStep===0" class="card-glass space-y-6">
        <div>
          <h2 class="font-display text-2xl text-white mb-2">📋 Sube tu INE</h2>
          <p class="text-white/60 font-body text-sm">Necesitamos ambos lados de tu credencial de elector vigente</p>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div v-for="side in ['Frente', 'Reverso']" :key="side">
            <label class="text-white/60 text-sm font-body mb-2 block">INE — {{ side }}</label>
            <label class="border-2 border-dashed rounded-2xl h-36 flex flex-col items-center justify-center cursor-pointer transition-all duration-200 hover:border-candy-pink"
              :class="ineFiles[side] ? 'border-candy-mint' : 'border-white/20'">
              <input type="file" accept="image/*" class="hidden" @change="e => handleFileUpload(e, side)" />
              <div v-if="ineFiles[side]" class="text-center">
                <div class="text-3xl mb-1">✅</div>
                <div class="text-candy-mint text-xs font-body">{{ ineFiles[side].name.substring(0,20) }}</div>
              </div>
              <div v-else class="text-center">
                <div class="text-3xl mb-2">📷</div>
                <div class="text-white/40 text-xs font-body">Toca para subir</div>
              </div>
            </label>
          </div>
        </div>

        <div class="p-4 rounded-2xl" style="background:rgba(78,205,196,0.1);border:1px solid rgba(78,205,196,0.3)">
          <p class="text-candy-mint text-sm font-body flex items-start gap-2">
            <span>🔒</span>
            <span>Tus documentos son cifrados y solo usados para verificación. No compartimos tu información con terceros.</span>
          </p>
        </div>

        <button @click="currentStep=1" :disabled="!ineFiles['Frente'] || !ineFiles['Reverso']" class="btn-candy w-full" :class="(!ineFiles['Frente']||!ineFiles['Reverso']) ? 'opacity-50 cursor-not-allowed' : ''">
          Continuar →
        </button>
      </div>

      <!-- Step 2: Selfie -->
      <div v-else-if="currentStep===1" class="card-glass space-y-6">
        <div>
          <h2 class="font-display text-2xl text-white mb-2">🤳 Selfie de verificación</h2>
          <p class="text-white/60 font-body text-sm">Tómate una foto sosteniendo tu INE para confirmar que eres tú</p>
        </div>

        <div class="border-2 border-dashed rounded-2xl h-56 flex flex-col items-center justify-center cursor-pointer transition-all duration-200 hover:border-candy-pink" :class="selfieFile ? 'border-candy-mint' : 'border-white/20'">
          <label class="w-full h-full flex flex-col items-center justify-center cursor-pointer">
            <input type="file" accept="image/*" capture="user" class="hidden" @change="e => selfieFile = e.target.files[0]" />
            <div v-if="selfieFile" class="text-center">
              <div class="text-5xl mb-2">✅</div>
              <div class="text-candy-mint font-body text-sm">Selfie cargada</div>
            </div>
            <div v-else class="text-center">
              <div class="text-5xl mb-3">🤳</div>
              <div class="text-white/60 font-body">Toca para tomar foto</div>
              <div class="text-white/30 font-body text-sm mt-1">Sostén tu INE junto a tu rostro</div>
            </div>
          </label>
        </div>

        <ul class="space-y-2">
          <li v-for="tip in selfieTips" :key="tip" class="flex items-center gap-2 text-sm font-body text-white/60">
            <span class="text-candy-yellow">✓</span>{{ tip }}
          </li>
        </ul>

        <div class="flex gap-3">
          <button @click="currentStep=0" class="btn-secondary flex-1">← Atrás</button>
          <button @click="currentStep=2" :disabled="!selfieFile" class="btn-candy flex-1" :class="!selfieFile ? 'opacity-50 cursor-not-allowed' : ''">Continuar →</button>
        </div>
      </div>

      <!-- Step 3: Datos adicionales -->
      <div v-else-if="currentStep===2" class="card-glass space-y-5">
        <div>
          <h2 class="font-display text-2xl text-white mb-2">📍 Datos de contacto</h2>
          <p class="text-white/60 font-body text-sm">Necesitamos tu información para procesar pedidos</p>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div>
            <label class="text-white/60 text-sm font-body mb-1.5 block">Teléfono</label>
            <input v-model="extraData.phone" type="tel" placeholder="55 1234 5678" class="input-candy" />
          </div>
          <div>
            <label class="text-white/60 text-sm font-body mb-1.5 block">Código Postal</label>
            <input v-model="extraData.cp" type="text" placeholder="06600" class="input-candy" maxlength="5" />
          </div>
        </div>
        <div>
          <label class="text-white/60 text-sm font-body mb-1.5 block">Calle y número</label>
          <input v-model="extraData.street" type="text" placeholder="Ej. Insurgentes Sur 1234" class="input-candy" />
        </div>
        <div class="grid grid-cols-2 gap-4">
          <div>
            <label class="text-white/60 text-sm font-body mb-1.5 block">Colonia</label>
            <input v-model="extraData.neighborhood" type="text" placeholder="Colonia" class="input-candy" />
          </div>
          <div>
            <label class="text-white/60 text-sm font-body mb-1.5 block">Alcaldía / Municipio</label>
            <input v-model="extraData.municipality" type="text" placeholder="Benito Juárez" class="input-candy" />
          </div>
        </div>

        <div class="flex gap-3">
          <button @click="currentStep=1" class="btn-secondary flex-1">← Atrás</button>
          <button @click="handleSubmit" :disabled="submitting" class="btn-candy flex-1">
            <span v-if="!submitting">Enviar verificación 🚀</span>
            <span v-else class="flex items-center justify-center gap-2"><span class="animate-spin">🍭</span> Enviando...</span>
          </button>
        </div>
      </div>

      <!-- Step 4: Pending -->
      <div v-else class="card-glass text-center space-y-6 py-8">
        <div class="text-7xl animate-bounce-slow">⏳</div>
        <h2 class="font-display text-3xl text-white">¡Solicitud enviada!</h2>
        <p class="text-white/60 font-body max-w-sm mx-auto">Tu verificación está en revisión. Te notificaremos por correo electrónico en las próximas 24 horas. ¡Gracias por tu paciencia!</p>
        <div class="p-4 rounded-2xl" style="background:rgba(255,217,61,0.1);border:1px solid rgba(255,217,61,0.3)">
          <p class="text-candy-yellow text-sm font-body">🌟 Una vez aprobado, tendrás acceso completo al catálogo de dulces</p>
        </div>
        <router-link to="/" class="btn-candy inline-block px-10">Ir al inicio</router-link>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { supabase } from '@/lib/supabase'
import { useAuthStore } from '@/stores/auth'
import { useToast } from 'vue-toastification'

const auth = useAuthStore()
const toast = useToast()
const currentStep = ref(0)
const submitting = ref(false)
const ineFiles = ref({})
const selfieFile = ref(null)
const extraData = ref({ phone:'', cp:'', street:'', neighborhood:'', municipality:'' })
const steps = ['INE', 'Selfie', 'Datos', 'Listo']
const selfieTips = ['Buena iluminación','Rostro visible y sin lentes de sol','INE legible junto a tu cara','Sin filtros ni ediciones']

function handleFileUpload(e, side) { ineFiles.value[side] = e.target.files[0] }

async function handleSubmit() {
  submitting.value = true
  try {
    // In production: upload files to Supabase Storage and call KYC API
    await supabase.from('kyc_requests').insert({
      user_id: auth.user?.id,
      status: 'pending',
      extra_data: extraData.value,
      submitted_at: new Date().toISOString()
    })
    // Update profile
    await supabase.from('profiles').update({ kyc_status: 'pending', ...extraData.value }).eq('id', auth.user?.id)
    await auth.fetchProfile()
    currentStep.value = 3
    toast.success('¡Verificación enviada! La revisaremos pronto 🎉')
  } catch {
    toast.error('Error al enviar. Intenta de nuevo.')
  } finally {
    submitting.value = false
  }
}
</script>
