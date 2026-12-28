-- Financeiro do torneio: entradas e saídas (gastos) — rodar no SQL Editor do Supabase
-- Controle simples e correto de cada lançamento:
--   tipo (entrada/saída), valor, fornecedor/cliente, produto ou serviço,
--   forma de pagamento (dinheiro/pix/cartão), data, categoria, torneio,
--   status (pago/pendente) e descrição.
-- As inscrições pagas NÃO entram nesta tabela: o painel soma elas
-- automaticamente como entrada, para não duplicar.

create extension if not exists pgcrypto;

create table if not exists public.financeiro_lancamentos (
  id uuid primary key default gen_random_uuid(),
  torneio_id uuid references public.torneios(id) on delete set null,
  tipo text not null check (tipo in ('entrada','saida')),
  descricao text not null,
  fornecedor text,
  natureza text check (natureza in ('produto','servico')),
  categoria text,
  forma_pagamento text check (forma_pagamento in ('dinheiro','pix','cartao','transferencia','outro')),
  valor numeric(12,2) not null check (valor > 0),
  data date not null default current_date,
  status text not null default 'pago' check (status in ('pago','pendente')),
  observacoes text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index if not exists financeiro_lancamentos_torneio_idx
  on public.financeiro_lancamentos (torneio_id, data desc);
create index if not exists financeiro_lancamentos_tipo_status_idx
  on public.financeiro_lancamentos (tipo, status);

alter table public.financeiro_lancamentos enable row level security;

-- Só o organizador logado vê e mexe no financeiro (nada público/anon).
drop policy if exists "organizador financeiro" on public.financeiro_lancamentos;
create policy "organizador financeiro" on public.financeiro_lancamentos
  for all to authenticated using (true) with check (true);

revoke all on public.financeiro_lancamentos from anon;
grant select, insert, update, delete on public.financeiro_lancamentos to authenticated;
