-- 0005_subjects_and_assignments.sql
-- Tujuan: mata pelajaran, penugasan guru, dan tujuan pembelajaran.
-- Bergantung pada: 0003, 0004

begin;

create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  name text not null,
  description text,
  curriculum_id uuid references public.curricula(id) on delete restrict,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint subjects_code_uniq unique (code)
);

create index if not exists subjects_curriculum_id_idx on public.subjects (curriculum_id);

create table if not exists public.teacher_assignments (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.teachers(id) on delete restrict,
  class_id uuid not null references public.classes(id) on delete restrict,
  subject_id uuid not null references public.subjects(id) on delete restrict,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  semester_id uuid not null references public.semesters(id) on delete restrict,
  assignment_status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint teacher_assignments_status_chk check (assignment_status in ('active', 'inactive')),
  constraint teacher_assignments_unique_uniq unique (teacher_id, class_id, subject_id, semester_id)
);

create index if not exists teacher_assignments_teacher_id_idx on public.teacher_assignments (teacher_id);
create index if not exists teacher_assignments_class_id_idx on public.teacher_assignments (class_id);
create index if not exists teacher_assignments_subject_id_idx on public.teacher_assignments (subject_id);
create index if not exists teacher_assignments_semester_id_idx on public.teacher_assignments (semester_id);
create index if not exists teacher_assignments_academic_year_id_idx on public.teacher_assignments (academic_year_id);

comment on table public.teacher_assignments is 'Penugasan guru per kelas-mapel-semester. Validasi semester milik tahun ajaran yang sama ditegakkan oleh trigger.';

create table if not exists public.learning_objectives (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete restrict,
  curriculum_id uuid references public.curricula(id) on delete restrict,
  education_level_id uuid references public.education_levels(id) on delete restrict,
  semester_id uuid references public.semesters(id) on delete restrict,
  code text not null,
  description text not null,
  sequence smallint not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint learning_objectives_subject_code_uniq unique (subject_id, code)
);

create index if not exists learning_objectives_subject_id_idx on public.learning_objectives (subject_id);
create index if not exists learning_objectives_semester_id_idx on public.learning_objectives (semester_id);

commit;
