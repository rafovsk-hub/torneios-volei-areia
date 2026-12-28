-- Resenha Amigos — rodar no SQL Editor do Supabase
-- Categoria individual: cada jogador se inscreve sozinho (sem dupla formada)
-- e, no sorteio, todos formam dupla com todos (duplas rotativas).
-- As duplas de cada rodada são registros temporários em "times"
-- (status = 'resenha_temp'), ligadas aos dois jogadores individuais.
-- Sem esta migração o sistema também funciona: ele reconhece a dupla
-- temporária pelo status/observação e liga os jogadores pelo nome.
-- Com ela, a ligação fica por ID (mais segura se houver nomes repetidos).

alter table public.times add column if not exists resenha_temp boolean default false;
alter table public.times add column if not exists jogador1_id uuid references public.times(id) on delete set null;
alter table public.times add column if not exists jogador2_id uuid references public.times(id) on delete set null;

create index if not exists times_resenha_temp_idx
  on public.times (categoria_id) where resenha_temp;

-- Leitura pública já existe (pontuador lê os nomes "A + B" da partida);
-- escrita continua só do organizador logado (policies existentes).
