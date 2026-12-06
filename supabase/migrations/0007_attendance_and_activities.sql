-- 0007_attendance_and_activities.sql
-- Tujuan: kehadiran, ekstrakurikuler, dimensi profil lulusan, dan kokurikuler.
-- Bergantung pada: 0003, 0004, 0005

begin;

create table if not exists public.attendance_records (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete restrict,
  class_id uuid not null references public.classes(id) on delete restrict,
  semester_id uuid not null references public.semesters(id) on delete restrict,
  sick_count integer not null default 0,
  permission_count integer not null default 0,
  unexcused_count integer not null default 0,
  source text not null default 'manual',
  notes text,
  recorded_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint attendance_records_counts_chk check (sick_count >= 0 and permission_count >= 0 and unexcused_count >= 0),
  constraint attendance_records_source_chk check (source in ('manual', 'import')),
  constraint attendance_records_student_semester_uniq unique (student_id, semester_id)
);

create index if not exists attendance_records_class_id_idx on public.attendance_records (class_id);
create index if not exists attendance_records_semester_id_idx on public.attendance_records (semester_id);
comment on table public.attendance_records is 'Rekap kehadiran per siswa per semester (default aman). NEEDS_CONFIRMATION jika perlu presensi harian.';

create table if not exists public.extracurricular_activities (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  supervisor_teacher_id uuid references public.teachers(id) on delete set null,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists extracurricular_activities_year_idx on public.extracurricular_activities (academic_year_id);

create table if not exists public.extracurricular_memberships (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.extracurricular_activities(id) on delete restrict,
  student_id uuid not null references public.students(id) on delete restrict,
  predicate text,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint extracurricular_memberships_uniq unique (activity_id, student_id)
);

create index if not exists extracurricular_memberships_student_id_idx on public.extracurricular_memberships (student_id);

create table if not exists public.graduate_dimensions (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  name text not null,
  description text,
  sequence smallint not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint graduate_dimensions_code_uniq unique (code)
);

create table if not exists public.graduate_dimension_indicators (
  id uuid primary key default gen_random_uuid(),
  dimension_id uuid not null references public.graduate_dimensions(id) on delete cascade,
  code text not null,
  description text not null,
  sequence smallint not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint graduate_dimension_indicators_uniq unique (dimension_id, code)
);

create index if not exists graduate_dimension_indicators_dimension_id_idx on public.graduate_dimension_indicators (dimension_id);

create table if not exists public.co_curricular_activities (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  start_date date,
  end_date date,
  responsible_teacher_id uuid references public.teachers(id) on delete set null,
  status text not null default 'planned',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint co_curricular_activities_status_chk check (status in ('planned', 'ongoing', 'completed', 'cancelled')),
  constraint co_curricular_activities_date_chk check (end_date is null or start_date is null or start_date <= end_date)
);

create index if not exists co_curricular_activities_year_idx on public.co_curricular_activities (academic_year_id);

create table if not exists public.co_curricular_participants (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.co_curricular_activities(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete restrict,
  class_id uuid references public.classes(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint co_curricular_participants_uniq unique (activity_id, student_id)
);

create index if not exists co_curricular_participants_student_id_idx on public.co_curricular_participants (student_id);

create table if not exists public.co_curricular_results (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.co_curricular_activities(id) on delete restrict,
  student_id uuid not null references public.students(id) on delete restrict,
  dimension_id uuid not null references public.graduate_dimensions(id) on delete restrict,
  indicator_id uuid references public.graduate_dimension_indicators(id) on delete set null,
  achievement_description text,
  predicate text,
  assessed_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists co_curricular_results_activity_id_idx on public.co_curricular_results (activity_id);
create index if not exists co_curricular_results_student_id_idx on public.co_curricular_results (student_id);

commit;
