-- Antrenman Takip — Supabase şeması
-- Supabase panelinde: SQL Editor → New query → bu dosyayı yapıştır → Run

create table if not exists public.sessions (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date       date not null,
  day        text not null,
  ex         jsonb not null default '{}'::jsonb,
  notes      jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, date, day)
);

create table if not exists public.body (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date       date not null,
  kg         numeric(5,1) not null check (kg > 20 and kg < 400),
  updated_at timestamptz not null default now(),
  primary key (user_id, date)
);

create table if not exists public.program (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

-- Güvenlik: her satırı sadece sahibi okuyup yazabilir
alter table public.sessions enable row level security;
alter table public.body     enable row level security;
alter table public.program  enable row level security;

create policy "own sessions" on public.sessions for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own body" on public.body for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own program" on public.program for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- API erişimi: yeni Supabase projelerinde tablolar otomatik açılmaz.
-- Sadece giriş yapmış kullanıcı (authenticated) erişir; anon rolüne izin verilmez.
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.sessions, public.body, public.program to authenticated;

-- Beslenme (kalori takibi)
create table if not exists public.nutrition (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date       date not null,
  kcal       integer not null check (kcal >= 0 and kcal < 20000),
  protein    integer check (protein is null or (protein >= 0 and protein < 1000)),
  updated_at timestamptz not null default now(),
  primary key (user_id, date)
);
create table if not exists public.goals (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  kcal       integer check (kcal is null or (kcal > 0 and kcal < 20000)),
  protein    integer check (protein is null or (protein > 0 and protein < 1000)),
  updated_at timestamptz not null default now()
);
alter table public.nutrition enable row level security;
alter table public.goals     enable row level security;
create policy "own nutrition" on public.nutrition for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own goals" on public.goals for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
grant select, insert, update, delete on public.nutrition, public.goals to authenticated;

-- Günün yiyecek listesi: [{n:ad, b:marka, k:kcal/100g, p:protein/100g, g:gram, c:barkod}]
alter table public.nutrition add column if not exists items jsonb check (items is null or jsonb_typeof(items) = 'array');
