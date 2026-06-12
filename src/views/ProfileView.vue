<template>
  <div class="min-h-screen px-4 py-8 max-w-3xl mx-auto">
    <h1 class="font-display text-4xl text-white mb-8">Mi Perfil 👤</h1>
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
      <!-- Avatar card -->
      <div class="card-glass text-center space-y-4">
        <div class="w-24 h-24 rounded-full mx-auto flex items-center justify-center text-4xl font-bold text-white" style="background:linear-gradient(135deg,#FF6B9D,#9B59B6)">{{ initials }}</div>
        <div>
          <div class="font-display text-xl text-white">{{ auth.profile?.full_name }}</div>
          <div class="text-white/50 text-sm font-body">{{ auth.user?.email }}</div>
        </div>
        <span :class="`badge-role-${auth.profile?.role}`">{{ auth.profile?.role }}</span>
        <div>
          <div class="text-xs text-white/40 font-body mb-1">Estado KYC</div>
          <span class="px-3 py-1 rounded-full text-xs font-bold" :style="auth.profile?.kyc_status==='approved' ? 'background:rgba(78,205,196,0.2);color:#4ECDC4' : 'background:rgba(255,217,61,0.2);color:#FFD93D'">
            {{ auth.profile?.kyc_status === 'approved' ? '✓ Verificado' : auth.profile?.kyc_status === 'pending' ? '⏳ En revisión' : '⚠ Sin verificar' }}
          </span>
        </div>
        <router-link v-if="auth.profile?.kyc_status !== 'approved'" to="/kyc" class="btn-candy block text-sm">Verificar identidad 🪪</router-link>
      </div>

      <!-- Profile form -->
      <div class="md:col-span-2 card-glass space-y-5">
        <h2 class="font-display text-xl text-white">Información personal</h2>
        <div>
          <label class="text-white/60 text-sm font-body mb-1.5 block">Nombre completo</label>
          <input v-model="form.full_name" class="input-candy" />
        </div>
        <div>
          <label class="text-white/60 text-sm font-body mb-1.5 block">Teléfono</label>
          <input v-model="form.phone" type="tel" class="input-candy" placeholder="55 1234 5678" />
        </div>
        <div class="grid grid-cols-2 gap-4">
          <div>
            <label class="text-white/60 text-sm font-body mb-1.5 block">Código Postal</label>
            <input v-model="form.cp" class="input-candy" placeholder="06600" />
          </div>
          <div>
            <label class="text-white/60 text-sm font-body mb-1.5 block">Alcaldía</label>
            <input v-model="form.municipality" class="input-candy" placeholder="Benito Juárez" />
          </div>
        </div>
        <div>
          <label class="text-white/60 text-sm font-body mb-1.5 block">Calle y número</label>
          <input v-model="form.street" class="input-candy" placeholder="Insurgentes Sur 1234" />
        </div>
        <button @click="saveProfile" :disabled="saving" class="btn-candy w-full">
          <span v-if="!saving">Guardar cambios ✓</span>
          <span v-else class="flex items-center gap-2 justify-center"><span class="animate-spin">🍭</span> Guardando...</span>
        </button>
      </div>
    </div>
  </div>
</template>
<script setup>
import { ref, computed, onMounted } from 'vue'
import { useAuthStore } from '@/stores/auth'
import { supabase } from '@/lib/supabase'
import { useToast } from 'vue-toastification'
const auth = useAuthStore()
const toast = useToast()
const saving = ref(false)
const form = ref({ full_name:'', phone:'', cp:'', municipality:'', street:'' })
const initials = computed(() => (auth.profile?.full_name||'').split(' ').map(n=>n[0]).join('').substring(0,2).toUpperCase())
onMounted(() => { if (auth.profile) Object.assign(form.value, auth.profile) })
async function saveProfile() {
  saving.value = true
  await supabase.from('profiles').update(form.value).eq('id', auth.user?.id)
  await auth.fetchProfile()
  toast.success('Perfil actualizado ✓')
  saving.value = false
}
</script>
