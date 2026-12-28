-- Admin Licenças separado (/admin) — rodar no SQL Editor do Supabase
-- PASSO 1 (antes deste SQL): Authentication -> Users -> Add user:
--   crie um usuário SEPARADO para o dono do sistema (e-mail + senha próprios,
--   diferentes do login do painel de torneios), com "Auto Confirm User".
-- PASSO 2: troque o e-mail de exemplo abaixo pelo e-mail desse usuário e rode.

alter table public.profiles add column if not exists email text;
alter table public.profiles add column if not exists aprovado boolean default false;
alter table public.profiles enable row level security;
alter table public.licencas enable row level security;
alter table public.licenca_dispositivos enable row level security;

-- Marca o usuário do dono (troque o e-mail!)
insert into public.profiles (id, nome, email, role, aprovado)
select id, 'Dono do sistema', email, 'dono', true
from auth.users
where email = 'TROQUE-PELO-EMAIL-DO-DONO@exemplo.com'
on conflict (id) do update set role = 'dono', aprovado = true, email = excluded.email;

-- Função auxiliar (evita recursão nas policies de profiles)
create or replace function public.is_dono()
returns boolean language sql security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'dono');
$$;

-- profiles: cada um lê o próprio; dono lê/edita todos
drop policy if exists "perfil proprio" on public.profiles;
drop policy if exists "organizador profiles leitura" on public.profiles;
drop policy if exists "organizador profiles escrita" on public.profiles;
drop policy if exists "profiles leitura proprio ou dono" on public.profiles;
create policy "profiles leitura proprio ou dono" on public.profiles
  for select to authenticated using (id = auth.uid() or public.is_dono());
drop policy if exists "profiles escrita dono" on public.profiles;
create policy "profiles escrita dono" on public.profiles
  for update to authenticated using (public.is_dono()) with check (public.is_dono());
drop policy if exists "profiles insert proprio" on public.profiles;
create policy "profiles insert proprio" on public.profiles
  for insert to authenticated with check (id = auth.uid());

-- licencas: só o dono gera/apaga; painel normal lê e marca ativação
drop policy if exists "organizador licencas" on public.licencas;
drop policy if exists "licencas leitura autenticado" on public.licencas;
create policy "licencas leitura autenticado" on public.licencas
  for select to authenticated using (true);
drop policy if exists "licencas insert dono" on public.licencas;
create policy "licencas insert dono" on public.licencas
  for insert to authenticated with check (public.is_dono());
drop policy if exists "licencas update autenticado" on public.licencas;
create policy "licencas update autenticado" on public.licencas
  for update to authenticated using (true) with check (true);
drop policy if exists "licencas delete dono" on public.licencas;
create policy "licencas delete dono" on public.licencas
  for delete to authenticated using (public.is_dono());

-- dispositivos: painel registra o aparelho; só o dono remove
drop policy if exists "organizador dispositivos" on public.licenca_dispositivos;
drop policy if exists "dispositivos leitura autenticado" on public.licenca_dispositivos;
create policy "dispositivos leitura autenticado" on public.licenca_dispositivos
  for select to authenticated using (true);
drop policy if exists "dispositivos insert autenticado" on public.licenca_dispositivos;
create policy "dispositivos insert autenticado" on public.licenca_dispositivos
  for insert to authenticated with check (true);
drop policy if exists "dispositivos delete dono" on public.licenca_dispositivos;
create policy "dispositivos delete dono" on public.licenca_dispositivos
  for delete to authenticated using (public.is_dono());
