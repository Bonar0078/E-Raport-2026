-- 0008_internship_and_competencies.sql
-- Tujuan: PKL (mitra, penempatan, jurnal, penilaian) dan kompetensi kejuruan.
-- Bergantung pada: 0003, 0004, 0005

begin;

create table if not exists public.industry_partners (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text,
  contact_name text,
  contact_phone text,
  email text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.internship_placements (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete restrict,
  industry_partner_id uuid not null references public.industry_partners(id) on delete restrict,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  start_date date,
  end_date date,
  school_supervisor_id uuid references public.teachers(id) on delete set null,
  industry_supervisor_name text,
  industry_supervisor_contact text,
  placement_status text not null default 'planned',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint internship_placements_status_chk check (placement_status in ('planned', 'ongoing', 'completed', 'cancelled')),
  constraint internship_placements_date_chk check (end_date is null or start_date is null or start_date <= end_date)
);

create index if not exists internship_placements_student_id_idx on public.internship_placements (student_id);
create index if not exists internship_placements_partner_id_idx on public.internship_placements (industry_partner_id);
create index if not exists internship_placements_year_id_idx on public.internship_placements (academic_year_id);

comment on table public.internship_placements is 'Penempatan PKL. Akun pembimbing industri belum dimodelkan (NEEDS_CONFIRMATION).';

create table if not exists public.internship_journals (
  id uuid primary key default gen_random_uuid(),
  placement_id uuid not null references public.internship_placements(id) on delete cascade,
  activity_date date not null,
  activity_description text not null,
  learning_outcome text,
  verification_status text not null default 'pending',
  verified_by uuid references public.profiles(id) on delete set null,
  verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint internship_journals_verification_chk check (verification_status in ('pending', 'verified', 'rejected'))
);

create index if not exists internship_journals_placement_id_idx on public.internship_journals (placement_id);

create table if not exists public.internship_assessments (
  id uuid primary key default gen_random_uuid(),
  placement_id uuid not null references public.internship_placements(id) on delete cascade,
  assessor_type text not null default 'school_supervisor',
  assessor_name text,
  assessor_user_id uuid references public.profiles(id) on delete set null,
  assessment_data jsonb not null default '{}'::jsonb,
  final_score numeric(6,2),
  description text,
  assessed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint internship_assessments_assessor_type_chk check (assessor_type in ('school_supervisor', 'industry_supervisor', 'other')),
  constraint internship_assessments_score_chk check (final_score is null or final_score >= 0)
);

create index if not exists internship_assessments_placement_id_idx on public.internship_assessments (placement_id);

create table if not exists public.vocational_competencies (
  id uuid primary key default gen_random_uuid(),
  study_program_id uuid references public.study_programs(id) on delete restrict,
  code text not null,
  name text not null,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint vocational_competencies_code_uniq unique (code)
);

create index if not exists vocational_competencies_program_id_idx on public.vocational_competencies (study_program_id);

create table if not exists public.competency_elements (
  id uuid primary key default gen_random_uuid(),
  competency_id uuid not null references public.vocational_competencies(id) on delete cascade,
  code text not null,
  name text not null,
  description text,
  sequence smallint not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint competency_elements_uniq unique (competency_id, code)
);

create index if not exists competency_elements_competency_id_idx on public.competency_elements (competency_id);

create table if not exists public.competency_criteria (
  id uuid primary key default gen_random_uuid(),
  element_id uuid not null references public.competency_elements(id) on delete cascade,
  code text not null,
  description text not null,
  sequence smallint not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint competency_criteria_uniq unique (element_id, code)
);

create index if not exists competency_criteria_element_id_idx on public.competency_criteria (element_id);

create table if not exists public.competency_assessments (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete restrict,
  class_id uuid not null references public.classes(id) on delete restrict,
  semester_id uuid not null references public.semesters(id) on delete restrict,
  criterion_id uuid not null references public.competency_criteria(id) on delete restrict,
  assessment_type text not null default 'practice',
  score numeric(6,2),
  description text,
  assessed_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint competency_assessments_type_chk check (assessment_type in ('practice', 'project', 'product', 'portfolio', 'other')),
  constraint competency_assessments_score_chk check (score is null or score >= 0)
);

create index if not exists competency_assessments_student_id_idx on public.competency_assessments (student_id);
create index if not exists competency_assessments_class_id_idx on public.competency_assessments (class_id);
create index if not exists competency_assessments_semester_id_idx on public.competency_assessments (semester_id);
create index if not exists competency_assessments_criterion_id_idx on public.competency_assessments (criterion_id);

commit;
