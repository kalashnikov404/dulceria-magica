-- =====================================================
-- DULCERÍA MÁGICA CDMX — Supabase Schema
-- Run this in: Supabase Dashboard → SQL Editor
-- =====================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ─────────────────────────────────────────────
-- PROFILES (extends auth.users)
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.profiles (
  id              UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email           TEXT,
  full_name       TEXT,
  role            TEXT NOT NULL DEFAULT 'buyer' CHECK (role IN ('admin', 'vendor', 'buyer')),
  phone           TEXT,
  street          TEXT,
  neighborhood    TEXT,
  municipality    TEXT,
  cp              TEXT,
  city            TEXT DEFAULT 'Ciudad de México',
  avatar_url      TEXT,
  kyc_status      TEXT DEFAULT 'pending' CHECK (kyc_status IN ('pending', 'approved', 'rejected', 'not_submitted')),
  subscription_active BOOLEAN DEFAULT FALSE,
  subscription_expires_at TIMESTAMPTZ,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
    COALESCE(NEW.raw_user_meta_data->>'role', 'buyer')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ─────────────────────────────────────────────
-- INVITATIONS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.invitations (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  token       TEXT UNIQUE NOT NULL,
  created_by  UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  invited_email TEXT,
  role_for    TEXT DEFAULT 'buyer',
  used        BOOLEAN DEFAULT FALSE,
  used_by     UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  expires_at  TIMESTAMPTZ NOT NULL,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ─────────────────────────────────────────────
-- KYC REQUESTS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.kyc_requests (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id       UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  status        TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  ine_front_url TEXT,
  ine_back_url  TEXT,
  selfie_url    TEXT,
  extra_data    JSONB,
  reviewer_id   UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  reviewer_notes TEXT,
  submitted_at  TIMESTAMPTZ DEFAULT NOW(),
  reviewed_at   TIMESTAMPTZ
);

-- ─────────────────────────────────────────────
-- CATEGORIES
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.categories (
  id    UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name  TEXT UNIQUE NOT NULL,
  icon  TEXT,
  slug  TEXT UNIQUE NOT NULL
);

INSERT INTO public.categories (name, icon, slug) VALUES
  ('Gomitas', '🍬', 'gomitas'),
  ('Chocolates', '🍫', 'chocolates'),
  ('Paletas', '🍭', 'paletas'),
  ('Cupcakes', '🧁', 'cupcakes'),
  ('Mochis', '🍡', 'mochis'),
  ('Galletas', '🍪', 'galletas'),
  ('Pasteles', '🎂', 'pasteles'),
  ('Otro', '🍮', 'otro')
ON CONFLICT (slug) DO NOTHING;

-- ─────────────────────────────────────────────
-- PRODUCTS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.products (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  vendor_id   UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  name        TEXT NOT NULL,
  description TEXT,
  price       NUMERIC(10,2) NOT NULL CHECK (price >= 0),
  stock       INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  weight_g    INTEGER DEFAULT 0,
  emoji       TEXT DEFAULT '🍬',
  category    TEXT,
  images      TEXT[],
  is_active   BOOLEAN DEFAULT TRUE,
  is_featured BOOLEAN DEFAULT FALSE,
  rating      NUMERIC(2,1) DEFAULT 4.5,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ─────────────────────────────────────────────
-- ORDERS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.orders (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  buyer_id        UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  items           JSONB NOT NULL,
  shipping_address JSONB,
  carrier         JSONB,
  payment_method  TEXT,
  subtotal        NUMERIC(10,2),
  shipping_cost   NUMERIC(10,2) DEFAULT 0,
  total           NUMERIC(10,2),
  status          TEXT DEFAULT 'pending_payment' CHECK (status IN (
    'pending_payment','paid','preparing','shipped','delivered','cancelled','refunded'
  )),
  tracking_number TEXT,
  mp_preference_id TEXT,
  mp_payment_id   TEXT,
  notes           TEXT,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ─────────────────────────────────────────────
-- ROW LEVEL SECURITY
-- ─────────────────────────────────────────────
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invitations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.kyc_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

-- Profiles: users see own, admins see all
CREATE POLICY "Users can view own profile" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Admins can view all profiles" ON public.profiles FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
);
CREATE POLICY "Admins can update all profiles" ON public.profiles FOR UPDATE USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
);

-- Products: public read (approved users), vendors manage own
CREATE POLICY "Approved users can view active products" ON public.products FOR SELECT USING (
  is_active = TRUE AND EXISTS (
    SELECT 1 FROM public.profiles WHERE id = auth.uid() AND kyc_status = 'approved'
  )
);
CREATE POLICY "Admins can view all products" ON public.products FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
);
CREATE POLICY "Vendors can manage own products" ON public.products FOR ALL USING (
  vendor_id = auth.uid() AND EXISTS (
    SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('vendor', 'admin')
  )
);

-- Orders: buyers see own, vendors see their items
CREATE POLICY "Buyers can view own orders" ON public.orders FOR SELECT USING (buyer_id = auth.uid());
CREATE POLICY "Buyers can create orders" ON public.orders FOR INSERT WITH CHECK (buyer_id = auth.uid());
CREATE POLICY "Admins can view all orders" ON public.orders FOR ALL USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
);

-- Invitations: anyone can read (for validation), auth users can create
CREATE POLICY "Anyone can read invitations for validation" ON public.invitations FOR SELECT USING (TRUE);
CREATE POLICY "Vendors and admins can create invitations" ON public.invitations FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('vendor', 'admin'))
);

-- KYC: users see own, admins see all
CREATE POLICY "Users can manage own KYC" ON public.kyc_requests FOR ALL USING (user_id = auth.uid());
CREATE POLICY "Admins can manage all KYC" ON public.kyc_requests FOR ALL USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
);

-- Categories: public read
CREATE POLICY "Public can read categories" ON public.categories FOR SELECT USING (TRUE);

-- ─────────────────────────────────────────────
-- STORAGE BUCKETS (run in SQL editor)
-- ─────────────────────────────────────────────
-- INSERT INTO storage.buckets (id, name, public) VALUES ('kyc-documents', 'kyc-documents', FALSE);
-- INSERT INTO storage.buckets (id, name, public) VALUES ('product-images', 'product-images', TRUE);
-- INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', TRUE);

-- ─────────────────────────────────────────────
-- SEED: First admin user
-- After registering your account, run:
-- UPDATE public.profiles SET role = 'admin', kyc_status = 'approved' WHERE email = 'tu@email.com';
-- ─────────────────────────────────────────────

