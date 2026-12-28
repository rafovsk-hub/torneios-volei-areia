-- Pontuador do Juiz / Marcador (/pontuador) — rodar no SQL Editor do Supabase
-- O organizador cadastra o juiz no painel (aba "Juízes / Marcador"), o sistema
-- gera um PIN de 4 números e atribui um jogo. O juiz abre /pontuador no
-- celular, digita só o PIN e marca pontos/sets; ao finalizar, o placar
-- atualiza a partida e aparece no painel.
--
-- ⚠ SEGURANÇA (leia): PIN de 4 dígitos é FRACO por natureza (só 9.000
-- combinações úteis). Neste desenho o pontuador acessa como "anon" com a
-- chave pública, então:
--   * quem tiver a chave pública consegue listar os PINs ativos (policy de
--     leitura abaixo) e, em tese, alterar placares;
--   * a trava de tentativas é só no aparelho (cliente), não no servidor;
--   * mitigação prática: PIN único entre ativos, revogar o juiz ao fim do
--     jogo/torneio, gerar novo PIN quando trocar de pessoa, e conferir o
--     placar no painel (o organizador pode limpar/corrigir o resultado).
-- Para endurecer de verdade no futuro: validar o PIN numa Edge Function/RPC
-- com rate limit no servidor e devolver um token curto por partida, sem
-- leitura anônima da tabela juizes.

create extension if not exists pgcrypto;

-- Colunas usadas pelo placar (caso a migração de paridade ainda não tenha rodado)
alter table public.partidas add column if not exists historico_sets jsonb default '[]'::jsonb;
alter table public.categorias add column if not exists sets_para_vencer int default 1;
alter table public.categorias add column if not exists pontos_por_set int default 21;

create table if not exists public.juizes (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  pin text not null check (pin ~ '^[0-9]{4}$'),
  partida_id uuid references public.partidas(id) on delete set null,
  ativo boolean default true,
  created_at timestamptz default now()
);

-- PIN único entre juízes ativos (revogado pode ter o PIN reaproveitado)
create unique index if not exists juizes_pin_ativo_unico
  on public.juizes (pin) where ativo;

alter table public.juizes enable row level security;
alter table public.partidas enable row level security;
alter table public.times enable row level security;
alter table public.categorias enable row level security;
alter table public.torneios enable row level security;

-- Painel (usuário logado): controle total dos juízes
drop policy if exists "organizador juizes" on public.juizes;
create policy "organizador juizes" on public.juizes
  for all to authenticated using (true) with check (true);

-- Pontuador (anon, só com o PIN): lê juízes ativos para autenticar pelo PIN
drop policy if exists "pontuador le juiz ativo" on public.juizes;
create policy "pontuador le juiz ativo" on public.juizes
  for select to anon using (ativo = true);

-- Pontuador lê o jogo, os times, a categoria e o torneio (nomes/quadra).
-- Estas leituras públicas já existem no schema inicial; recriadas aqui para
-- a migração funcionar sozinha.
drop policy if exists "leitura publica partidas" on public.partidas;
create policy "leitura publica partidas" on public.partidas for select using (true);
drop policy if exists "leitura publica times" on public.times;
create policy "leitura publica times" on public.times for select using (true);
drop policy if exists "leitura publica categorias" on public.categorias;
create policy "leitura publica categorias" on public.categorias for select using (true);
drop policy if exists "leitura publica torneios" on public.torneios;
create policy "leitura publica torneios" on public.torneios for select using (true);

-- Pontuador atualiza o placar da partida.
-- RLS não restringe colunas, então a restrição é por privilégio de coluna:
-- o anon só pode atualizar pontos/sets/histórico/vencedor/status — e
-- time1_id/time2_id apenas para o vencedor avançar no chaveamento ao
-- finalizar (mesma regra do painel). Nenhuma outra coluna é gravável.
drop policy if exists "pontuador atualiza placar" on public.partidas;
create policy "pontuador atualiza placar" on public.partidas
  for update to anon using (true) with check (true);

revoke update on public.partidas from anon;
grant update (pontos_time1, pontos_time2, sets_time1, sets_time2,
              historico_sets, vencedor_id, status, time1_id, time2_id)
  on public.partidas to anon;

grant select on public.juizes to anon, authenticated;
grant insert, update, delete on public.juizes to authenticated;
grant select on public.partidas, public.times, public.categorias, public.torneios
  to anon, authenticated;
