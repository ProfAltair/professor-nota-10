-- PROFESSOR COMPLETO — esquema inicial Supabase (PostgreSQL)
-- Execute no SQL Editor do projeto Supabase após revisar as políticas.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null default 'teacher' check (role in ('teacher','school_admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.schools (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  school_id uuid references public.schools(id) on delete set null,
  grade text not null,
  shift text,
  subject text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.materials (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  class_id uuid references public.classes(id) on delete set null,
  title text not null,
  material_type text not null check (material_type in ('plan','exam','adapted_activity','activity')),
  subject text not null,
  grade text not null,
  content text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.curriculum_skills (
  id uuid primary key default gen_random_uuid(),
  source text not null,
  stage text not null,
  grade text not null,
  subject text not null,
  skill_code text not null,
  skill_description text not null,
  knowledge_object text,
  source_document text,
  verified boolean not null default false,
  created_at timestamptz not null default now(),
  unique(source, skill_code, grade, subject)
);

alter table public.profiles enable row level security;
alter table public.schools enable row level security;
alter table public.classes enable row level security;
alter table public.materials enable row level security;
alter table public.curriculum_skills enable row level security;

create policy "profile read own" on public.profiles for select to authenticated using (id = auth.uid());
create policy "profile insert own" on public.profiles for insert to authenticated with check (id = auth.uid());
create policy "profile update own" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy "schools owner all" on public.schools for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "classes owner all" on public.classes for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "materials owner all" on public.materials for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

-- Habilidades curriculares validadas são públicas para leitura; somente administrador autorizado deve importar/alterar.
create policy "curriculum public read" on public.curriculum_skills for select to anon, authenticated using (verified = true);
