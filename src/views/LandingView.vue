<template>
  <div class="min-h-screen overflow-x-hidden" style="background:linear-gradient(135deg,#0D0518 0%,#1A0A2E 50%,#0D0518 100%)">

    <!-- HERO -->
    <section class="relative min-h-screen flex flex-col items-center justify-center text-center px-4 overflow-hidden">
      <!-- Decorative blobs -->
      <div class="absolute top-20 left-10 w-64 h-64 rounded-full opacity-20 animate-pulse" style="background:radial-gradient(circle,#FF6B9D,transparent);filter:blur(40px)"></div>
      <div class="absolute bottom-20 right-10 w-96 h-96 rounded-full opacity-15 animate-pulse" style="background:radial-gradient(circle,#9B59B6,transparent);filter:blur(60px);animation-delay:1s"></div>
      <div class="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] rounded-full opacity-10" style="background:radial-gradient(circle,#FFD93D,transparent);filter:blur(80px)"></div>

      <div class="relative z-10 max-w-5xl mx-auto">
        <!-- Badge -->
        <div class="inline-flex items-center gap-2 px-5 py-2 rounded-full mb-8 text-sm font-body font-semibold" style="background:rgba(255,107,157,0.15);border:1px solid rgba(255,107,157,0.4);">
          <span class="w-2 h-2 rounded-full bg-candy-pink animate-pulse"></span>
          <span class="text-candy-pink">Envíos a toda la CDMX 🚀</span>
        </div>

        <!-- Title -->
        <h1 class="font-accent text-7xl sm:text-8xl md:text-9xl leading-none mb-4" style="text-shadow:0 0 60px rgba(255,107,157,0.5)">
          <span class="text-gradient-hot">Dulcería</span>
        </h1>
        <h1 class="font-accent text-6xl sm:text-7xl md:text-8xl leading-none mb-2 text-candy-yellow neon-yellow">
          Mágica ✨
        </h1>
        <p class="font-body text-white/60 text-lg mb-2">CDMX by <span class="text-candy-purple font-bold">Калашникова</span></p>

        <!-- Subtitle -->
        <p class="font-body text-xl md:text-2xl text-white/80 max-w-2xl mx-auto mb-10 leading-relaxed">
          La dulcería artesanal más exclusiva de la Ciudad de México. <br>
          <span class="text-candy-pink font-bold">Acceso por invitación.</span> Calidad sin límites. 🍬
        </p>

        <!-- CTA Buttons -->
        <div class="flex flex-wrap gap-4 justify-center mb-16">
          <router-link to="/auth" class="btn-candy text-xl px-10 py-4">
            Entrar a la Dulcería 🚪
          </router-link>
          <a href="#how-it-works" class="btn-secondary text-xl px-10 py-4">
            ¿Cómo funciona?
          </a>
        </div>

        <!-- Floating candy emojis -->
        <div class="flex justify-center gap-6 text-5xl">
          <span v-for="(e, i) in featuredEmojis" :key="i" class="animate-float cursor-default select-none" :style="`animation-delay:${i*0.3}s`">{{ e }}</span>
        </div>
      </div>

      <!-- Scroll indicator -->
      <div class="absolute bottom-8 left-1/2 -translate-x-1/2 flex flex-col items-center gap-2 animate-bounce">
        <span class="text-white/30 text-xs font-body">Descubre más</span>
        <div class="w-px h-8 bg-gradient-to-b from-candy-pink to-transparent"></div>
      </div>
    </section>

    <!-- FEATURES -->
    <section id="how-it-works" class="py-24 px-4">
      <div class="max-w-6xl mx-auto">
        <div class="text-center mb-16">
          <h2 class="font-display text-5xl text-white mb-4">¿Por qué <span class="text-gradient">elegirnos?</span></h2>
          <p class="text-white/60 font-body text-lg max-w-xl mx-auto">Una experiencia dulce, segura y exclusiva diseñada para ti</p>
        </div>
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div v-for="f in features" :key="f.title" class="card-glass text-center group">
            <div class="text-5xl mb-4 group-hover:animate-bounce">{{ f.icon }}</div>
            <h3 class="font-display text-xl text-white mb-2">{{ f.title }}</h3>
            <p class="text-white/60 font-body text-sm leading-relaxed">{{ f.desc }}</p>
          </div>
        </div>
      </div>
    </section>

    <!-- PRODUCT SHOWCASE -->
    <section class="py-24 px-4 relative overflow-hidden">
      <div class="absolute inset-0 candy-stripe opacity-30"></div>
      <div class="max-w-6xl mx-auto relative z-10">
        <div class="text-center mb-16">
          <h2 class="font-display text-5xl text-white mb-4">Nuestros <span class="text-candy-yellow">Dulces ⭐</span></h2>
          <p class="text-white/60 font-body">Artesanales, únicos, irresistibles</p>
        </div>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
          <div v-for="cat in candyCategories" :key="cat.name"
            class="card-glass text-center p-8 product-card cursor-pointer"
            @click="router.push('/auth')">
            <div class="text-5xl mb-3">{{ cat.icon }}</div>
            <div class="font-display text-white text-lg">{{ cat.name }}</div>
            <div class="text-white/50 text-sm font-body mt-1">{{ cat.count }}+ variedades</div>
          </div>
        </div>
      </div>
    </section>

    <!-- HOW IT WORKS -->
    <section class="py-24 px-4">
      <div class="max-w-5xl mx-auto">
        <div class="text-center mb-16">
          <h2 class="font-display text-5xl text-white mb-4">Así de <span class="text-gradient-hot">fácil 🎯</span></h2>
        </div>
        <div class="grid grid-cols-1 md:grid-cols-4 gap-6">
          <div v-for="(step, i) in steps" :key="i" class="text-center relative">
            <div class="w-16 h-16 rounded-full flex items-center justify-center text-2xl mx-auto mb-4 font-display font-bold" style="background:linear-gradient(135deg,#FF6B9D,#9B59B6)">{{ i+1 }}</div>
            <div class="text-3xl mb-2">{{ step.icon }}</div>
            <h4 class="font-display text-white text-lg mb-2">{{ step.title }}</h4>
            <p class="text-white/50 font-body text-sm">{{ step.desc }}</p>
            <div v-if="i < 3" class="hidden md:block absolute top-8 left-full w-full h-px bg-gradient-to-r from-candy-pink to-transparent opacity-30"></div>
          </div>
        </div>
      </div>
    </section>

    <!-- VENDOR CTA -->
    <section class="py-24 px-4">
      <div class="max-w-4xl mx-auto">
        <div class="rounded-3xl p-12 text-center relative overflow-hidden" style="background:linear-gradient(135deg,rgba(255,107,157,0.2),rgba(155,89,182,0.2));border:1px solid rgba(255,107,157,0.3);">
          <div class="absolute inset-0 opacity-20" style="background:url('data:image/svg+xml,<svg width=&quot;60&quot; height=&quot;60&quot; xmlns=&quot;http://www.w3.org/2000/svg&quot;><text y=&quot;45&quot; font-size=&quot;40&quot;>🍬</text></svg>') repeat"></div>
          <div class="relative z-10">
            <h2 class="font-display text-4xl text-white mb-4">¿Vendes dulces artesanales? 🏪</h2>
            <p class="text-white/70 font-body text-lg mb-8 max-w-xl mx-auto">Únete como vendedor y llega a miles de clientes en CDMX. Suscripción mensual accesible.</p>
            <router-link to="/auth?role=vendor" class="btn-candy text-xl px-12 py-4">Quiero ser Vendedor 🚀</router-link>
          </div>
        </div>
      </div>
    </section>

    <!-- FOOTER -->
    <footer class="py-12 px-4 border-t border-white/10">
      <div class="max-w-6xl mx-auto text-center">
        <div class="font-accent text-3xl text-candy-pink neon-pink mb-2">Dulcería Mágica CDMX</div>
        <p class="text-white/40 font-body text-sm mb-4">by Калашникова · Todos los derechos reservados {{ new Date().getFullYear() }}</p>
        <div class="flex justify-center gap-6 text-2xl">
          <span class="cursor-pointer hover:scale-125 transition-transform animate-float" style="animation-delay:0s">🍬</span>
          <span class="cursor-pointer hover:scale-125 transition-transform animate-float" style="animation-delay:0.5s">🍭</span>
          <span class="cursor-pointer hover:scale-125 transition-transform animate-float" style="animation-delay:1s">🍫</span>
          <span class="cursor-pointer hover:scale-125 transition-transform animate-float" style="animation-delay:1.5s">🧁</span>
        </div>
      </div>
    </footer>
  </div>
</template>

<script setup>
import { useRouter } from 'vue-router'
const router = useRouter()
const featuredEmojis = ['🍬','🍭','🍫','🧁','🍡','🍩']
const features = [
  { icon:'🔐', title:'Acceso Exclusivo', desc:'Solo puedes entrar con invitación de un vendedor o administrador. Máxima seguridad y exclusividad.' },
  { icon:'🍬', title:'Dulces Artesanales', desc:'Productos únicos, elaborados con amor por vendedores verificados en Ciudad de México.' },
  { icon:'🚚', title:'Entrega a Domicilio', desc:'Cotiza y recibe tus dulces con múltiples opciones de paquetería y seguimiento en tiempo real.' },
  { icon:'✅', title:'Vendedores Verificados', desc:'Cada vendedor pasa por verificación de identidad y suscripción activa para garantizar calidad.' },
  { icon:'💳', title:'Pago Seguro', desc:'Mercado Pago, tarjetas y más métodos. Transacciones protegidas y cifradas.' },
  { icon:'📍', title:'CDMX y Área Metropolitana', desc:'Cubrimos toda la Ciudad de México y municipios del Estado de México cercanos.' },
]
const candyCategories = [
  { icon:'🍬', name:'Gomitas', count:30 },
  { icon:'🍫', name:'Chocolates', count:25 },
  { icon:'🍭', name:'Paletas', count:40 },
  { icon:'🧁', name:'Cupcakes', count:20 },
  { icon:'🍡', name:'Mochis', count:15 },
  { icon:'🍩', name:'Donas', count:18 },
  { icon:'🍪', name:'Galletas', count:35 },
  { icon:'🎂', name:'Pasteles', count:12 },
]
const steps = [
  { icon:'💌', title:'Obtén tu invitación', desc:'Pide a un vendedor o admin que te envíe un token de acceso' },
  { icon:'📝', title:'Crea tu cuenta', desc:'Regístrate con tu invitación y completa tu perfil' },
  { icon:'🪪', title:'Verifica tu identidad', desc:'Sube tu INE para activar tu cuenta y acceder al catálogo' },
  { icon:'🛍️', title:'¡A comprar!', desc:'Explora, agrega al carrito y recibe en tu domicilio' },
]
</script>
