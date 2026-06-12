<template>
  <div class="min-h-screen flex items-center justify-center px-4">
    <div class="w-full max-w-md text-center">
      <div class="text-7xl mb-6 animate-bounce-slow">🎉</div>

      <div v-if="validating" class="space-y-4">
        <div class="text-5xl animate-spin inline-block">🍭</div>
        <p class="text-white/60 font-body">Verificando tu invitación...</p>
      </div>

      <div v-else-if="valid" class="card-glass space-y-5">
        <h1 class="font-display text-3xl text-white">¡Fuiste invitado! 🍬</h1>
        <p class="text-white/60 font-body">Alguien te invitó a la Dulcería Mágica CDMX. Crea tu cuenta para acceder al catálogo exclusivo.</p>
        <div class="p-3 rounded-2xl" style="background:rgba(78,205,196,0.1);border:1px solid rgba(78,205,196,0.3)">
          <p class="text-candy-mint text-sm font-body">✓ Token válido · Expira en {{ expiresIn }}</p>
        </div>
        <router-link :to="`/auth?token=${token}&mode=register`" class="btn-candy block w-full text-center">
          Crear mi Cuenta 🚀
        </router-link>
        <router-link to="/auth" class="text-white/40 text-sm hover:text-candy-pink transition-colors block">Ya tengo cuenta</router-link>
      </div>

      <div v-else class="card-glass space-y-5">
        <div class="text-5xl">❌</div>
        <h1 class="font-display text-2xl text-white">Invitación inválida</h1>
        <p class="text-white/50 font-body">Este token no existe, ya fue usado o ha expirado.</p>
        <router-link to="/" class="btn-secondary block w-full text-center">Ir al inicio</router-link>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRoute } from 'vue-router'
import { supabase } from '@/lib/supabase'

const route = useRoute()
const token = route.params.token
const validating = ref(true)
const valid = ref(false)
const invitation = ref(null)

const expiresIn = computed(() => {
  if (!invitation.value?.expires_at) return ''
  const diff = new Date(invitation.value.expires_at) - new Date()
  const days = Math.floor(diff / (1000*60*60*24))
  return days > 0 ? `${days} día${days>1?'s':''}` : 'hoy'
})

onMounted(async () => {
  const { data } = await supabase
    .from('invitations')
    .select('*')
    .eq('token', token)
    .eq('used', false)
    .gte('expires_at', new Date().toISOString())
    .single()
  valid.value = !!data
  invitation.value = data
  validating.value = false
})
</script>
