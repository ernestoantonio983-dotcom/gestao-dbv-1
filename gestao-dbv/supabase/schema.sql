-- GESTÃO DBV: initial Supabase schema
-- Run this script in Supabase SQL Editor.
-- IMPORTANT: Review and test policies with separate accounts before real use.

create extension if not exists pgcrypto;

create table if not exists public.clubs (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  country text default 'Angola',
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  club_id uuid references public.clubs(id) on delete set null,
  full_name text not null default '',
  role text not null default 'pathfinder'
    check (role in ('super_admin','director','secretary','instructor','counselor','pathfinder')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.units (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete cascade,
  name text not null,
  counselor_profile_id uuid references public.profiles(id) on delete set null,
  assistant_counselor_profile_id uuid references public.profiles(id) on delete set null,
  captain_name text,
  secretary_name text,
  created_at timestamptz not null default now(),
  unique (club_id, name)
);

create table if not exists public.pathfinders (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete cascade,
  profile_id uuid references public.profiles(id) on delete set null,
  unit_id uuid references public.units(id) on delete set null,
  full_name text not null,
  birth_date date,
  gender text,
  guardian_name text,
  guardian_contact text,
  address text,
  phone text,
  enrollment_date date default current_date,
  membership_status text not null default 'active'
    check (membership_status in ('active','inactive','transferred')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  category text not null check (category in ('regular','advanced')),
  description text,
  official_source text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.class_sections (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  title text not null,
  sort_order integer not null default 0
);

create table if not exists public.class_requirements (
  id uuid primary key default gen_random_uuid(),
  section_id uuid not null references public.class_sections(id) on delete cascade,
  title text not null,
  description text,
  requirement_type text not null default 'practical',
  sort_order integer not null default 0,
  official_reference text,
  created_at timestamptz not null default now()
);

create table if not exists public.pathfinder_classes (
  id uuid primary key default gen_random_uuid(),
  pathfinder_id uuid not null references public.pathfinders(id) on delete cascade,
  class_id uuid not null references public.classes(id) on delete restrict,
  instructor_profile_id uuid references public.profiles(id) on delete set null,
  status text not null default 'in_progress'
    check (status in ('in_progress','completed','on_hold')),
  started_at date default current_date,
  completed_at date,
  unique(pathfinder_id, class_id, started_at)
);

create table if not exists public.requirement_progress (
  id uuid primary key default gen_random_uuid(),
  pathfinder_class_id uuid not null references public.pathfinder_classes(id) on delete cascade,
  requirement_id uuid not null references public.class_requirements(id) on delete cascade,
  status text not null default 'not_started'
    check (status in ('not_started','in_progress','submitted','approved','needs_improvement')),
  evaluated_by uuid references public.profiles(id) on delete set null,
  submitted_at timestamptz,
  evaluated_at timestamptz,
  instructor_comments text,
  updated_at timestamptz not null default now(),
  unique(pathfinder_class_id, requirement_id)
);

create table if not exists public.requirement_evidence (
  id uuid primary key default gen_random_uuid(),
  progress_id uuid not null references public.requirement_progress(id) on delete cascade,
  storage_path text not null,
  file_name text not null,
  uploaded_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.honors (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  category text,
  description text,
  official_reference text,
  is_active boolean not null default true
);

create table if not exists public.honor_requirements (
  id uuid primary key default gen_random_uuid(),
  honor_id uuid not null references public.honors(id) on delete cascade,
  title text not null,
  sort_order integer not null default 0
);

create table if not exists public.pathfinder_honors (
  id uuid primary key default gen_random_uuid(),
  pathfinder_id uuid not null references public.pathfinders(id) on delete cascade,
  honor_id uuid not null references public.honors(id) on delete restrict,
  status text not null default 'in_progress'
    check (status in ('in_progress','submitted','approved','needs_improvement')),
  instructor_profile_id uuid references public.profiles(id) on delete set null,
  approved_at timestamptz
);

create table if not exists public.attendance_sessions (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete cascade,
  unit_id uuid references public.units(id) on delete cascade,
  title text not null,
  session_date date not null,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.attendance_records (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.attendance_sessions(id) on delete cascade,
  pathfinder_id uuid not null references public.pathfinders(id) on delete cascade,
  status text not null check (status in ('present','absent','excused','late')),
  notes text,
  unique(session_id, pathfinder_id)
);

create table if not exists public.activities (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete cascade,
  title text not null,
  description text,
  starts_at timestamptz,
  ends_at timestamptz,
  location text,
  responsible_profile_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  club_id uuid references public.clubs(id) on delete cascade,
  actor_profile_id uuid references public.profiles(id) on delete set null,
  action text not null,
  table_name text not null,
  record_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_profiles_club_role on public.profiles(club_id, role);
create index if not exists idx_units_club on public.units(club_id);
create index if not exists idx_pathfinders_club_unit on public.pathfinders(club_id, unit_id);
create index if not exists idx_progress_status on public.requirement_progress(status);
create index if not exists idx_attendance_date on public.attendance_sessions(session_date);

-- Helper functions for RLS. Security-definer functions avoid recursive profile policies.
create or replace function public.current_club_id()
returns uuid language sql stable security definer set search_path = public
as $$ select club_id from public.profiles where id = auth.uid() $$;

create or replace function public.current_user_role()
returns text language sql stable security definer set search_path = public
as $$ select role from public.profiles where id = auth.uid() $$;

create or replace function public.is_club_manager()
returns boolean language sql stable security definer set search_path = public
as $$ select coalesce(public.current_user_role() in ('super_admin','director','secretary'), false) $$;

-- Enable RLS on all application tables.
alter table public.clubs enable row level security;
alter table public.profiles enable row level security;
alter table public.units enable row level security;
alter table public.pathfinders enable row level security;
alter table public.classes enable row level security;
alter table public.class_sections enable row level security;
alter table public.class_requirements enable row level security;
alter table public.pathfinder_classes enable row level security;
alter table public.requirement_progress enable row level security;
alter table public.requirement_evidence enable row level security;
alter table public.honors enable row level security;
alter table public.honor_requirements enable row level security;
alter table public.pathfinder_honors enable row level security;
alter table public.attendance_sessions enable row level security;
alter table public.attendance_records enable row level security;
alter table public.activities enable row level security;
alter table public.audit_logs enable row level security;

-- Club members can read their own club; only managers can modify club settings.
create policy "club members read own club" on public.clubs for select
using (id = public.current_club_id());
create policy "club managers update own club" on public.clubs for update
using (id = public.current_club_id() and public.is_club_manager())
with check (id = public.current_club_id() and public.is_club_manager());

create policy "users read profiles in own club" on public.profiles for select
using (id = auth.uid() or club_id = public.current_club_id());
create policy "users update own profile" on public.profiles for update
using (id = auth.uid()) with check (id = auth.uid() and club_id = public.current_club_id());
create policy "managers manage club profiles" on public.profiles for all
using (club_id = public.current_club_id() and public.is_club_manager())
with check (club_id = public.current_club_id() and public.is_club_manager());

create policy "club members read units" on public.units for select
using (club_id = public.current_club_id());
create policy "managers manage units" on public.units for all
using (club_id = public.current_club_id() and public.is_club_manager())
with check (club_id = public.current_club_id() and public.is_club_manager());
create policy "counselors update assigned unit" on public.units for update
using (counselor_profile_id = auth.uid() or assistant_counselor_profile_id = auth.uid())
with check (counselor_profile_id = auth.uid() or assistant_counselor_profile_id = auth.uid());

create policy "club staff read pathfinders" on public.pathfinders for select
using (club_id = public.current_club_id());
create policy "managers manage pathfinders" on public.pathfinders for all
using (club_id = public.current_club_id() and public.is_club_manager())
with check (club_id = public.current_club_id() and public.is_club_manager());
create policy "counselors read own unit pathfinders" on public.pathfinders for select
using (club_id = public.current_club_id() and unit_id in (
  select id from public.units where counselor_profile_id = auth.uid() or assistant_counselor_profile_id = auth.uid()
));

-- Class catalog is readable by authenticated club users. Only managers edit the catalog.
create policy "authenticated read classes" on public.classes for select using (auth.uid() is not null);
create policy "managers manage classes" on public.classes for all
using (public.is_club_manager()) with check (public.is_club_manager());
create policy "authenticated read class sections" on public.class_sections for select using (auth.uid() is not null);
create policy "managers manage class sections" on public.class_sections for all
using (public.is_club_manager()) with check (public.is_club_manager());
create policy "authenticated read requirements" on public.class_requirements for select using (auth.uid() is not null);
create policy "managers manage requirements" on public.class_requirements for all
using (public.is_club_manager()) with check (public.is_club_manager());

create policy "club staff read class assignments" on public.pathfinder_classes for select
using (exists(select 1 from public.pathfinders p where p.id=pathfinder_id and p.club_id=public.current_club_id()));
create policy "managers assign classes" on public.pathfinder_classes for all
using (public.is_club_manager() and exists(select 1 from public.pathfinders p where p.id=pathfinder_id and p.club_id=public.current_club_id()))
with check (public.is_club_manager() and exists(select 1 from public.pathfinders p where p.id=pathfinder_id and p.club_id=public.current_club_id()));

create policy "club staff read progress" on public.requirement_progress for select
using (exists(select 1 from public.pathfinder_classes pc join public.pathfinders p on p.id=pc.pathfinder_id where pc.id=pathfinder_class_id and p.club_id=public.current_club_id()));
create policy "instructors and managers update progress" on public.requirement_progress for all
using (
  public.is_club_manager() or evaluated_by = auth.uid() or
  exists(select 1 from public.pathfinder_classes pc where pc.id=pathfinder_class_id and pc.instructor_profile_id=auth.uid())
)
with check (
  public.is_club_manager() or evaluated_by = auth.uid() or
  exists(select 1 from public.pathfinder_classes pc where pc.id=pathfinder_class_id and pc.instructor_profile_id=auth.uid())
);

create policy "staff read evidence" on public.requirement_evidence for select
using (exists(select 1 from public.requirement_progress rp join public.pathfinder_classes pc on pc.id=rp.pathfinder_class_id join public.pathfinders p on p.id=pc.pathfinder_id where rp.id=progress_id and p.club_id=public.current_club_id()));
create policy "authenticated upload evidence" on public.requirement_evidence for insert
with check (uploaded_by = auth.uid());

create policy "authenticated read honors" on public.honors for select using (auth.uid() is not null);
create policy "managers manage honors" on public.honors for all using (public.is_club_manager()) with check (public.is_club_manager());
create policy "authenticated read honor requirements" on public.honor_requirements for select using (auth.uid() is not null);
create policy "managers manage honor requirements" on public.honor_requirements for all using (public.is_club_manager()) with check (public.is_club_manager());
create policy "club staff read member honors" on public.pathfinder_honors for select
using (exists(select 1 from public.pathfinders p where p.id=pathfinder_id and p.club_id=public.current_club_id()));
create policy "managers and assigned instructors manage honors" on public.pathfinder_honors for all
using (public.is_club_manager() or instructor_profile_id=auth.uid())
with check (public.is_club_manager() or instructor_profile_id=auth.uid());

create policy "club members read attendance sessions" on public.attendance_sessions for select
using (club_id=public.current_club_id());
create policy "staff manage attendance sessions" on public.attendance_sessions for all
using (club_id=public.current_club_id() and (public.is_club_manager() or created_by=auth.uid()))
with check (club_id=public.current_club_id() and (public.is_club_manager() or created_by=auth.uid()));
create policy "club members read attendance records" on public.attendance_records for select
using (exists(select 1 from public.attendance_sessions s where s.id=session_id and s.club_id=public.current_club_id()));
create policy "staff manage attendance records" on public.attendance_records for all
using (exists(select 1 from public.attendance_sessions s where s.id=session_id and s.club_id=public.current_club_id() and (public.is_club_manager() or s.created_by=auth.uid())))
with check (exists(select 1 from public.attendance_sessions s where s.id=session_id and s.club_id=public.current_club_id() and (public.is_club_manager() or s.created_by=auth.uid())));

create policy "club members read activities" on public.activities for select
using (club_id=public.current_club_id());
create policy "managers manage activities" on public.activities for all
using (club_id=public.current_club_id() and public.is_club_manager())
with check (club_id=public.current_club_id() and public.is_club_manager());

create policy "managers read audit logs" on public.audit_logs for select
using (club_id=public.current_club_id() and public.is_club_manager());
create policy "authenticated create audit logs" on public.audit_logs for insert
with check (club_id=public.current_club_id() and actor_profile_id=auth.uid());

-- Seed the six regular and six advanced classes. Requirements must be imported
-- from the current official manuals; no requirements are fabricated here.
insert into public.classes(name,category) values
('Amigo','regular'),('Companheiro','regular'),('Pesquisador','regular'),
('Pioneiro','regular'),('Excursionista','regular'),('Guia','regular'),
('Amigo da Natureza','advanced'),('Companheiro de Excursionismo','advanced'),
('Pesquisador de Campo e Bosque','advanced'),('Pioneiro de Novas Fronteiras','advanced'),
('Excursionista na Mata','advanced'),('Guia de Exploração','advanced')
on conflict(name) do nothing;
