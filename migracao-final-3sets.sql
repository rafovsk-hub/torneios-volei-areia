-- Final opcional em 3 Sets (melhor de 3). Todos os jogos sao de 1 set;
-- so a Final pode habilitar 3 Sets, partida a partida, no chaveamento.
alter table public.partidas add column if not exists final_3_sets boolean default false;
-- Pontuador (anon) apenas le a partida (select ja liberado); quem altera e o painel logado.
