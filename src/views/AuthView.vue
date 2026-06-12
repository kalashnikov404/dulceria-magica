<template>
  <div class="min-h-screen flex items-center justify-center px-4 py-12">
    <!-- Background glow -->
    <div class="absolute top-0 left-1/2 -translate-x-1/2 w-[600px] h-[400px] rounded-full opacity-20" style="background:radial-gradient(circle,#FF6B9D,transparent);filter:blur(80px);pointer-events:none"></div>

    <div class="w-full max-w-md relative z-10">
      <!-- Logo -->
      <div class="text-center mb-10">
        <router-link to="/" class="inline-flex flex-col items-center gap-2">
          <span class="text-6xl animate-bounce-slow">🍬</span>
          <div class="font-accent text-3xl text-candy-pink neon-pink">Dulcería Mágica</div>
          <div class="font-body text-white/40 text-sm">CDMX by Калашникова</div>
        </router-link>
      </div>

      <!-- Tab switcher -->
      <div class="card-glass mb-6 p-1.5 flex rounded-2xl">
        <button @click="mode='login'" :class="['flex-1 py-2.5 rounded-xl font-display font-bold text-sm transition-all duration-300', mode==='login' ? 'text-white' : 'text-white/40 hover:text-white/70']"
          :style="mode==='login' ? 'background:linear-gradient(135deg,#FF6B9D,#9B59B6)' : ''">
          Iniciar Sesión
        </button>
        <button @click="mode='register'" :class="['flex-1 py-2.5 rounded-xl font-display font-bold text-sm transition-all duration-300', mode==='register' ? 'text-white' : 'text-white/40 hover:text-white/70']"
          :style="mode==='register' ? 'background:linear-gradient(135deg,#FF6B9D,#9B59B6)' : ''">
          Registrarse
        </button>
      </div>

      <!-- Login Form -->
      <div v-if="mode==='login'" class="card-glass space-y-4">
        <h2 class="font-display text-2xl text-white mb-2">¡Bienvenido de vuelta! 👋</h2>
        <div>
          <label class="text-white/60 text-sm font-body mb-1.5 block">Correo electrónico</label>
          <input v-model="loginForm.email" type="email" placeholder="tu@email.com" class="input-candy" />
        </div>
        <div class="relative">
          <label class="text-white/60 text-sm font-body mb-1.5 block">Contraseña</label>
          <input v-model="loginForm.password" :type="showPass?'text':'password'" placeholder="••••••••" class="input-candy pr-12" />
          <button @click="showPass=!showPass" class="absolute right-4 top-9 text-white/40 hover:text-white/80">{{ showPass?'🙈':'👁️' }}</button>
        </div>
        <button @click="handleLogin" :disabled="auth.loading" class="btn-candy w-full mt-2">
          <span v-if="!auth.loading">Entrar a la Dulcería 🍬</span>
          <span v-else class="flex items-center justify-center gap-2"><span class="animate-spin">🍭</span> Entrando...</span>
        </button>
      </div>

      <!-- Register Form -->
      <div v-else class="card-glass space-y-4">
        <h2 class="font-display text-2xl text-white mb-2">Únete a la magia ✨</h2>

        <!-- Role selector -->
        <div>
          <label class="text-white/60 text-sm font-body mb-2 block">¿Cómo quieres entrar?</label>
          <div class="grid grid-cols-2 gap-3">
            <button v-for="r in roles" :key="r.id" @click="regForm.role=r.id"
              :class="['p-3 rounded-2xl border transition-all duration-200 text-center', regForm.role===r.id ? 'border-candy-pink bg-candy-pink/10' : 'border-white/10 hover:border-white/30']">
              <div class="text-2xl mb-1">{{ r.icon }}</div>
              <div class="font-display text-sm text-white">{{ r.name }}</div>
              <div class="text-white/40 text-xs font-body">{{ r.desc }}</div>
            </button>
          </div>
        </div>

        <div>
          <label class="text-white/60 text-sm font-body mb-1.5 block">Nombre completo</label>
          <input v-model="regForm.name" type="text" placeholder="Tu nombre completo" class="input-candy" />
        </div>
        <div>
          <label class="text-white/60 text-sm font-body mb-1.5 block">Correo electrónico</label>
          <input v-model="regForm.email" type="email" placeholder="tu@email.com" class="input-candy" />
        </div>
        <div class="relative">
          <label class="text-white/60 text-sm font-body mb-1.5 block">Contraseña</label>
          <input v-model="regForm.password" :type="showPass?'text':'password'" placeholder="Mínimo 8 caracteres" class="input-candy pr-12" />
          <button @click="showPass=!showPass" class="absolute right-4 top-9 text-white/40 hover:text-white/80">{{ showPass?'🙈':'👁️' }}</button>
        </div>
        <!-- Invite token (buyers) -->
        <div v-if="regForm.role==='buyer'">
          <label class="text-white/60 text-sm font-body mb-1.5 block">Token de invitación <span class="text-candy-pink">*</span></label>
          <input v-model="regForm.inviteToken" type="text" placeholder="Pega tu token de invitación" class="input-candy" />
          <p class="text-white/40 text-xs mt-1">Necesitas una invitación de un vendedor o administrador</p>
        </div>

        <button @click="handleRegister" :disabled="auth.loading" class="btn-candy w-full mt-2">
          <span v-if="!auth.loading">Crear mi Cuenta 🎉</span>
          <span v-else class="flex items-center justify-center gap-2"><span class="animate-spin">🍭</span> Creando...</span>
        </button>
        <p class="text-white/30 text-xs text-center">Al registrarte aceptas nuestros Términos de Servicio y Política de Privacidad</p>
      </div>

      <router-link to="/" class="block text-center mt-6 text-white/40 hover:text-candy-pink transition-colors text-sm font-body">← Volver al inicio</router-link>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const route = useRoute()
const auth = useAuthStore()
const mode = ref(route.query.role === 'vendor' ? 'register' : 'login')
const showPass = ref(false)

const loginForm = ref({ email:'', password:'' })
const regForm = ref({ name:'', email:'', password:'', role: route.query.role || 'buyer', inviteToken: route.query.token || '' })
const roles = [
  { id:'buyer', icon:'🛍️', name:'Comprador', desc:'Quiero comprar dulces' },
  { id:'vendor', icon:'🏪', name:'Vendedor', desc:'Quiero vender' },
]

async function handleLogin() {
  if (!loginForm.value.email || !loginForm.value.password) return
  const result = await auth.login(loginForm.value.email, loginForm.value.password)
  if (result.success) {
    const redirect = route.query.redirect || (auth.isAdmin ? '/admin' : auth.isVendor ? '/vendor' : '/catalog')
    router.push(redirect)
  }
}

async function handleRegister() {
  const { name, email, password, role, inviteToken } = regForm.value
  if (!name || !email || !password) return
  const result = await auth.register(email, password, name, role, inviteToken)
  if (result.success) {
    mode.value = 'login'
  }
}
</script>
