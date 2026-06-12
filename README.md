# 🍬 Dulcería Mágica CDMX — by Калашникова

> Plataforma e-commerce exclusiva con acceso por invitación para dulces artesanales en CDMX.

---

## 🚀 GUÍA DE INSTALACIÓN RÁPIDA

### Prerrequisitos
- Node.js 18+ instalado
- Cuenta en [supabase.com](https://supabase.com) (gratuita)
- Cuenta en [vercel.com](https://vercel.com) (gratuita)

---

## PASO 1 — Configurar Supabase

1. Ve a [supabase.com](https://supabase.com) → **New Project**
2. Dale un nombre: `dulceria-magica` → elige región **South America (São Paulo)**
3. Espera que el proyecto se inicialice (~2 min)
4. Ve a **SQL Editor** → **New Query**
5. Copia y pega **TODO** el contenido de `supabase/migrations/001_schema.sql`
6. Haz clic en **Run** → deberías ver "Success"
7. Ve a **Project Settings → API** y copia:
   - `Project URL` → será tu `VITE_SUPABASE_URL`
   - `anon public` key → será tu `VITE_SUPABASE_ANON_KEY`

### Configurar autenticación en Supabase
- Ve a **Authentication → Settings**
- En **Site URL** pon: `http://localhost:5173` (dev) o tu dominio de Vercel
- En **Redirect URLs** agrega: `http://localhost:5173/**` y `https://tu-dominio.vercel.app/**`
- Habilita **Email confirmations** si quieres verificación de email

---

## PASO 2 — Configurar el proyecto local

```bash
# 1. Entra a la carpeta
cd dulceria-magica

# 2. Instala dependencias
npm install

# 3. Crea tu archivo de variables de entorno
cp .env.example .env

# 4. Edita .env con tus credenciales reales:
#    VITE_SUPABASE_URL=https://xxxxx.supabase.co
#    VITE_SUPABASE_ANON_KEY=eyJhbGc...

# 5. Inicia el servidor de desarrollo
npm run dev
```

Abre [http://localhost:5173](http://localhost:5173) 🎉

---

## PASO 3 — Crear tu primer Admin

1. Regístrate normalmente en la app (cualquier email/contraseña)
2. Ve a **Supabase → Table Editor → profiles**
3. Busca tu registro y cambia:
   - `role` → `admin`
   - `kyc_status` → `approved`
4. O ejecuta en SQL Editor:
   ```sql
   UPDATE public.profiles
   SET role = 'admin', kyc_status = 'approved'
   WHERE email = 'tu@email.com';
   ```
5. Recarga la app → tendrás acceso completo como administrador 👑

---

## PASO 4 — Deploy en Vercel

```bash
# Opción A: desde el CLI
npm install -g vercel
vercel --prod

# Opción B: desde la web
# 1. Sube este proyecto a GitHub
# 2. Entra a vercel.com → Import Project → selecciona el repo
# 3. Agrega las variables de entorno:
#    VITE_SUPABASE_URL
#    VITE_SUPABASE_ANON_KEY
# 4. Deploy → ¡listo!
```

**Importante:** Actualiza la URL del sitio en Supabase Auth Settings con tu dominio de Vercel.

---

## 🔐 FLUJO DE ROLES

```
ADMIN
  └─ Panel completo (/admin)
  └─ Crear invitaciones (buyers y vendors)
  └─ Aprobar KYC
  └─ Gestionar todos los usuarios y productos

VENDOR (requiere suscripción activa)
  └─ Dashboard de tienda (/vendor)
  └─ Publicar/editar/pausar productos
  └─ Generar invitaciones para compradores
  └─ Ver sus pedidos

BUYER (requiere invitación + KYC aprobado)
  └─ Ver catálogo (/catalog)
  └─ Carrito y checkout
  └─ Seguimiento de pedidos
```

### Proceso de registro por roles:

**Comprador:**
1. Recibe link de invitación → `/invite/{token}`
2. Se registra con el token
3. Completa KYC (/kyc) → sube INE + selfie
4. Admin aprueba → acceso al catálogo

**Vendedor:**
1. Se registra en `/auth?role=vendor`
2. Completa KYC
3. Admin aprueba KYC y rol
4. Activa suscripción ($299/mes vía Mercado Pago)
5. Puede publicar productos y generar invitaciones

---

## 💳 Configurar Mercado Pago (opcional para pagos reales)

1. Crea cuenta en [mercadopago.com.mx](https://mercadopago.com.mx)
2. Ve a **Tus integraciones → Credenciales**
3. Copia tu **Public Key** de producción
4. Agrega al `.env`: `VITE_MP_PUBLIC_KEY=APP_USR-...`
5. Para el backend de pagos necesitarás una **Access Token** (secreta) en una Edge Function de Supabase o un servidor propio

---

## 📦 Estructura del proyecto

```
dulceria-magica/
├── src/
│   ├── views/          # Páginas principales
│   │   ├── LandingView.vue      # Página de inicio pública
│   │   ├── AuthView.vue         # Login / Registro
│   │   ├── InviteView.vue       # Validación de token
│   │   ├── KYCView.vue          # Verificación de identidad
│   │   ├── CatalogView.vue      # Tienda (protegida)
│   │   ├── ProductView.vue      # Detalle de producto
│   │   ├── CartView.vue         # Carrito
│   │   ├── CheckoutView.vue     # Pago + envío
│   │   ├── VendorDashboard.vue  # Panel vendedor
│   │   ├── AdminDashboard.vue   # Panel admin
│   │   ├── ProfileView.vue      # Perfil de usuario
│   │   └── NotFound.vue         # 404
│   ├── components/
│   │   ├── Navbar.vue           # Navegación principal
│   │   └── CartDrawer.vue       # Cajón lateral del carrito
│   ├── stores/          # Estado global (Pinia)
│   │   ├── auth.js      # Autenticación y sesión
│   │   ├── cart.js      # Carrito de compras
│   │   ├── products.js  # Productos y catálogo
│   │   └── shipping.js  # Cotización de envíos
│   ├── lib/
│   │   └── supabase.js  # Cliente Supabase
│   └── router/
│       └── index.js     # Rutas y guards
├── supabase/
│   └── migrations/001_schema.sql  # Schema completo de BD
├── .env.example         # Variables de entorno (plantilla)
├── vercel.json          # Configuración Vercel (SPA routing)
├── vite.config.js
├── tailwind.config.js
└── package.json
```

---

## ⚠️ PENDIENTES PARA PRODUCCIÓN

| Módulo | Estado | Qué falta |
|--------|--------|-----------|
| KYC real | UI completa ✓ | Integrar API: Metamap, Truora o Mati |
| Mercado Pago pagos | UI completa ✓ | Crear Edge Function con Access Token |
| Envíos reales | Simulado ✓ | Contratar API: Estafeta, FedEx, iVoy |
| Google Maps | Selector CP ✓ | Agregar VITE_GOOGLE_MAPS_KEY |
| Emails transaccionales | — | Configurar Resend en Supabase Auth |
| Notificaciones push | — | Supabase Realtime o OneSignal |
| Storage/imágenes | — | Crear buckets en Supabase Storage |

---

## 🛠️ Comandos útiles

```bash
npm run dev        # Servidor de desarrollo
npm run build      # Build de producción
npm run preview    # Preview del build
```

---

*Dulcería Mágica CDMX · by Калашникова · 2025*
