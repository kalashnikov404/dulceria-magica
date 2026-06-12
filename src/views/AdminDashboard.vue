<template>
  <div class="min-h-screen px-4 py-8 max-w-7xl mx-auto">
    <div class="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-10">
      <div>
        <h1 class="font-display text-4xl text-white mb-1">Panel Admin <span class="text-candy-yellow">👑</span></h1>
        <p class="text-white/50 font-body">Control total de la Dulcería Mágica</p>
      </div>
      <div class="flex gap-3">
        <button @click="showInviteModal=true" class="btn-candy px-5 py-2.5 text-sm">💌 Crear Invitación</button>
      </div>
    </div>

    <!-- Stats -->
    <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-10">
      <div v-for="stat in adminStats" :key="stat.label" class="card-glass text-center">
        <div class="text-3xl mb-2">{{ stat.icon }}</div>
        <div class="font-display text-3xl text-white">{{ stat.value }}</div>
        <div class="text-white/50 font-body text-sm">{{ stat.label }}</div>
      </div>
    </div>

    <!-- Tabs -->
    <div class="flex gap-2 mb-6 overflow-x-auto pb-1">
      <button v-for="tab in tabs" :key="tab.id" @click="activeTab=tab.id"
        :class="['px-5 py-2.5 rounded-xl font-display text-sm font-bold transition-all whitespace-nowrap', activeTab===tab.id ? 'text-white' : 'text-white/50 hover:text-white bg-white/5']"
        :style="activeTab===tab.id ? 'background:linear-gradient(135deg,#FF6B9D,#9B59B6)' : ''">
        {{ tab.icon }} {{ tab.label }}
      </button>
    </div>

    <!-- Users Tab -->
    <div v-if="activeTab==='users'" class="card-glass">
      <div class="flex items-center justify-between mb-6">
        <h2 class="font-display text-2xl text-white">Usuarios registrados</h2>
        <input v-model="userSearch" placeholder="Buscar usuario..." class="input-candy w-56" />
      </div>
      <div v-if="loadingUsers" class="space-y-3">
        <div v-for="i in 5" :key="i" class="h-16 rounded-2xl shimmer"></div>
      </div>
      <div v-else class="overflow-x-auto">
        <table class="w-full">
          <thead>
            <tr class="text-white/40 font-body text-sm border-b border-white/10">
              <th class="text-left py-3 px-4">Usuario</th>
              <th class="text-left py-3 px-4">Rol</th>
              <th class="text-left py-3 px-4">KYC</th>
              <th class="text-left py-3 px-4">Suscripción</th>
              <th class="text-left py-3 px-4">Registro</th>
              <th class="text-right py-3 px-4">Acciones</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="u in filteredUsers" :key="u.id" class="border-b border-white/5 hover:bg-white/3 transition-colors">
              <td class="py-4 px-4">
                <div class="flex items-center gap-3">
                  <div class="w-9 h-9 rounded-full flex items-center justify-center font-bold text-sm text-white" style="background:linear-gradient(135deg,#FF6B9D,#9B59B6)">
                    {{ (u.full_name||u.email||'?')[0].toUpperCase() }}
                  </div>
                  <div>
                    <div class="font-body font-bold text-white text-sm">{{ u.full_name || '—' }}</div>
                    <div class="text-white/40 text-xs">{{ u.email }}</div>
                  </div>
                </div>
              </td>
              <td class="py-4 px-4"><span :class="`badge-role-${u.role}`">{{ u.role }}</span></td>
              <td class="py-4 px-4">
                <span class="px-2 py-0.5 rounded-full text-xs font-bold"
                  :style="u.kyc_status==='approved' ? 'background:rgba(78,205,196,0.2);color:#4ECDC4' : u.kyc_status==='pending' ? 'background:rgba(255,217,61,0.2);color:#FFD93D' : 'background:rgba(255,107,107,0.2);color:#FF6B6B'">
                  {{ u.kyc_status || 'sin verificar' }}
                </span>
              </td>
              <td class="py-4 px-4">
                <span class="px-2 py-0.5 rounded-full text-xs font-bold" :style="u.subscription_active ? 'background:rgba(78,205,196,0.2);color:#4ECDC4' : 'background:rgba(255,255,255,0.1);color:rgba(255,255,255,0.4)'">
                  {{ u.subscription_active ? '✓ Activa' : 'Inactiva' }}
                </span>
              </td>
              <td class="py-4 px-4 text-white/40 font-body text-xs">{{ formatDate(u.created_at) }}</td>
              <td class="py-4 px-4 text-right">
                <div class="flex items-center justify-end gap-2">
                  <button @click="approveKYC(u)" v-if="u.kyc_status==='pending'" class="text-xs px-3 py-1 rounded-full font-bold text-candy-mint hover:bg-candy-mint/20 transition-colors border border-candy-mint/30">✓ Aprobar KYC</button>
                  <select @change="e => changeRole(u, e.target.value)" class="text-xs bg-white/10 text-white rounded-lg px-2 py-1 outline-none cursor-pointer">
                    <option value="">Cambiar rol...</option>
                    <option value="admin">Admin</option>
                    <option value="vendor">Vendor</option>
                    <option value="buyer">Buyer</option>
                  </select>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Products Tab -->
    <div v-else-if="activeTab==='products'" class="card-glass">
      <h2 class="font-display text-2xl text-white mb-6">Todos los Productos</h2>
      <p class="text-white/50 font-body">Gestión global de productos del marketplace</p>
    </div>

    <!-- KYC Tab -->
    <div v-else-if="activeTab==='kyc'" class="card-glass">
      <h2 class="font-display text-2xl text-white mb-6">Solicitudes KYC Pendientes</h2>
      <div class="text-center py-10">
        <div class="text-4xl mb-3">🪪</div>
        <p class="text-white/40 font-body">No hay solicitudes pendientes</p>
      </div>
    </div>

    <!-- Invitations Tab -->
    <div v-else-if="activeTab==='invitations'" class="card-glass">
      <h2 class="font-display text-2xl text-white mb-6">Invitaciones generadas</h2>
      <div v-if="invitations.length === 0" class="text-center py-10">
        <div class="text-4xl mb-3">💌</div>
        <p class="text-white/40 font-body">No hay invitaciones generadas</p>
      </div>
      <div v-else class="space-y-3">
        <div v-for="inv in invitations" :key="inv.id" class="flex items-center gap-4 p-4 rounded-2xl" style="background:rgba(255,255,255,0.03);border:1px solid rgba(255,255,255,0.08)">
          <div class="flex-1">
            <div class="font-body text-sm text-white/70">{{ inv.token.substring(0,20) }}...</div>
            <div class="text-xs text-white/30">Expira: {{ formatDate(inv.expires_at) }}</div>
          </div>
          <span class="px-2 py-0.5 rounded-full text-xs font-bold" :style="inv.used ? 'background:rgba(78,205,196,0.2);color:#4ECDC4' : 'background:rgba(255,217,61,0.2);color:#FFD93D'">{{ inv.used ? 'Usado' : 'Activo' }}</span>
        </div>
      </div>
    </div>

    <!-- Invite Modal -->
    <teleport to="body">
      <div v-if="showInviteModal" class="fixed inset-0 z-50 flex items-center justify-center px-4 modal-backdrop" @click.self="showInviteModal=false">
        <div class="card-glass w-full max-w-md">
          <h2 class="font-display text-2xl text-white mb-5">💌 Nueva Invitación Admin</h2>
          <div class="space-y-4 mb-5">
            <div>
              <label class="text-white/60 text-sm font-body mb-1.5 block">Tipo de invitación</label>
              <select v-model="inviteRole" class="input-candy">
                <option value="buyer">Comprador</option>
                <option value="vendor">Vendedor</option>
              </select>
            </div>
            <div>
              <label class="text-white/60 text-sm font-body mb-1.5 block">Email (opcional)</label>
              <input v-model="inviteEmail" type="email" placeholder="invitado@email.com" class="input-candy" />
            </div>
          </div>
          <button @click="generateAdminInvite" :disabled="generatingInvite" class="btn-candy w-full mb-3">Generar Token 🎲</button>
          <div v-if="generatedLink" class="p-4 rounded-2xl mb-3" style="background:rgba(78,205,196,0.1);border:1px solid rgba(78,205,196,0.3)">
            <p class="text-candy-mint text-xs mb-1 font-body">Link generado:</p>
            <p class="text-white font-body text-sm break-all">{{ generatedLink }}</p>
            <button @click="copyLink" class="mt-2 text-candy-pink text-sm font-bold">{{ copiedLink ? '✓ Copiado!' : '📋 Copiar' }}</button>
          </div>
          <button @click="showInviteModal=false; generatedLink=''" class="btn-secondary w-full">Cerrar</button>
        </div>
      </div>
    </teleport>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { supabase } from '@/lib/supabase'
import { useAuthStore } from '@/stores/auth'
import { useToast } from 'vue-toastification'

const auth = useAuthStore()
const toast = useToast()
const activeTab = ref('users')
const userSearch = ref('')
const users = ref([])
const loadingUsers = ref(false)
const invitations = ref([])
const showInviteModal = ref(false)
const inviteEmail = ref('')
const inviteRole = ref('buyer')
const generatedLink = ref('')
const generatingInvite = ref(false)
const copiedLink = ref(false)

const tabs = [
  { id:'users', icon:'👤', label:'Usuarios' },
  { id:'products', icon:'🍬', label:'Productos' },
  { id:'kyc', icon:'🪪', label:'KYC' },
  { id:'invitations', icon:'💌', label:'Invitaciones' },
]

const adminStats = ref([
  { icon:'👤', label:'Usuarios totales', value:'0' },
  { icon:'🏪', label:'Vendedores', value:'0' },
  { icon:'🍬', label:'Productos', value:'0' },
  { icon:'📦', label:'Pedidos', value:'0' },
])

const filteredUsers = computed(() => {
  if (!userSearch.value) return users.value
  const q = userSearch.value.toLowerCase()
  return users.value.filter(u => u.full_name?.toLowerCase().includes(q) || u.email?.toLowerCase().includes(q))
})

function formatDate(d) { return d ? new Date(d).toLocaleDateString('es-MX') : '—' }

async function loadData() {
  loadingUsers.value = true
  const { data: u } = await supabase.from('profiles').select('*').order('created_at', { ascending: false })
  users.value = u || []
  adminStats.value[0].value = users.value.length.toString()
  adminStats.value[1].value = users.value.filter(u=>u.role==='vendor').length.toString()
  const { data: inv } = await supabase.from('invitations').select('*').order('created_at', { ascending: false }).limit(20)
  invitations.value = inv || []
  loadingUsers.value = false
}

async function approveKYC(u) {
  await supabase.from('profiles').update({ kyc_status: 'approved' }).eq('id', u.id)
  await supabase.from('kyc_requests').update({ status: 'approved' }).eq('user_id', u.id)
  u.kyc_status = 'approved'
  toast.success(`KYC aprobado para ${u.full_name}`)
}

async function changeRole(u, role) {
  if (!role) return
  await supabase.from('profiles').update({ role }).eq('id', u.id)
  u.role = role
  toast.success(`Rol actualizado: ${u.full_name} → ${role}`)
}

async function generateAdminInvite() {
  generatingInvite.value = true
  const token = crypto.randomUUID()
  const expiresAt = new Date(Date.now() + 7*24*60*60*1000).toISOString()
  await supabase.from('invitations').insert({ token, created_by: auth.user?.id, invited_email: inviteEmail.value||null, expires_at: expiresAt, used: false, role_for: inviteRole.value })
  generatedLink.value = `${window.location.origin}/invite/${token}`
  generatingInvite.value = false
  await loadData()
}

async function copyLink() {
  await navigator.clipboard.writeText(generatedLink.value)
  copiedLink.value = true
  setTimeout(()=>copiedLink.value=false, 2000)
}

onMounted(loadData)
</script>
