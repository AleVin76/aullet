-- =====================================================================
--  AULLET - Script completo database Supabase
--  Da incollare ed eseguire in: Supabase Dashboard -> SQL Editor -> New query
--  ATTENZIONE: la sezione 2 cancella le tabelle esistenti (e i loro dati).
-- =====================================================================

-- 1. Abilita pgcrypto per gen_random_uuid()
create extension if not exists "pgcrypto";

-- 2. Rimuovi eventuali tabelle precedenti per ricrearle da zero
drop table if exists public.expenses;
drop table if exists public.profiles;
drop table if exists public.categories;

-- 3. PROFILES: dati aggiuntivi dell'utente (nome, avatar)
create table public.profiles (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null unique references auth.users(id) on delete cascade,
  display_name text,
  avatar_url   text,
  created_at   timestamp with time zone default now()
);

alter table public.profiles enable row level security;

create policy "Profiles: allow select for owner"
  on public.profiles for select
  using (auth.uid() = user_id);

create policy "Profiles: allow insert for owner"
  on public.profiles for insert
  with check (auth.uid() = user_id);

create policy "Profiles: allow update for owner"
  on public.profiles for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Profiles: allow delete for owner"
  on public.profiles for delete
  using (auth.uid() = user_id);

-- 4. CATEGORIES: globali, colore salvato come TESTO esadecimale AARRGGBB
create table public.categories (
  id    uuid primary key default gen_random_uuid(),
  name  text not null,
  icon  text,
  color text
);

alter table public.categories enable row level security;

-- lettura pubblica
create policy "Categories: public select"
  on public.categories for select
  using (true);

-- gli utenti loggati possono aggiungere nuove categorie (pulsante "+" nella form spesa)
create policy "Categories: authenticated insert"
  on public.categories for insert
  to authenticated
  with check (true);

-- 5. EXPENSES: spese collegate a auth.users e categories
create table public.expenses (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  category_id uuid not null references public.categories(id),
  amount      numeric not null check (amount > 0),
  date        timestamp with time zone not null,
  description text,
  created_at  timestamp with time zone default now()
);

create index expenses_user_date_idx on public.expenses (user_id, date desc);

alter table public.expenses enable row level security;

create policy "Expenses: allow select for owner"
  on public.expenses for select
  using (auth.uid() = user_id);

create policy "Expenses: allow insert for owner"
  on public.expenses for insert
  with check (auth.uid() = user_id);

create policy "Expenses: allow update for owner"
  on public.expenses for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Expenses: allow delete for owner"
  on public.expenses for delete
  using (auth.uid() = user_id);

-- 6. Dati iniziali delle categorie (nome icona Material + colore AARRGGBB)
insert into public.categories (name, icon, color) values
  ('Salute',          'local_hospital', 'FFE57373'),
  ('Food',            'fastfood',       'FFFF8A65'),
  ('Abbigliamento',   'checkroom',      'FFCE93D8'),
  ('Trasporti',       'directions_bus', 'FF64B5F6'),
  ('Auto e Moto',     'directions_car', 'FF4DB6AC'),
  ('Alimentari',      'store',          'FF81C784'),
  ('Casa',            'home',           'FFA1887F'),
  ('Igiene',          'clean_hands',    'FF4DD0E1'),
  ('Sport',           'sports_soccer',  'FFFFD54F'),
  ('Regali',          'card_giftcard',  'FFF06292'),
  ('Ristorante',      'restaurant',     'FFFFB74D'),
  ('Intrattenimento', 'movie',          'FF90A4AE');

-- 7. STORAGE: bucket pubblico "image" per gli avatar
insert into storage.buckets (id, name, public)
values ('image', 'image', true)
on conflict (id) do update set public = true;

-- rimuove eventuali policy precedenti con lo stesso nome
drop policy if exists "image: public read"        on storage.objects;
drop policy if exists "image: owner insert"       on storage.objects;
drop policy if exists "image: owner update"       on storage.objects;
drop policy if exists "image: owner delete"       on storage.objects;

-- lettura pubblica delle immagini
create policy "image: public read"
  on storage.objects for select
  using (bucket_id = 'image');

-- ogni utente può scrivere solo nella cartella <suo user id>/
create policy "image: owner insert"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'image'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "image: owner update"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'image'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "image: owner delete"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'image'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- 8. GRANT: permessi sulle tabelle (le policy RLS da sole non bastano)
grant usage on schema public to anon, authenticated;
grant select on public.categories to anon, authenticated;
grant insert on public.categories to authenticated;
grant select, insert, update, delete on public.profiles, public.expenses to authenticated;
