-- Migração de paridade Torneios (rodar no SQL Editor do Supabase)
alter table public.torneios add column if not exists descricao text;
alter table public.torneios add column if not exists banner text;
alter table public.categorias add column if not exists prazo_inscricao timestamptz;
alter table public.categorias add column if not exists sets_para_vencer int default 1;
alter table public.categorias add column if not exists pontos_por_set int default 21;
alter table public.categorias add column if not exists quadras text default 'Quadra 1';
alter table public.categorias add column if not exists grupos int default 0;
alter table public.categorias add column if not exists classificados_por_grupo int default 2;
alter table public.categorias add column if not exists chave_pix text;
alter table public.categorias add column if not exists instrucoes text;
alter table public.categorias add column if not exists aceita_cartao boolean default false;
alter table public.times add column if not exists responsavel text;
alter table public.times add column if not exists cidade text;
alter table public.times add column if not exists observacoes text;
alter table public.times add column if not exists inclusao_manual boolean default false;
alter table public.times add column if not exists cabeca_de_chave boolean default false;
alter table public.partidas add column if not exists grupo text;
alter table public.partidas add column if not exists historico_sets jsonb default '[]'::jsonb;
alter table public.profiles add column if not exists email text;
alter table public.profiles add column if not exists aprovado boolean default false;

create table if not exists public.configuracoes (
  id int primary key default 1 check (id=1),
  organizacao text default 'Torneios de Vôlei de Areia',
  logo_url text,
  logo_fundo text default 'transparente',
  whatsapp text,
  cidade text,
  mercadopago_ativo boolean default false,
  mercadopago_public_key text,
  parcelas_max int default 6,
  quem_paga_juros text default 'comprador',
  updated_at timestamptz default now()
);
insert into public.configuracoes(id) values(1) on conflict(id) do nothing;

create table if not exists public.pagamentos (
  id uuid primary key default gen_random_uuid(),
  time_id uuid references public.times(id) on delete cascade,
  categoria_id uuid references public.categorias(id) on delete cascade,
  valor numeric(10,2) default 0,
  metodo text default 'pix',
  status text default 'pendente',
  referencia text,
  created_at timestamptz default now()
);

alter table public.configuracoes enable row level security;
alter table public.pagamentos enable row level security;
drop policy if exists "leitura publica config" on public.configuracoes;
create policy "leitura publica config" on public.configuracoes for select using(true);
drop policy if exists "organizador config" on public.configuracoes;
create policy "organizador config" on public.configuracoes for all to authenticated using(true) with check(true);
drop policy if exists "organizador pagamentos" on public.pagamentos;
create policy "organizador pagamentos" on public.pagamentos for all to authenticated using(true) with check(true);
drop policy if exists "organizador profiles leitura" on public.profiles;
create policy "organizador profiles leitura" on public.profiles for select to authenticated using(true);
drop policy if exists "organizador profiles escrita" on public.profiles;
create policy "organizador profiles escrita" on public.profiles for update to authenticated using(true) with check(true);
