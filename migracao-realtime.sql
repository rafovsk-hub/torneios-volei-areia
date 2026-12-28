-- Tempo real do placar: Pontuador -> painel (rodar no SQL Editor do Supabase)
-- Libera as tabelas na publicação do Supabase Realtime para o painel receber
-- cada ponto marcado pelo juiz/marcador na hora (postgres_changes).
-- Idempotente: pode rodar mais de uma vez sem erro.
-- Mesmo sem esta migração, o painel tem fallback de polling a cada 3s.

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'partidas'
  ) then
    alter publication supabase_realtime add table public.partidas;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'juizes'
  ) then
    alter publication supabase_realtime add table public.juizes;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'times'
  ) then
    alter publication supabase_realtime add table public.times;
  end if;
end $$;

-- REPLICA IDENTITY FULL: eventos de UPDATE/DELETE carregam a linha inteira,
-- o que ajuda o painel a identificar a partida alterada.
alter table public.partidas replica identity full;
alter table public.juizes replica identity full;
alter table public.times replica identity full;
