-- 0004_people_and_membership.sql
-- Tujuan: data siswa, guru, wali, relasi akun-guru, dan keanggotaan kelas.
-- Bergantung pada: 0002, 0003

begin;

create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  student_number text,
  nisn text,
  full_name text not null,
  gender text,
  birth_place text,
  birth_date date,
  address text,
  admission_year smallint,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint students_gender_chk check (gender in ('male', 'female') or gender is null),
  constraint students_admission_year_chk check (admission_year is null or (admission_year >= 1900 and admission_year <= 2100))
);

-- Unique hanya saat nilai ada (menghindari konflik NULL ganda).
create unique index if not exists students_student_number_uniq on public.students (student_number) where student_number is not null;
create unique index if not exists students_nisn_uniq on public.students (nisn) where nisn is not null;
create index if not exists students_full_name_idx on public.students (full_name);
create index if not exists students_is_active_idx on public.students (is_active);

comment on table public.students is 'Data master siswa. NISN/nomor induk unik bila terisi (NEEDS_CONFIRMATION: daftar field wajib final).';

create table if not exists public.teachers (
  id uuid primary key default gen_random_uuid(),
  employee_number text,
  full_name text not null,
  email text,
  phone text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists teachers_employee_number_uniq on public.teachers (employee_number) where employee_number is not null;
create index if not exists teachers_full_name_idx on public.teachers (full_name);

comment on table public.teachers is 'Data master guru.';

-- Sekarang FK yang tertunda bisa dipasang.
alter table public.school_settings
  drop constraint if exists school_settings_principal_teacher_id_fkey;
alter table public.school_settings
  add constraint school_settings_principal_teacher_id_fkey
  foreign key (principal_teacher_id) references public.teachers(id) on delete set null;

alter table public.classes
  drop constraint if exists classes_homeroom_teacher_id_fkey;
alter table public.classes
  add constraint classes_homeroom_teacher_id_fkey
  foreign key (homeroom_teacher_id) references public.teachers(id) on delete set null;

create table if not exists public.teacher_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  teacher_id uuid not null references public.teachers(id) on delete cascade,
  is_primary boolean not null default true,
  created_at timestamptz not null default now(),
  constraint teacher_profiles_user_teacher_uniq unique (user_id, teacher_id)
);

-- Satu akun hanya punya satu profil guru utama.
create unique index if not exists teacher_profiles_one_primary_per_user_idx
  on public.teacher_profiles (user_id)
  where is_primary = true;

create index if not exists teacher_profiles_user_id_idx on public.teacher_profiles (user_id);
create index if not exists teacher_profiles_teacher_id_idx on public.teacher_profiles (teacher_id);

comment on table public.teacher_profiles is 'Relasi akun aplikasi ke data guru.';

create table if not exists public.guardians (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  relationship text,
  phone text,
  address text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.student_guardians (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  guardian_id uuid not null references public.guardians(id) on delete cascade,
  is_primary boolean not null default false,
  notes text,
  created_at timestamptz not null default now(),
  constraint student_guardians_student_guardian_uniq unique (student_id, guardian_id)
);

create index if not exists student_guardians_student_id_idx on public.student_guardians (student_id);
create index if not exists student_guardians_guardian_id_idx on public.student_guardians (guardian_id);

create table if not exists public.class_memberships (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete restrict,
  class_id uuid not null references public.classes(id) on delete restrict,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  membership_status text not null default 'active',
  start_date date,
  end_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint class_memberships_status_chk check (membership_status in ('active', 'moved', 'graduated', 'inactive')),
  constraint class_memberships_date_chk check (end_date is null or start_date is null or start_date <= end_date)
);

-- Default aman: satu siswa satu kelas per tahun pelajaran. (NEEDS_CONFIRMATION jika pindah kelas >1x)
create unique index if not exists class_memberships_student_year_uniq
  on public.class_memberships (student_id, academic_year_id);

create index if not exists class_memberships_class_id_idx on public.class_memberships (class_id);
create index if not exists class_memberships_academic_year_id_idx on public.class_memberships (academic_year_id);
create index if not exists classes_homeroom_teacher_id_idx on public.classes (homeroom_teacher_id);

commit;
