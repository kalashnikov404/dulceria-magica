import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { supabase, signIn, signUp, signOut, getUser } from '@/lib/supabase'
import { useToast } from 'vue-toastification'

export const useAuthStore = defineStore('auth', () => {
  const user = ref(null)
  const profile = ref(null)
  const loading = ref(false)
  const toast = useToast()

  const isAdmin = computed(() => profile.value?.role === 'admin')
  const isVendor = computed(() => profile.value?.role === 'vendor')
  const isBuyer = computed(() => profile.value?.role === 'buyer')
  const isLoggedIn = computed(() => !!user.value)
  const hasAccess = computed(() => profile.value?.kyc_status === 'approved' || profile.value?.role === 'admin')

  async function initialize() {
    const { data: { session } } = await supabase.auth.getSession()
    if (session?.user) {
      user.value = session.user
      await fetchProfile()
    }
    supabase.auth.onAuthStateChange(async (event, session) => {
      if (event === 'SIGNED_IN' && session) {
        user.value = session.user
        await fetchProfile()
      } else if (event === 'SIGNED_OUT') {
        user.value = null
        profile.value = null
      }
    })
  }

  async function fetchProfile() {
    if (!user.value) return
    const { data } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', user.value.id)
      .single()
    profile.value = data
  }

  async function login(email, password) {
    loading.value = true
    try {
      const { data, error } = await signIn(email, password)
      if (error) throw error
      user.value = data.user
      await fetchProfile()
      toast.success('¡Bienvenido de vuelta! 🍬')
      return { success: true }
    } catch (err) {
      toast.error('Credenciales incorrectas')
      return { success: false, error: err.message }
    } finally {
      loading.value = false
    }
  }

  async function register(email, password, name, role = 'buyer', inviteToken = null) {
    loading.value = true
    try {
      // Validate invite token for buyers
      if (role === 'buyer' && inviteToken) {
        const { data: inv, error: invErr } = await supabase
          .from('invitations')
          .select('*')
          .eq('token', inviteToken)
          .eq('used', false)
          .gte('expires_at', new Date().toISOString())
          .single()
        if (invErr || !inv) throw new Error('Token de invitación inválido o expirado')
      }

      const { data, error } = await signUp(email, password, { full_name: name, role })
      if (error) throw error

      // Mark invite as used
      if (inviteToken) {
        await supabase.from('invitations').update({ used: true, used_by: data.user.id }).eq('token', inviteToken)
      }

      toast.success('¡Cuenta creada! Revisa tu email para confirmar 🎉')
      return { success: true }
    } catch (err) {
      toast.error(err.message)
      return { success: false, error: err.message }
    } finally {
      loading.value = false
    }
  }

  async function logout() {
    await signOut()
    user.value = null
    profile.value = null
    toast.info('Sesión cerrada 👋')
  }

  return { user, profile, loading, isAdmin, isVendor, isBuyer, isLoggedIn, hasAccess, initialize, login, register, logout, fetchProfile }
})
