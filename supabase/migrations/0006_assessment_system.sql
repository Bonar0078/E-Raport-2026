-- 0006_assessment_system.sql
-- Tujuan: skema penilaian, komponen, nilai siswa, pengajuan, dan histori nilai.
-- Bergantung pada: 0004, 0005

begin;

create table if not exists public.assessment_schemes (
  id uuid primary key default gen_random_uuid(),
  teacher_assignment_id uuid not null references public.teacher_assignments(id) on delete restrict,
  name text not null,
  calculation_method text not null default 'weighted',
  configuration jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint assessment_schemes_method_chk check (calculation_method in ('weighted', 'average', 'manual', 'custom'))
);

create index if not exists assessment_schemes_assignment_id_idx on public.assessment_schemes (teacher_assignment_id);
comment on table public.assessment_schemes is 'Skema penilaian per penugasan. configuration hanya parameter tervalidasi (tanpa kode bebas).';

create table if not exists public.assessment_components (
  id uuid primary key default gen_random_uuid(),
  assessment_scheme_id uuid not null references public.assessment_schemes(id) on delete restrict,
  learning_objective_id uuid references public.learning_objectives(id) on delete set null,
  name text not null,
  component_type text not null default 'score',
  weight numeric(6,2),
  maximum_score numeric(6,2) not null default 100,
  sequence smallint not null default 0,
  is_required boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint assessment_components_weight_chk check (weight is null or (weight >= 0 and weight <= 100)),
  constraint assessment_components_max_score_chk check (maximum_score > 0)
);

create index if not exists assessment_components_scheme_id_idx on public.assessment_components (assessment_scheme_id);
create index if not exists assessment_components_lo_id_idx on public.assessment_components (learning_objective_id);

create table if not exists public.student_assessments (
  id uuid primary key default gen_random_uuid(),
  assessment_component_id uuid not null references public.assessment_components(id) on delete restrict,
  student_id uuid not null references public.students(id) on delete restrict,
  score numeric(6,2),
  assessment_status text not null default 'not_assessed',
  description text,
  assessed_by uuid references public.profiles(id) on delete set null,
  assessed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint student_assessments_status_chk check (assessment_status in ('not_assessed', 'assessed', 'not_applicable', 'not_participating')),
  constraint student_assessments_score_nonneg_chk check (score is null or score >= 0),
  constraint student_assessments_component_student_uniq unique (assessment_component_id, student_id)
);

create index if not exists student_assessments_student_id_idx on public.student_assessments (student_id);
create index if not exists student_assessments_component_id_idx on public.student_assessments (assessment_component_id);
comment on table public.student_assessments is 'Nilai per komponen. score NULL berarti belum dinilai / tidak ada angka; bukan nol.';

create table if not exists public.grade_submissions (
  id uuid primary key default gen_random_uuid(),
  teacher_assignment_id uuid not null references public.teacher_assignments(id) on delete restrict,
  semester_id uuid not null references public.semesters(id) on delete restrict,
  status text not null default 'draft',
  submitted_by uuid references public.profiles(id) on delete set null,
  submitted_at timestamptz,
  reviewed_by uuid references public.profiles(id) on delete set null,
  reviewed_at timestamptz,
  review_comment text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint grade_submissions_status_chk check (status in ('draft', 'submitted', 'returned', 'approved')),
  constraint grade_submissions_assignment_semester_uniq unique (teacher_assignment_id, semester_id)
);

create index if not exists grade_submissions_teacher_assignment_id_idx on public.grade_submissions (teacher_assignment_id);
create index if not exists grade_submissions_semester_id_idx on public.grade_submissions (semester_id);

create table if not exists public.grade_histories (
  id uuid primary key default gen_random_uuid(),
  student_assessment_id uuid not null references public.student_assessments(id) on delete restrict,
  old_score numeric(6,2),
  new_score numeric(6,2),
  old_status text,
  new_status text,
  reason text,
  changed_by uuid references public.profiles(id) on delete set null,
  changed_at timestamptz not null default now(),
  constraint grade_histories_old_status_chk check (old_status is null or old_status in ('not_assessed', 'assessed', 'not_applicable', 'not_participating')),
  constraint grade_histories_new_status_chk check (new_status is null or new_status in ('not_assessed', 'assessed', 'not_applicable', 'not_participating'))
);

create index if not exists grade_histories_student_assessment_id_idx on public.grade_histories (student_assessment_id);
create index if not exists grade_histories_changed_at_idx on public.grade_histories (changed_at desc);
comment on table public.grade_histories is 'Histori perubahan nilai (append-only secara kebijakan RLS).';

commit;
