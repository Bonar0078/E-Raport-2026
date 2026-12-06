-- seed_master_demo.sql
-- Tujuan: data demo master (tahun ajaran/semester/kelas/mapel/siswa/penugasan/skema penilaian)
-- agar modul dashboard/siswa/input-nilai bisa diuji.
-- AMAN: idempotent, tanpa data pribadi nyata, tanpa password/token.
--
-- Jalankan SETELAH:
-- 1) migration 0001-0013
-- 2) supabase/seed.sql
-- 3) supabase/seed_test_accounts.sql (opsional tapi disarankan untuk uji role)

begin;

-- Tahun ajaran & semester (selaras dengan seed utama)
insert into public.academic_years (id, name, start_date, end_date, is_active)
values ('50000000-0000-0000-0000-000000000001', '2025/2026', '2025-07-01', '2026-06-30', true)
on conflict (name) do update
set start_date = excluded.start_date,
    end_date = excluded.end_date,
    is_active = excluded.is_active;

insert into public.semesters (id, academic_year_id, name, semester_number, start_date, end_date, is_active)
values
  ('60000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', 'Ganjil', 1, '2025-07-01', '2025-12-31', true),
  ('60000000-0000-0000-0000-000000000002', '50000000-0000-0000-0000-000000000001', 'Genap',  2, '2026-01-01', '2026-06-30', false)
on conflict (academic_year_id, semester_number) do update
set name = excluded.name,
    start_date = excluded.start_date,
    end_date = excluded.end_date,
    is_active = excluded.is_active;

-- Tingkat & program studi
insert into public.education_levels (id, code, name, sequence)
values
  ('51000000-0000-0000-0000-000000000010', 'X',  'Kelas X', 10),
  ('51000000-0000-0000-0000-000000000011', 'XI', 'Kelas XI', 11),
  ('51000000-0000-0000-0000-000000000012', 'XII','Kelas XII', 12)
on conflict (code) do update
set name = excluded.name,
    sequence = excluded.sequence;

insert into public.study_programs (id, code, name, description, is_active)
values
  ('52000000-0000-0000-0000-000000000001', 'RPL', 'Rekayasa Perangkat Lunak', 'Program keahlian contoh', true),
  ('52000000-0000-0000-0000-000000000002', 'TKJ', 'Teknik Komputer dan Jaringan', 'Program keahlian contoh', true)
on conflict (code) do update
set name = excluded.name,
    description = excluded.description,
    is_active = excluded.is_active;

-- Guru (pastikan ada; seed_test_accounts juga membuat 3 ini)
insert into public.teachers (id, employee_number, full_name, email, phone, is_active)
values
  ('70000000-0000-0000-0000-000000000001', 'GTK-001', 'Guru Contoh',           'guru@erapor.test',      null, true),
  ('70000000-0000-0000-0000-000000000002', 'GTK-002', 'Wali Kelas Contoh',     'walikelas@erapor.test', null, true),
  ('70000000-0000-0000-0000-000000000003', 'GTK-003', 'Kepala Sekolah Contoh', 'kepsek@erapor.test',    null, true)
on conflict (id) do update
set employee_number = excluded.employee_number,
    full_name = excluded.full_name,
    email = excluded.email,
    is_active = excluded.is_active;

-- Kelas (wali kelas = Wali Kelas Contoh)
insert into public.classes (id, name, grade_level_id, study_program_id, academic_year_id, homeroom_teacher_id, is_active)
values
  ('53000000-0000-0000-0000-000000000001', 'X RPL 1', '51000000-0000-0000-0000-000000000010', '52000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', '70000000-0000-0000-0000-000000000002', true),
  ('53000000-0000-0000-0000-000000000002', 'X TKJ 1', '51000000-0000-0000-0000-000000000010', '52000000-0000-0000-0000-000000000002', '50000000-0000-0000-0000-000000000001', null, true)
on conflict (academic_year_id, name) do update
set grade_level_id = excluded.grade_level_id,
    study_program_id = excluded.study_program_id,
    homeroom_teacher_id = excluded.homeroom_teacher_id,
    is_active = excluded.is_active;

-- Siswa contoh
insert into public.students (id, student_number, nisn, full_name, gender, is_active)
values
  ('80000000-0000-0000-0000-000000000001', '2025001', '0000000001', 'Siswa Contoh 1', 'male', true),
  ('80000000-0000-0000-0000-000000000002', '2025002', '0000000002', 'Siswa Contoh 2', 'female', true),
  ('80000000-0000-0000-0000-000000000003', '2025003', '0000000003', 'Siswa Contoh 3', 'male', true)
on conflict (id) do update
set student_number = excluded.student_number,
    nisn = excluded.nisn,
    full_name = excluded.full_name,
    gender = excluded.gender,
    is_active = excluded.is_active;

-- Keanggotaan kelas (1 siswa per tahun ajaran - default aman)
insert into public.class_memberships (id, student_id, class_id, academic_year_id, membership_status)
values
  ('81000000-0000-0000-0000-000000000001', '80000000-0000-0000-0000-000000000001', '53000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', 'active'),
  ('81000000-0000-0000-0000-000000000002', '80000000-0000-0000-0000-000000000002', '53000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', 'active'),
  ('81000000-0000-0000-0000-000000000003', '80000000-0000-0000-0000-000000000003', '53000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', 'active')
on conflict (id) do update
set class_id = excluded.class_id,
    membership_status = excluded.membership_status;

-- Mapel
insert into public.subjects (id, code, name, is_active)
values
  ('54000000-0000-0000-0000-000000000001', 'MAT-X', 'Matematika', true),
  ('54000000-0000-0000-0000-000000000002', 'BIND-X', 'Bahasa Indonesia', true),
  ('54000000-0000-0000-0000-000000000003', 'PPLG-X', 'Dasar Pemrograman', true)
on conflict (code) do update
set name = excluded.name,
    is_active = excluded.is_active;

-- Penugasan guru (agar halaman Input Nilai menampilkan data)
-- Guru Contoh mengajar Matematika & Dasar Pemrograman di X RPL 1 (Ganjil)
-- Wali Kelas Contoh mengajar Bahasa Indonesia di X RPL 1 (Ganjil)
insert into public.teacher_assignments (id, teacher_id, class_id, subject_id, academic_year_id, semester_id, assignment_status)
values
  ('55000000-0000-0000-0000-000000000001', '70000000-0000-0000-0000-000000000001', '53000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', '60000000-0000-0000-0000-000000000001', 'active'),
  ('55000000-0000-0000-0000-000000000002', '70000000-0000-0000-0000-000000000001', '53000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000003', '50000000-0000-0000-0000-000000000001', '60000000-0000-0000-0000-000000000001', 'active'),
  ('55000000-0000-0000-0000-000000000003', '70000000-0000-0000-0000-000000000002', '53000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000002', '50000000-0000-0000-0000-000000000001', '60000000-0000-0000-0000-000000000001', 'active')
on conflict (teacher_id, class_id, subject_id, semester_id) do update
set assignment_status = excluded.assignment_status,
    academic_year_id = excluded.academic_year_id;

-- Skema penilaian contoh (dasar modul penilaian tahap berikutnya)
insert into public.assessment_schemes (id, teacher_assignment_id, name, calculation_method, configuration, is_active)
values
  ('56000000-0000-0000-0000-000000000001', '55000000-0000-0000-0000-000000000001', 'Skema Matematika Ganjil', 'weighted', '{"note":"contoh"}'::jsonb, true)
on conflict (id) do update
set name = excluded.name,
    calculation_method = excluded.calculation_method,
    configuration = excluded.configuration,
    is_active = excluded.is_active;

insert into public.assessment_components (id, assessment_scheme_id, name, component_type, weight, maximum_score, sequence, is_required)
values
  ('57000000-0000-0000-0000-000000000001', '56000000-0000-0000-0000-000000000001', 'Formatif 1', 'score', 30, 100, 1, true),
  ('57000000-0000-0000-0000-000000000002', '56000000-0000-0000-0000-000000000001', 'Formatif 2', 'score', 30, 100, 2, true),
  ('57000000-0000-0000-0000-000000000003', '56000000-0000-0000-0000-000000000001', 'Sumatif',    'score', 40, 100, 3, true)
on conflict (id) do update
set name = excluded.name,
    component_type = excluded.component_type,
    weight = excluded.weight,
    maximum_score = excluded.maximum_score,
    sequence = excluded.sequence,
    is_required = excluded.is_required;

commit;

-- Verifikasi singkat:
-- select count(*) as students from public.students;
-- select count(*) as classes from public.classes;
-- select count(*) as assignments from public.teacher_assignments;
