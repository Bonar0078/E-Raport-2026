-- 0003_school_and_academic.sql
-- Tujuan: identitas sekolah dan struktur akademik dasar.
-- Bergantung pada: 0002_identity_and_access.sql

begin;

create table if not exists public.school_settings (
  id uuid primary key default gen_random_uuid(),
  singleton_key boolean not null default true,
  school_name text not null,
  npsn text,
  address text,
  phone text,
  email text,
  logo_path text,
  principal_teacher_id uuid, -- FK ditambahkan setelah tabel teachers dibuat (0004)
  document_settings jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint school_settings_singleton_uniq unique (singleton_key),
  constraint school_settings_singleton_chk check (singleton_key = true)
);

comment on table public.school_settings is 'Konfigurasi identitas sekolah tunggal (single school).';

create table if not exists public.academic_years (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  start_date date not null,
  end_date date not null,
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint academic_years_name_uniq unique (name),
  constraint academic_years_date_chk check (start_date <= end_date)
);

create unique index if not exists academic_years_one_active_idx
  on public.academic_years (is_active)
  where is_active = true;

comment on table public.academic_years is 'Tahun pelajaran. Maksimal satu yang aktif.';

create table if not exists public.semesters (
  id uuid primary key default gen_random_uuid(),
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  name text not null,
  semester_number smallint not null,
  start_date date not null,
  end_date date not null,
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint semesters_year_number_uniq unique (academic_year_id, semester_number),
  constraint semesters_number_chk check (semester_number in (1, 2)),
  constraint semesters_date_chk check (start_date <= end_date)
);

create unique index if not exists semesters_one_active_idx
  on public.semesters (is_active)
  where is_active = true;

comment on table public.semesters is 'Semester per tahun pelajaran. Maksimal satu yang aktif.';

create table if not exists public.curricula (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  name text not null,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint curricula_code_uniq unique (code)
);

create table if not exists public.education_levels (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  name text not null,
  sequence smallint not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint education_levels_code_uniq unique (code)
);

create table if not exists public.study_programs (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  name text not null,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint study_programs_code_uniq unique (code)
);

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  grade_level_id uuid not null references public.education_levels(id) on delete restrict,
  study_program_id uuid references public.study_programs(id) on delete restrict,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  homeroom_teacher_id uuid, -- FK ditambahkan setelah tabel teachers dibuat (0004)
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint classes_year_name_uniq unique (academic_year_id, name)
);

create index if not exists semesters_academic_year_id_idx on public.semesters (academic_year_id);
create index if not exists classes_academic_year_id_idx on public.classes (academic_year_id);
create index if not exists classes_grade_level_id_idx on public.classes (grade_level_id);
create index if not exists classes_study_program_id_idx on public.classes (study_program_id);

commit;
