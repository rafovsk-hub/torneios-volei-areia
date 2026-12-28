-- Torneios de Volei de Areia - schema
-- Remove tabelas do Ranking criadas por engano neste projeto (estavam vazias)
drop table if exists public.jogos cascade;
drop table if exists public.inscricoes cascade;
drop table if exists public.premios cascade;
drop table if exists public.etapas cascade;
drop table if exists public.jogadores cascade;

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nome text,
  role text not null default 'organizador',
  created_at timestamptz default now()
);

create table if not exists public.torneios (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  data date,
  local text,
  status text default 'inscricoes',
  created_at timestamptz default now()
);

create table if not exists public.categorias (
  id uuid primary key default gen_random_uuid(),
  torneio_id uuid references public.torneios(id) on delete cascade,
  nome text not null,
  vagas int default 16,
  valor numeric(10,2) default 0,
  formato text default 'eliminatoria',
  created_at timestamptz default now()
);

create table if not exists public.times (
  id uuid primary key default gen_random_uuid(),
  categoria_id uuid references public.categorias(id) on delete cascade,
  nome text not null,
  jogador1 text,
  jogador2 text,
  whatsapp text,
  status text default 'pendente',
  pago boolean default false,
  checkin boolean default false,
  seed int,
  created_at timestamptz default now()
);

create table if not exists public.partidas (
  id uuid primary key default gen_random_uuid(),
  categoria_id uuid references public.categorias(id) on delete cascade,
  fase text,
  rodada int default 1,
  ordem int default 1,
  quadra text,
  time1_id uuid references public.times(id),
  time2_id uuid references public.times(id),
  sets_time1 int default 0,
  sets_time2 int default 0,
  pontos_time1 int default 0,
  pontos_time2 int default 0,
  vencedor_id uuid references public.times(id),
  status text default 'aguardando',
  created_at timestamptz default now()
);

create table if not exists public.licencas (
  id uuid primary key default gen_random_uuid(),
  chave text unique not null,
  dias int,
  vitalicia boolean default false,
  max_dispositivos int default 1,
  ativa boolean default true,
  ativada_em timestamptz,
  expira_em timestamptz,
  created_at timestamptz default now()
);

create table if not exists public.licenca_dispositivos (
  id uuid primary key default gen_random_uuid(),
  licenca_id uuid references public.licencas(id) on delete cascade,
  device_id text not null,
  created_at timestamptz default now(),
  unique(licenca_id, device_id)
);

alter table public.profiles enable row level security;
alter table public.torneios enable row level security;
alter table public.categorias enable row level security;
alter table public.times enable row level security;
alter table public.partidas enable row level security;
alter table public.licencas enable row level security;
alter table public.licenca_dispositivos enable row level security;

drop policy if exists "leitura publica torneios" on public.torneios;
create policy "leitura publica torneios" on public.torneios for select using (true);
drop policy if exists "leitura publica categorias" on public.categorias;
create policy "leitura publica categorias" on public.categorias for select using (true);
drop policy if exists "leitura publica partidas" on public.partidas;
create policy "leitura publica partidas" on public.partidas for select using (true);
drop policy if exists "leitura publica times" on public.times;
create policy "leitura publica times" on public.times for select using (true);

drop policy if exists "organizador torneios" on public.torneios;
create policy "organizador torneios" on public.torneios for all to authenticated using (true) with check (true);
drop policy if exists "organizador categorias" on public.categorias;
create policy "organizador categorias" on public.categorias for all to authenticated using (true) with check (true);
drop policy if exists "organizador times" on public.times;
create policy "organizador times" on public.times for all to authenticated using (true) with check (true);
drop policy if exists "organizador partidas" on public.partidas;
create policy "organizador partidas" on public.partidas for all to authenticated using (true) with check (true);
drop policy if exists "organizador licencas" on public.licencas;
create policy "organizador licencas" on public.licencas for all to authenticated using (true) with check (true);
drop policy if exists "organizador dispositivos" on public.licenca_dispositivos;
create policy "organizador dispositivos" on public.licenca_dispositivos for all to authenticated using (true) with check (true);
drop policy if exists "perfil proprio" on public.profiles;
create policy "perfil proprio" on public.profiles for all to authenticated using (auth.uid() = id) with check (auth.uid() = id);

-- Inscricao publica de time (fica pendente)
drop policy if exists "inscricao publica" on public.times;
create policy "inscricao publica" on public.times for insert with check (status = 'pendente');
