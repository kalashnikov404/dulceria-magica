import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const routes = [
  { path: '/', name: 'Landing', component: () => import('@/views/LandingView.vue') },
  { path: '/auth', name: 'Auth', component: () => import('@/views/AuthView.vue') },
  { path: '/invite/:token', name: 'Invite', component: () => import('@/views/InviteView.vue') },
  {
    path: '/catalog',
    name: 'Catalog',
    component: () => import('@/views/CatalogView.vue'),
    meta: { requiresAuth: true, requiresAccess: true }
  },
  {
    path: '/product/:id',
    name: 'Product',
    component: () => import('@/views/ProductView.vue'),
    meta: { requiresAuth: true, requiresAccess: true }
  },
  {
    path: '/cart',
    name: 'Cart',
    component: () => import('@/views/CartView.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/checkout',
    name: 'Checkout',
    component: () => import('@/views/CheckoutView.vue'),
    meta: { requiresAuth: true, requiresAccess: true }
  },
  {
    path: '/kyc',
    name: 'KYC',
    component: () => import('@/views/KYCView.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/vendor',
    name: 'Vendor',
    component: () => import('@/views/VendorDashboard.vue'),
    meta: { requiresAuth: true, requiresRole: 'vendor' }
  },
  {
    path: '/admin',
    name: 'Admin',
    component: () => import('@/views/AdminDashboard.vue'),
    meta: { requiresAuth: true, requiresRole: 'admin' }
  },
  {
    path: '/profile',
    name: 'Profile',
    component: () => import('@/views/ProfileView.vue'),
    meta: { requiresAuth: true }
  },
  { path: '/:pathMatch(.*)*', name: 'NotFound', component: () => import('@/views/NotFound.vue') }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior: () => ({ top: 0, behavior: 'smooth' })
})

router.beforeEach(async (to) => {
  const auth = useAuthStore()
  if (!auth.isLoggedIn && !auth.profile) await auth.initialize()

  if (to.meta.requiresAuth && !auth.isLoggedIn) {
    return { name: 'Auth', query: { redirect: to.fullPath } }
  }
  if (to.meta.requiresAccess && auth.isLoggedIn && !auth.hasAccess && !auth.isAdmin) {
    return { name: 'KYC' }
  }
  if (to.meta.requiresRole) {
    const role = to.meta.requiresRole
    if (role === 'admin' && !auth.isAdmin) return { name: 'Catalog' }
    if (role === 'vendor' && !auth.isVendor && !auth.isAdmin) return { name: 'Catalog' }
  }
})

export default router
