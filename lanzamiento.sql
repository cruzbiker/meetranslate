-- 1) Reinicio mensual de minutos (el día 1 de cada mes a las 00:00 UTC)
-- Si da error, activa antes la extensión en Database > Extensions > pg_cron
create extension if not exists pg_cron;
select cron.schedule('reset-minutes-monthly', '0 0 1 * *', $$update public.profiles set minutes_used = 0$$);

-- 2) Comentarios de usuarios (solo se pueden enviar; los lees tú en Table Editor)
create table if not exists public.feedback (
  id bigint generated always as identity primary key,
  user_id uuid default auth.uid() references auth.users(id) on delete set null,
  message text not null check (char_length(message) between 1 and 2000),
  created_at timestamptz default now()
);
alter table public.feedback enable row level security;
create policy "feedback: enviar" on public.feedback
  for insert to authenticated with check (auth.uid() = user_id);

-- 3) Eventos de uso para validar el mercado (solo se pueden registrar; los lees tú)
create table if not exists public.events (
  id bigint generated always as identity primary key,
  user_id uuid default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(name) <= 40),
  created_at timestamptz default now()
);
alter table public.events enable row level security;
create policy "events: registrar" on public.events
  for insert to authenticated with check (auth.uid() = user_id);

-- Consulta útil: personas distintas por evento
-- select name, count(distinct user_id) as personas, count(*) as veces from public.events group by name order by personas desc;
