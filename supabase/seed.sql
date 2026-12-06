-- seed.sql
-- Data awal/referensi non-produksi untuk E-Rapor SMK.
-- Aman dijalankan berulang (idempotent) untuk data referensi.
-- TIDAK berisi password, token, atau data pribadi nyata.

begin;

-- Roles (sesuai PRD/Database Design)
insert into public.roles (id, code, name, description, is_system)
values
  ('10000000-0000-0000-0000-000000000001', 'super_admin', 'Super Admin', 'Administrasi sistem dan konfigurasi penuh', true),
  ('10000000-0000-0000-0000-000000000002', 'teacher', 'Guru', 'Guru mata pelajaran sesuai penugasan', true),
  ('10000000-0000-0000-0000-000000000003', 'homeroom_teacher', 'Wali Kelas', 'Wali kelas untuk kelas binaan', true),
  ('10000000-0000-0000-0000-000000000004', 'principal', 'Kepala Sekolah', 'Persetujuan dan pemantauan rapor', true)
on conflict (code) do update
set name = excluded.name,
    description = excluded.description,
    is_system = excluded.is_system;

-- Permissions (contoh minimal; NEEDS_CONFIRMATION untuk matriks final)
insert into public.permissions (id, code, module, action, description)
values
  ('20000000-0000-0000-0000-000000000001', 'settings.manage', 'settings', 'manage', 'Kelola pengaturan sekolah'),
  ('20000000-0000-0000-0000-000000000002', 'users.manage', 'users', 'manage', 'Kelola pengguna dan role'),
  ('20000000-0000-0000-0000-000000000003', 'students.read', 'students', 'read', 'Lihat data siswa'),
  ('20000000-0000-0000-0000-000000000004', 'students.manage', 'students', 'manage', 'Kelola data siswa'),
  ('20000000-0000-0000-0000-000000000005', 'grades.read', 'grades', 'read', 'Lihat nilai'),
  ('20000000-0000-0000-0000-000000000006', 'grades.manage_assigned', 'grades', 'manage_assigned', 'Kelola nilai pada penugasan sendiri'),
  ('20000000-0000-0000-0000-000000000007', 'grades.submit', 'grades', 'submit', 'Ajukan nilai'),
  ('20000000-0000-0000-0000-000000000008', 'reports.review_class', 'reports', 'review_class', 'Review rapor kelas binaan'),
  ('20000000-0000-0000-0000-000000000009', 'reports.approve', 'reports', 'approve', 'Setujui rapor'),
  ('20000000-0000-0000-0000-000000000010', 'reports.finalize', 'reports', 'finalize', 'Finalisasi rapor'),
  ('20000000-0000-0000-0000-000000000011', 'audit.read', 'audit', 'read', 'Lihat audit log')
on conflict (code) do update
set module = excluded.module,
    action = excluded.action,
    description = excluded.description;

-- Role-permission mapping (minimal)
-- Super admin: semua permission contoh
insert into public.role_permissions (role_id, permission_id)
select '10000000-0000-0000-0000-000000000001'::uuid, p.id
from public.permissions p
on conflict (role_id, permission_id) do nothing;

-- Teacher
insert into public.role_permissions (role_id, permission_id)
select '10000000-0000-0000-0000-000000000002'::uuid, p.id
from public.permissions p
where p.code in ('students.read','grades.read','grades.manage_assigned','grades.submit')
on conflict (role_id, permission_id) do nothing;

-- Homeroom teacher
insert into public.role_permissions (role_id, permission_id)
select '10000000-0000-0000-0000-000000000003'::uuid, p.id
from public.permissions p
where p.code in ('students.read','grades.read','grades.submit','reports.review_class')
on conflict (role_id, permission_id) do nothing;

-- Principal
insert into public.role_permissions (role_id, permission_id)
select '10000000-0000-0000-0000-000000000004'::uuid, p.id
from public.permissions p
where p.code in ('students.read','grades.read','reports.approve','reports.finalize','audit.read')
on conflict (role_id, permission_id) do nothing;

-- Dimensi profil lulusan (data referensi awal, dapat diubah sekolah; NEEDS_CONFIRMATION label/kebijakan final)
insert into public.graduate_dimensions (id, code, name, description, sequence, is_active)
values
  ('30000000-0000-0000-0000-000000000001', 'D1', 'Keimanan dan Ketakwaan', 'Dimensi profil lulusan 1', 1, true),
  ('30000000-0000-0000-0000-000000000002', 'D2', 'Kewargaan', 'Dimensi profil lulusan 2', 2, true),
  ('30000000-0000-0000-0000-000000000003', 'D3', 'Penalaran Kritis', 'Dimensi profil lulusan 3', 3, true),
  ('30000000-0000-0000-0000-000000000004', 'D4', 'Kreativitas', 'Dimensi profil lulusan 4', 4, true),
  ('30000000-0000-0000-0000-000000000005', 'D5', 'Kolaborasi', 'Dimensi profil lulusan 5', 5, true),
  ('30000000-0000-0000-0000-000000000006', 'D6', 'Kemandirian', 'Dimensi profil lulusan 6', 6, true),
  ('30000000-0000-0000-0000-000000000007', 'D7', 'Kesehatan', 'Dimensi profil lulusan 7', 7, true),
  ('30000000-0000-0000-0000-000000000008', 'D8', 'Komunikasi', 'Dimensi profil lulusan 8', 8, true)
on conflict (code) do update
set name = excluded.name,
    description = excluded.description,
    sequence = excluded.sequence,
    is_active = excluded.is_active;

-- Contoh data non-produksi (aman)
insert into public.school_settings (id, singleton_key, school_name, npsn, address)
values ('40000000-0000-0000-0000-000000000001', true, 'SMK Contoh', '00000000', 'Alamat sekolah contoh')
on conflict (singleton_key) do update
set school_name = excluded.school_name,
    npsn = excluded.npsn,
    address = excluded.address;

insert into public.academic_years (id, name, start_date, end_date, is_active)
values ('50000000-0000-0000-0000-000000000001', '2025/2026', '2025-07-01', '2026-06-30', true)
on conflict (name) do update
set start_date = excluded.start_date,
    end_date = excluded.end_date,
    is_active = excluded.is_active;

insert into public.semesters (id, academic_year_id, name, semester_number, start_date, end_date, is_active)
values
  ('60000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', 'Ganjil', 1, '2025-07-01', '2025-12-31', true),
  ('60000000-0000-0000-0000-000000000002', '50000000-0000-0000-0000-000000000001', 'Genap', 2, '2026-01-01', '2026-06-30', false)
on conflict (academic_year_id, semester_number) do update
set name = excluded.name,
    start_date = excluded.start_date,
    end_date = excluded.end_date,
    is_active = excluded.is_active;

commit;
