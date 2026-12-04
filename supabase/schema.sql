-- Planner y CxC — esquema de base de datos para Supabase
-- Pegá todo esto en Supabase → SQL Editor → New query → Run.

create table if not exists public.citas (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  con_quien text,
  fecha date not null,
  hora time,
  lugar text,
  notas text,
  estado text not null default 'pendiente' check (estado in ('pendiente','hecha','cancelada')),
  created_at timestamptz not null default now()
);

create table if not exists public.cxc (
  id uuid primary key default gen_random_uuid(),
  cliente text not null,
  documento text,
  moneda text not null default 'CRC' check (moneda in ('CRC','USD')),
  monto numeric(18,2) not null,
  fecha_emision date not null,
  fecha_vencimiento date not null,
  notas text,
  created_at timestamptz not null default now()
);

create table if not exists public.abonos (
  id uuid primary key default gen_random_uuid(),
  cxc_id uuid not null references public.cxc(id) on delete cascade,
  fecha date not null,
  monto numeric(18,2) not null,
  nota text,
  created_at timestamptz not null default now()
);

create table if not exists public.recordatorios (
  id uuid primary key default gen_random_uuid(),
  texto text not null,
  fecha date not null,
  hora time not null default '08:00',
  hecho boolean not null default false,
  cxc_id uuid references public.cxc(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.cotizaciones (
  id uuid primary key default gen_random_uuid(),
  cliente text not null,
  detalle text,
  moneda text not null default 'CRC' check (moneda in ('CRC','USD')),
  monto numeric(18,2) not null,
  fecha date not null,
  estado text not null default 'pendiente' check (estado in ('pendiente','aceptada','rechazada')),
  cita_id uuid references public.citas(id) on delete set null,
  cxc_id uuid references public.cxc(id) on delete set null,
  created_at timestamptz not null default now()
);

-- App hermana «Contador de cubas libres» (carpeta cubas/)
create table if not exists public.cubas_personas (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  cantidad integer not null default 0 check (cantidad >= 0),
  created_at timestamptz not null default now()
);

-- Seguridad: solo usuarios con sesión iniciada pueden leer y escribir.
-- (Desactivá el registro público en Authentication → Sign In / Providers
--  y creá los usuarios a mano, así solo entran las personas que vos invitás.)
do $$
declare t text;
begin
  foreach t in array array['citas','cxc','abonos','recordatorios','cotizaciones','cubas_personas'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "usuarios autenticados" on public.%I', t);
    execute format('create policy "usuarios autenticados" on public.%I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- Permiso base sobre las tablas para los usuarios con sesión (los proyectos nuevos de Supabase no lo dan solo)
grant select, insert, update, delete on public.citas, public.cxc, public.abonos, public.recordatorios, public.cotizaciones, public.cubas_personas to authenticated;

-- Cambios en tiempo real (lo que uno guarda le aparece a los demás sin recargar)
alter publication supabase_realtime add table public.citas, public.cxc, public.abonos, public.recordatorios, public.cotizaciones, public.cubas_personas;
