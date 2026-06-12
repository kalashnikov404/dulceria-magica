import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { supabase } from '@/lib/supabase'

export const useProductsStore = defineStore('products', () => {
  const products = ref([])
  const categories = ref([])
  const loading = ref(false)
  const selectedCategory = ref('all')
  const searchQuery = ref('')

  const filtered = computed(() => {
    let list = products.value
    if (selectedCategory.value !== 'all') {
      list = list.filter(p => p.category === selectedCategory.value)
    }
    if (searchQuery.value) {
      const q = searchQuery.value.toLowerCase()
      list = list.filter(p => p.name.toLowerCase().includes(q) || p.description?.toLowerCase().includes(q))
    }
    return list
  })

  async function fetchProducts() {
    loading.value = true
    const { data, error } = await supabase
      .from('products')
      .select('*, profiles(full_name, avatar_url)')
      .eq('is_active', true)
      .order('created_at', { ascending: false })
    if (!error) products.value = data || []
    loading.value = false
  }

  async function fetchCategories() {
    const { data } = await supabase.from('categories').select('*').order('name')
    categories.value = data || []
  }

  async function fetchVendorProducts(vendorId) {
    const { data } = await supabase
      .from('products')
      .select('*')
      .eq('vendor_id', vendorId)
      .order('created_at', { ascending: false })
    return data || []
  }

  async function saveProduct(product) {
    if (product.id) {
      return supabase.from('products').update(product).eq('id', product.id)
    }
    return supabase.from('products').insert(product)
  }

  async function deleteProduct(id) {
    return supabase.from('products').delete().eq('id', id)
  }

  return { products, categories, loading, selectedCategory, searchQuery, filtered, fetchProducts, fetchCategories, fetchVendorProducts, saveProduct, deleteProduct }
})
