-- Myke NFC · Supabase SQL
-- Ejecuta todo este archivo en Supabase > SQL Editor > New query.
create table if not exists public.feeding_events (
  id bigint generated always as identity primary key,
  event_type text not null check (event_type in ('feed','can')),
  person_name text not null check (char_length(person_name) between 1 and 40),
  created_at timestamptz not null default now()
);

alter table public.feeding_events enable row level security;

-- Esta política permite a cualquiera que tenga la URL y la clave pública
-- leer, crear y borrar registros. Es práctico para un panel doméstico sin login.
-- No guardes datos sensibles en esta tabla.
drop policy if exists "Myke shared read" on public.feeding_events;
drop policy if exists "Myke shared insert" on public.feeding_events;
drop policy if exists "Myke shared delete" on public.feeding_events;

create policy "Myke shared read" on public.feeding_events
for select to anon using (true);

create policy "Myke shared insert" on public.feeding_events
for insert to anon with check (true);

create policy "Myke shared delete" on public.feeding_events
for delete to anon using (true);

grant select, insert, delete on public.feeding_events to anon;
grant usage, select on sequence public.feeding_events_id_seq to anon;
