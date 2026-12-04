-- MAISON MODE: skema database + keamanan (Supabase)
-- PENTING: ganti admin@example.com dengan email admin yang akan digunakan.

create extension if not exists pgcrypto;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null default 'Atasan',
  description text not null default '',
  tag text not null default '',
  image_url text not null default '',
  size_variants jsonb not null default '[]'::jsonb,
  colors jsonb not null default '[]'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.products enable row level security;

drop policy if exists "Public can view active products" on public.products;
create policy "Public can view active products"
  on public.products for select
  to anon, authenticated
  using (is_active = true);

drop policy if exists "Admin can view all products" on public.products;
create policy "Admin can view all products"
  on public.products for select
  to authenticated
  using ((auth.jwt() ->> 'email') = 'admin@example.com');

drop policy if exists "Admin can insert products" on public.products;
create policy "Admin can insert products"
  on public.products for insert
  to authenticated
  with check ((auth.jwt() ->> 'email') = 'admin@example.com');

drop policy if exists "Admin can update products" on public.products;
create policy "Admin can update products"
  on public.products for update
  to authenticated
  using ((auth.jwt() ->> 'email') = 'admin@example.com')
  with check ((auth.jwt() ->> 'email') = 'admin@example.com');

drop policy if exists "Admin can delete products" on public.products;
create policy "Admin can delete products"
  on public.products for delete
  to authenticated
  using ((auth.jwt() ->> 'email') = 'admin@example.com');

-- Bucket publik untuk foto produk. Pengunjung dapat melihat foto,
-- hanya admin yang ditentukan di atas yang dapat mengunggah/mengubah/menghapus.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view product images" on storage.objects;
create policy "Public can view product images"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'product-images');

drop policy if exists "Admin can upload product images" on storage.objects;
create policy "Admin can upload product images"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'product-images' and (auth.jwt() ->> 'email') = 'admin@example.com');

drop policy if exists "Admin can update product images" on storage.objects;
create policy "Admin can update product images"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'product-images' and (auth.jwt() ->> 'email') = 'admin@example.com')
  with check (bucket_id = 'product-images' and (auth.jwt() ->> 'email') = 'admin@example.com');

drop policy if exists "Admin can delete product images" on storage.objects;
create policy "Admin can delete product images"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'product-images' and (auth.jwt() ->> 'email') = 'admin@example.com');
