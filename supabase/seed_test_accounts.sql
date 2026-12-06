-- seed_test_accounts.sql
-- Tujuan: menautkan akun Auth (Supabase Auth) ke profiles/roles/teacher_profiles untuk uji 4 role PRD.
-- AMAN: idempotent. Tidak berisi password/token/secret.
--
-- CARA PAKAI (WAJIB urutan ini):
-- 1) Buat dulu user di Supabase Dashboard > Authentication > Users (email + password) dengan email berikut:
--      - admin@erapor.test        (Super Admin)
--      - guru@erapor.test         (Guru)
--      - walikelas@erapor.test    (Wali Kelas)  -> juga diberi role teacher agar bisa input nilai
--      - kepsek@erapor.test       (Kepala Sekolah)
-- 2) Jalankan file ini di Supabase SQL Editor (atau via CLI) SETELAH user Auth dibuat.
-- 3) Jalankan supabase/seed_master_demo.sql setelah ini.
--
-- Catatan:
-- - Script ini hanya memetakan user yang SUDAH ADA di auth.users (berdasarkan email).
-- - Jika email belum ada, baris terkait akan dilewati (tidak error).
-- - Password dikelola oleh Supabase Auth, bukan di database aplikasi.

begin;

-- Pastikan role referensi ada (idempotent, sesuai seed utama)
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

-- Master teacher untuk akun uji (bukan data pribadi nyata)
insert into public.teachers (id, employee_number, full_name, email, phone, is_active)
values
  ('70000000-0000-0000-0000-000000000001', 'GTK-001', 'Guru Contoh',      'guru@erapor.test',      null, true),
  ('70000000-0000-0000-0000-000000000002', 'GTK-002', 'Wali Kelas Contoh','walikelas@erapor.test', null, true),
  ('70000000-0000-0000-0000-000000000003', 'GTK-003', 'Kepala Sekolah Contoh', 'kepsek@erapor.test', null, true)
on conflict (id) do update
set employee_number = excluded.employee_number,
    full_name = excluded.full_name,
    email = excluded.email,
    is_active = excluded.is_active;

-- Profil aplikasi untuk user auth yang sudah ada (lookup by email di auth.users)
insert into public.profiles (id, full_name, email, is_active)
select u.id, 'Admin Sekolah Contoh', u.email, true
from auth.users u
where lower(u.email) = lower('admin@erapor.test')
on conflict (id) do update
set full_name = excluded.full_name,
    email = excluded.email,
    is_active = excluded.is_active;

insert into public.profiles (id, full_name, email, is_active)
select u.id, 'Guru Contoh', u.email, true
from auth.users u
where lower(u.email) = lower('guru@erapor.test')
on conflict (id) do update
set full_name = excluded.full_name,
    email = excluded.email,
    is_active = excluded.is_active;

insert into public.profiles (id, full_name, email, is_active)
select u.id, 'Wali Kelas Contoh', u.email, true
from auth.users u
where lower(u.email) = lower('walikelas@erapor.test')
on conflict (id) do update
set full_name = excluded.full_name,
    email = excluded.email,
    is_active = excluded.is_active;

insert into public.profiles (id, full_name, email, is_active)
select u.id, 'Kepala Sekolah Contoh', u.email, true
from auth.users u
where lower(u.email) = lower('kepsek@erapor.test')
on conflict (id) do update
set full_name = excluded.full_name,
    email = excluded.email,
    is_active = excluded.is_active;

-- Role mapping
insert into public.user_roles (user_id, role_id)
select p.id, r.id
from public.profiles p
join public.roles r on r.code = 'super_admin'
where lower(p.email) = lower('admin@erapor.test')
on conflict (user_id, role_id) do nothing;

insert into public.user_roles (user_id, role_id)
select p.id, r.id
from public.profiles p
join public.roles r on r.code = 'teacher'
where lower(p.email) = lower('guru@erapor.test')
on conflict (user_id, role_id) do nothing;

-- Wali kelas juga diberi role teacher agar dapat akses modul input nilai (sesuai menu/guard)
insert into public.user_roles (user_id, role_id)
select p.id, r.id
from public.profiles p
join public.roles r on r.code in ('homeroom_teacher', 'teacher')
where lower(p.email) = lower('walikelas@erapor.test')
on conflict (user_id, role_id) do nothing;

insert into public.user_roles (user_id, role_id)
select p.id, r.id
from public.profiles p
join public.roles r on r.code = 'principal'
where lower(p.email) = lower('kepsek@erapor.test')
on conflict (user_id, role_id) do nothing;

-- Tautkan akun guru/wali kelas/kepsek ke master teachers
insert into public.teacher_profiles (id, user_id, teacher_id, is_primary)
select '71000000-0000-0000-0000-000000000001', p.id, '70000000-0000-0000-0000-000000000001'::uuid, true
from public.profiles p
where lower(p.email) = lower('guru@erapor.test')
on conflict (user_id, teacher_id) do update set is_primary = excluded.is_primary;

insert into public.teacher_profiles (id, user_id, teacher_id, is_primary)
select '71000000-0000-0000-0000-000000000002', p.id, '70000000-0000-0000-0000-000000000002'::uuid, true
from public.profiles p
where lower(p.email) = lower('walikelas@erapor.test')
on conflict (user_id, teacher_id) do update set is_primary = excluded.is_primary;

insert into public.teacher_profiles (id, user_id, teacher_id, is_primary)
select '71000000-0000-0000-0000-000000000003', p.id, '70000000-0000-0000-0000-000000000003'::uuid, true
from public.profiles p
where lower(p.email) = lower('kepsek@erapor.test')
on conflict (user_id, teacher_id) do update set is_primary = excluded.is_primary;

-- Jadikan kepala sekolah contoh sebagai principal di school_settings (jika ada)
update public.school_settings
set principal_teacher_id = '70000000-0000-0000-0000-000000000003'::uuid
where singleton_key = true
  and (principal_teacher_id is null or principal_teacher_id = '70000000-0000-0000-0000-000000000003'::uuid);

commit;

-- Verifikasi (jalankan manual setelah commit):
-- select p.email, p.full_name, array_agg(r.code order by r.code) as roles
-- from public.profiles p
-- left join public.user_roles ur on ur.user_id = p.id
-- left join public.roles r on r.id = ur.role_id
-- group by p.email, p.full_name
-- order by p.email;
