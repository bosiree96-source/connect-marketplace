-- Connect Marketplace: initial PostgreSQL schema for Supabase.
-- Apply through the Supabase SQL Editor or Supabase CLI.
-- This migration deliberately does not expose client-side order creation:
-- checkout must be implemented through a trusted server-side flow that
-- recalculates prices and verifies payment before changing order status.

create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = timezone('utc', now());
  return new;
end;
$$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  phone text,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references public.profiles(id) on delete cascade,
  name text not null,
  slug text not null unique,
  description text not null default '',
  contact_phone text,
  status text not null default 'pending' check (status in ('pending', 'active', 'suspended')),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  name text not null,
  slug text not null,
  description text not null default '',
  category text not null,
  price_kes integer not null check (price_kes > 0),
  stock_quantity integer not null default 0 check (stock_quantity >= 0),
  image_url text,
  is_published boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  unique (store_id, slug)
);

create table if not exists public.delivery_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  recipient_name text not null,
  phone text not null,
  county text not null,
  town text not null,
  street_address text not null,
  delivery_notes text,
  is_default boolean not null default false,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references public.profiles(id),
  status text not null default 'pending_payment'
    check (status in ('pending_payment', 'paid', 'processing', 'dispatched', 'delivered', 'cancelled', 'refunded')),
  currency text not null default 'KES' check (currency = 'KES'),
  subtotal_kes integer not null check (subtotal_kes >= 0),
  delivery_fee_kes integer not null default 0 check (delivery_fee_kes >= 0),
  total_kes integer not null check (total_kes = subtotal_kes + delivery_fee_kes),
  delivery_address_snapshot jsonb not null,
  payment_reference text unique,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  store_id uuid references public.stores(id) on delete set null,
  product_name_snapshot text not null,
  unit_price_kes integer not null check (unit_price_kes > 0),
  quantity integer not null check (quantity > 0),
  line_total_kes integer not null check (line_total_kes = unit_price_kes * quantity)
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  buyer_id uuid not null references public.profiles(id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  comment text not null default '',
  created_at timestamptz not null default timezone('utc', now()),
  unique (order_id, product_id, buyer_id)
);

create index if not exists products_store_published_idx on public.products(store_id, is_published);
create index if not exists products_category_idx on public.products(category);
create index if not exists orders_buyer_created_idx on public.orders(buyer_id, created_at desc);
create index if not exists order_items_store_idx on public.order_items(store_id);
create index if not exists reviews_product_created_idx on public.reviews(product_id, created_at desc);
create index if not exists delivery_addresses_user_idx on public.delivery_addresses(user_id);

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists stores_set_updated_at on public.stores;
create trigger stores_set_updated_at before update on public.stores
for each row execute function public.set_updated_at();

drop trigger if exists products_set_updated_at on public.products;
create trigger products_set_updated_at before update on public.products
for each row execute function public.set_updated_at();

drop trigger if exists orders_set_updated_at on public.orders;
create trigger orders_set_updated_at before update on public.orders
for each row execute function public.set_updated_at();

-- Create a basic profile whenever a user registers with Supabase Auth.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.stores enable row level security;
alter table public.products enable row level security;
alter table public.delivery_addresses enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.reviews enable row level security;

-- Profiles: authenticated users can read public seller identity only through
-- store/product pages; each user can read and update their own profile.
create policy "Users can read own profile" on public.profiles
for select to authenticated using (id = (select auth.uid()));
create policy "Users can update own profile" on public.profiles
for update to authenticated using (id = (select auth.uid()))
with check (id = (select auth.uid()));

-- Stores are visible when active. Owners can create a pending store and
-- edit its public details, but cannot self-approve or suspend it.
create policy "Anyone can view active stores" on public.stores
for select to anon, authenticated using (status = 'active' or owner_id = (select auth.uid()));
create policy "Users can create their pending store" on public.stores
for insert to authenticated with check (
  owner_id = (select auth.uid()) and status = 'pending'
);
create policy "Owners can edit pending store details" on public.stores
for update to authenticated using (
  owner_id = (select auth.uid()) and status = 'pending'
) with check (
  owner_id = (select auth.uid()) and status = 'pending'
);

-- Public catalogue: published products in active stores are readable.
create policy "Anyone can view published products" on public.products
for select to anon, authenticated using (
  is_published = true and exists (
    select 1 from public.stores s
    where s.id = store_id and s.status = 'active'
  )
);
create policy "Store owners can view their products" on public.products
for select to authenticated using (
  exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()))
);
create policy "Store owners can add products" on public.products
for insert to authenticated with check (
  exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()) and s.status = 'active')
);
create policy "Store owners can update products" on public.products
for update to authenticated using (
  exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()))
) with check (
  exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()))
);
create policy "Store owners can delete products" on public.products
for delete to authenticated using (
  exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()))
);

-- Buyers own their saved delivery addresses.
create policy "Users manage own delivery addresses" on public.delivery_addresses
for all to authenticated using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

-- Orders and order items are intentionally read-only to clients for now.
-- A trusted checkout/payment webhook will create and update these records.
create policy "Buyers can view own orders" on public.orders
for select to authenticated using (buyer_id = (select auth.uid()));
create policy "Buyers can view own order items" on public.order_items
for select to authenticated using (
  exists (select 1 from public.orders o where o.id = order_id and o.buyer_id = (select auth.uid()))
);
create policy "Store owners can view their order items" on public.order_items
for select to authenticated using (
  exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()))
);

-- Reviews are visible publicly, but only a buyer with a delivered order
-- containing that product may submit one.
create policy "Anyone can read reviews" on public.reviews
for select to anon, authenticated using (true);
create policy "Verified buyers can review delivered products" on public.reviews
for insert to authenticated with check (
  buyer_id = (select auth.uid())
  and exists (
    select 1 from public.orders o
    join public.order_items oi on oi.order_id = o.id
    where o.id = order_id
      and o.buyer_id = (select auth.uid())
      and o.status = 'delivered'
      and oi.product_id = product_id
  )
);
