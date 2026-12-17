-- ============================================================
-- Myke NFC · Migración v2 — Panel integral de cuidados
-- ------------------------------------------------------------
-- Ejecutar en Supabase > SQL Editor (nueva consulta > Run).
-- ES IDEMPOTENTE: se puede ejecutar varias veces.
-- NO borra ni modifica los registros existentes (solo amplía).
-- Si es una instalación nueva, ejecuta antes schema.sql.
-- ============================================================

-- 1) Ampliar los tipos de evento permitidos (alimentación +
--    arenero + cuidados). Se reutiliza la tabla existente.
alter table public.feeding_events
  drop constraint if exists feeding_events_event_type_check;

alter table public.feeding_events
  add constraint feeding_events_event_type_check check (
    event_type in (
      'feed','can',                    -- alimentación (ya existente)
      'litter_clean','litter_change',   -- arenero
      'care_malt','care_dental','care_leonardo','care_water','care_oil'
    )
  );

-- 2) Columnas nuevas. Las columnas existentes no se tocan.
alter table public.feeding_events add column if not exists notes text;
alter table public.feeding_events add column if not exists amount numeric;
alter table public.feeding_events add column if not exists unit text;
alter table public.feeding_events add column if not exists client_ref uuid;

alter table public.feeding_events
  drop constraint if exists feeding_events_amount_check;

alter table public.feeding_events
  add constraint feeding_events_amount_check
  check (amount is null or amount >= 0);

-- 3) Evitar duplicados accidentales: el cliente envía un uuid
--    por cada acción. Si se reintenta, el índice lo rechaza.
--    (Los registros antiguos tienen client_ref NULL, permitido.)
create unique index if not exists feeding_events_client_ref_idx
  on public.feeding_events (client_ref);

-- 4) Tabla de configuración de recordatorios (compartida entre
--    todos los dispositivos). Sin frecuencias veterinarias:
--    todo arranca DESACTIVADO y el usuario lo configura.
create table if not exists public.reminder_settings (
  activity_type text primary key
    check (activity_type in (
      'feed','can','litter_clean','litter_change',
      'care_malt','care_dental','care_leonardo','care_water','care_oil'
    )),
  enabled boolean not null default false,
  frequency_days integer not null check (frequency_days between 1 and 365),
  updated_at timestamptz not null default now()
);

alter table public.reminder_settings enable row level security;

drop policy if exists "Myke reminders select" on public.reminder_settings;
drop policy if exists "Myke reminders insert" on public.reminder_settings;
drop policy if exists "Myke reminders update" on public.reminder_settings;
drop policy if exists "Myke reminders delete" on public.reminder_settings;

create policy "Myke reminders select" on public.reminder_settings
  for select to anon using (true);
create policy "Myke reminders insert" on public.reminder_settings
  for insert to anon with check (true);
create policy "Myke reminders update" on public.reminder_settings
  for update to anon using (true) with check (true);
create policy "Myke reminders delete" on public.reminder_settings
  for delete to anon using (true);

grant select, insert, update, delete on public.reminder_settings to anon;

-- Registro inicial: todas las actividades con el recordatorio
-- desactivado. Si ya existen filas, NO se tocan (on conflict do nothing).
insert into public.reminder_settings (activity_type, enabled, frequency_days)
select v.t, false, 7
from (values
  ('feed'),('can'),('litter_clean'),('litter_change'),
  ('care_malt'),('care_dental'),('care_leonardo'),('care_water'),('care_oil')
) as v(t)
on conflict (activity_type) do nothing;

-- 5) Función auxiliar: último registro por tipo de actividad.
--    Se usa para calcular los recordatorios con datos REALES y
--    compartidos (incluso de tipos poco frecuentes). Se ejecuta
--    con los permisos de quien la llama (anon), por lo que solo
--    ve lo que permite la RLS.
create or replace function public.myke_last_by_type()
returns table(event_type text, last_at timestamptz)
language sql stable
as $$
  select f.event_type, max(f.created_at) as last_at
  from public.feeding_events f
  group by f.event_type
$$;

grant execute on function public.myke_last_by_type() to anon;

-- ============================================================
-- FIN DE LA MIGRACIÓN
-- Comprobación rápida (opcional):
--   select * from public.reminder_settings order by activity_type;
--   select * from public.myke_last_by_type();
-- ============================================================
