import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useShippingStore = defineStore('shipping', () => {
  const address = ref(null)
  const method = ref(null)
  const quote = ref(null)
  const loading = ref(false)

  const carriers = [
    { id: 'estafeta', name: 'Estafeta', logo: '📦', baseRate: 89, time: '1-2 días' },
    { id: 'fedex', name: 'FedEx', logo: '🚀', baseRate: 120, time: '1 día' },
    { id: 'dhl', name: 'DHL', logo: '✈️', baseRate: 145, time: 'Express' },
    { id: 'sendex', name: 'Sendex', logo: '🛵', baseRate: 65, time: '3-5 días' },
    { id: 'ivoy', name: 'iVoy', logo: '⚡', baseRate: 75, time: 'Mismo día CDMX' },
  ]

  // Simple rate calculator (replace with real carrier APIs)
  async function calculateShipping(destinationCp, weightKg = 1) {
    loading.value = true
    await new Promise(r => setTimeout(r, 1200)) // Simulate API call
    
    const isCDMX = destinationCp?.startsWith('0') || destinationCp?.startsWith('1')
    const baseMultiplier = isCDMX ? 1 : 1.5
    
    quote.value = carriers.map(c => ({
      ...c,
      price: Math.round(c.baseRate * baseMultiplier * weightKg),
      available: true,
    }))
    loading.value = false
    return quote.value
  }

  function setAddress(addr) { address.value = addr }
  function setMethod(m) { method.value = m }

  return { address, method, quote, loading, carriers, calculateShipping, setAddress, setMethod }
})
