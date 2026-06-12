import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { useToast } from 'vue-toastification'

export const useCartStore = defineStore('cart', () => {
  const items = ref([])
  const isOpen = ref(false)
  const toast = useToast()

  const total = computed(() =>
    items.value.reduce((sum, item) => sum + item.price * item.qty, 0)
  )
  const count = computed(() =>
    items.value.reduce((sum, item) => sum + item.qty, 0)
  )

  function addItem(product) {
    const existing = items.value.find(i => i.id === product.id)
    if (existing) {
      if (existing.qty >= product.stock) {
        toast.warning('No hay más stock disponible')
        return
      }
      existing.qty++
    } else {
      items.value.push({ ...product, qty: 1 })
    }
    toast.success(`🍬 ${product.name} agregado al carrito`)
    isOpen.value = true
  }

  function removeItem(id) {
    items.value = items.value.filter(i => i.id !== id)
  }

  function updateQty(id, qty) {
    const item = items.value.find(i => i.id === id)
    if (item) {
      if (qty <= 0) removeItem(id)
      else item.qty = qty
    }
  }

  function clearCart() {
    items.value = []
  }

  return { items, isOpen, total, count, addItem, removeItem, updateQty, clearCart }
})
