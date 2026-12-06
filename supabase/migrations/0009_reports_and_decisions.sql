-- 0009_reports_and_decisions.sql
-- Tujuan: rapor, catatan wali kelas, persetujuan, snapshot, sertifikat, penerimaan, kenaikan/kelulusan.
-- Bergantung pada: 0003, 0004, 0006

begin;

create table if not exists public.report_cards (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete restrict,
  class_id uuid not null references public.classes(id) on delete restrict,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  semester_id uuid not null references public.semesters(id) on delete restrict,
  status text not null default 'draft',
  current_version integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint report_cards_status_chk check (status in (
    'draft', 'submitted', 'returned_to_teacher', 'homeroom_review',
    'returned_to_homeroom', 'submitted_to_principal', 'approved', 'finalized', 'reopened'
  )),
  constraint report_cards_student_semester_uniq unique (student_id, semester_id)
);

create index if not exists report_cards_class_id_idx on public.report_cards (class_id);
create index if not exists report_cards_semester_id_idx on public.report_cards (semester_id);
create index if not exists report_cards_status_idx on public.report_cards (status);
comment on table public.report_cards is 'Rapor per siswa per semester. Status mengikuti workflow PRD.';

create table if not exists public.homeroom_notes (
  id uuid primary key default gen_random_uuid(),
  report_card_id uuid not null references public.report_cards(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete restrict,
  note text not null,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint homeroom_notes_report_card_uniq unique (report_card_id)
);

create index if not exists homeroom_notes_student_id_idx on public.homeroom_notes (student_id);

create table if not exists public.report_approvals (
  id uuid primary key default gen_random_uuid(),
  report_card_id uuid not null references public.report_cards(id) on delete cascade,
  stage text not null,
  action text not null,
  comment text,
  acted_by uuid not null references public.profiles(id) on delete restrict,
  acted_at timestamptz not null default now(),
  from_status text,
  to_status text,
  constraint report_approvals_stage_chk check (stage in ('teacher', 'homeroom_teacher', 'principal', 'system')),
  constraint report_approvals_action_chk check (action in ('submitted', 'approved', 'returned', 'rejected', 'finalized', 'reopened'))
);

create index if not exists report_approvals_report_card_id_idx on public.report_approvals (report_card_id);
create index if not exists report_approvals_acted_at_idx on public.report_approvals (acted_at desc);
comment on table public.report_approvals is 'Histori persetujuan rapor (append-only).';

create table if not exists public.report_snapshots (
  id uuid primary key default gen_random_uuid(),
  report_card_id uuid not null references public.report_cards(id) on delete restrict,
  version integer not null,
  snapshot_data jsonb not null,
  snapshot_hash text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  is_final boolean not null default true,
  constraint report_snapshots_report_version_uniq unique (report_card_id, version)
);

create index if not exists report_snapshots_report_card_id_idx on public.report_snapshots (report_card_id);
comment on table public.report_snapshots is 'Snapshot rapor final. Immutable secara kebijakan RLS/aplikasi normal.';

create table if not exists public.certificate_templates (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  template_config jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.certificates (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete restrict,
  template_id uuid references public.certificate_templates(id) on delete set null,
  title text not null,
  issued_at date not null default current_date,
  document_path text,
  issued_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists certificates_student_id_idx on public.certificates (student_id);

create table if not exists public.report_receipts (
  id uuid primary key default gen_random_uuid(),
  report_card_id uuid not null references public.report_cards(id) on delete restrict,
  recipient_name text not null,
  relationship text,
  received_at date,
  signature_path text,
  recorded_by uuid references public.profiles(id) on delete set null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists report_receipts_report_card_id_idx on public.report_receipts (report_card_id);

create table if not exists public.promotion_decisions (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete restrict,
  from_class_id uuid not null references public.classes(id) on delete restrict,
  to_class_id uuid references public.classes(id) on delete restrict,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  decision text not null,
  reason text,
  decided_by uuid references public.profiles(id) on delete set null,
  decided_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  constraint promotion_decisions_decision_chk check (decision in ('promoted', 'retained', 'pending', 'other'))
);

create index if not exists promotion_decisions_student_id_idx on public.promotion_decisions (student_id);
create index if not exists promotion_decisions_year_id_idx on public.promotion_decisions (academic_year_id);

create table if not exists public.graduation_decisions (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete restrict,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  decision text not null,
  criteria_snapshot jsonb not null default '{}'::jsonb,
  reason text,
  decided_by uuid references public.profiles(id) on delete set null,
  decided_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  constraint graduation_decisions_decision_chk check (decision in ('graduated', 'not_graduated', 'pending', 'other'))
);

create index if not exists graduation_decisions_student_id_idx on public.graduation_decisions (student_id);
create index if not exists graduation_decisions_year_id_idx on public.graduation_decisions (academic_year_id);

commit;
