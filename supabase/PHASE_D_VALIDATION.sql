-- PHASE D VALIDATION (E-Rapor SMK / Supabase PostgreSQL)
-- Jalankan setelah migration 0001-0013 dan seed.sql pada database DEVELOPMENT.
-- File ini adalah checklist validasi: sebagian query bisa dijalankan langsung,
-- sebagian adalah skenario manual (butuh 2 sesi user berbeda / JWT role berbeda).
-- JANGAN jalankan di produksi.

begin;

-- ============================================================
-- D1. STRUKTUR TABEL (54 tabel publik aplikasi)
-- ============================================================
select table_name
from information_schema.tables
where table_schema = 'public' and table_type = 'BASE TABLE'
order by table_name;
-- Ekspektasi: memuat 54 tabel aplikasi (profiles..backup_logs).

-- ============================================================
-- D2. RLS AKTIF DI SEMUA TABEL PUBLIK
-- ============================================================
select schemaname, tablename, rowsecurity
from pg_tables
where schemaname = 'public'
order by tablename;
-- Ekspektasi: rowsecurity = true untuk semua tabel aplikasi.

-- Cek cepat tabel yang belum RLS (harus kosong)
select tablename
from pg_tables
where schemaname = 'public' and rowsecurity = false
order by tablename;

-- ============================================================
-- D3. POLICY TERPASANG (tidak ada tabel publik tanpa policy)
-- ============================================================
select schemaname, tablename, policyname, permissive, roles, cmd
from pg_policies
where schemaname = 'public'
order by tablename, cmd, policyname;

-- Tabel tanpa policy (harus kosong)
select t.tablename
from pg_tables t
left join pg_policies p on p.schemaname = t.schemaname and p.tablename = t.tablename
where t.schemaname = 'public'
group by t.tablename
having count(p.policyname) = 0
order by t.tablename;

-- ============================================================
-- D4. FOREIGN KEY / CONSTRAINT PENTING
-- ============================================================
select
  tc.table_name,
  tc.constraint_name,
  tc.constraint_type
from information_schema.table_constraints tc
where tc.table_schema = 'public'
order by tc.constraint_type, tc.table_name, tc.constraint_name;

-- FK detail
select
  tc.table_name,
  kcu.column_name,
  ccu.table_name as references_table,
  ccu.column_name as references_column
from information_schema.table_constraints tc
join information_schema.key_column_usage kcu
  on tc.constraint_name = kcu.constraint_name and tc.table_schema = kcu.table_schema
join information_schema.constraint_column_usage ccu
  on ccu.constraint_name = tc.constraint_name and ccu.table_schema = tc.table_schema
where tc.table_schema = 'public' and tc.constraint_type = 'FOREIGN KEY'
order by tc.table_name, kcu.column_name;

-- ============================================================
-- D5. INDEX PENTING
-- ============================================================
select tablename, indexname, indexdef
from pg_indexes
where schemaname = 'public'
order by tablename, indexname;

-- ============================================================
-- D6. FUNGSI / TRIGGER / RPC ADA
-- ============================================================
select routine_name, routine_type, security_type
from information_schema.routines
where routine_schema = 'public'
order by routine_name;
-- Ekspektasi termasuk: handle_new_user, get_my_role_codes, has_role,
-- is_super_admin, is_principal, current_teacher_id, is_teacher_for_assignment,
-- is_homeroom_teacher_for_class, is_homeroom_teacher_for_student, can_access_student,
-- validate_teacher_assignment_period, validate_student_assessment_score,
-- log_grade_history, record_audit_event, review_report, finalize_report, reopen_report.

select trigger_name, event_object_table, action_timing, event_manipulation
from information_schema.triggers
where trigger_schema = 'public'
order by event_object_table, trigger_name;

-- ============================================================
-- D7. SMOKE TEST DATA (transaksi uji, di-rollback)
-- ============================================================
-- Catatan: butuh data role/permission/seed yang sudah ada.
-- Gunakan ID nyata dari seed/proyek development.

-- 7a. Unique active academic year (harus gagal saat insert kedua active)
-- insert into public.academic_years (code,name,start_date,end_date,is_active)
-- values ('AY-TEST-A','Test A','2027-07-01','2028-06-30',true);
-- insert into public.academic_years (code,name,start_date,end_date,is_active)
-- values ('AY-TEST-B','Test B','2028-07-01','2029-06-30',true); -- EXPECT: unique index violation

-- 7b. Unique active semester (harus gagal saat insert kedua active)
-- (jalankan setelah ada academic_year_id valid)

-- 7c. class_memberships 1 siswa per tahun ajaran (harus gagal duplikat)
-- insert 2x student_id+academic_year_id sama dengan class berbeda -> EXPECT: unique violation

-- 7d. Validasi skor penilaian
-- insert student_assessments dengan score > max_score -> EXPECT: exception "Score cannot exceed max_score"
-- insert score < 0 -> EXPECT: check violation

-- 7e. Validasi periode assignment
-- buat teacher_assignment dengan semester yang academic_year_id-nya tidak sama -> EXPECT: exception

-- 7f. Workflow rapor RPC (pakai id report_card nyata)
-- select public.review_report('<report_card_uuid>'::uuid, 'submit test');
-- select public.finalize_report('<report_card_uuid>'::uuid, 'finalize test'); -- butuh role principal/super_admin
-- select public.reopen_report('<report_card_uuid>'::uuid, 'reopen test');
-- EXPECT: transisi status sesuai, report_approvals bertambah, audit_logs bertambah, snapshot dibuat saat finalize.

-- 7g. report_approvals / report_snapshots / audit_logs / grade_histories append-only
-- coba UPDATE/DELETE sebagai user biasa -> EXPECT: ditolak RLS/permission.

rollback;

-- ============================================================
-- D8. SKENARIO UJI RLS MANUAL (jalankan via Supabase SQL Editor/API dengan JWT user)
-- ============================================================
-- Siapkan user test:
--   A = teacher (punya teacher_profiles + teacher_assignments ke kelas/mapel X)
--   B = teacher lain (assignment berbeda)
--   C = homeroom_teacher kelas X
--   D = principal
--   E = super_admin
--
-- Skenario minimal:
-- [RLS-01] A membaca student_assessments milik assignment sendiri -> ALLOW.
-- [RLS-02] A membaca/update student_assessments milik assignment B -> DENY / 0 rows.
-- [RLS-03] C membaca report_cards kelas binaan -> ALLOW.
-- [RLS-04] C membaca report_cards kelas bukan binaan -> DENY / 0 rows.
-- [RLS-05] D membaca data sekolah/read-only data akademik -> ALLOW.
-- [RLS-06] D finalize report via RPC -> ALLOW (sesuai policy fungsi/RPC).
-- [RLS-07] user biasa insert/update/delete audit_logs/grade_histories/report_snapshots -> DENY.
-- [RLS-08] E (super_admin) CRUD master data -> ALLOW.
-- [RLS-09] user tanpa role tidak bisa baca data sensitif (students/grades/reports) -> DENY.
-- [RLS-10] storage bucket private: user tanpa akses tidak bisa read; user berhak bisa read sesuai policy.
--
-- Cara uji cepat via SQL (service SQL editor sebagai postgres) TIDAK mewakili RLS end-user.
-- Untuk uji RLS nyata, gunakan Supabase API dengan JWT user atau:
--   set local role authenticated;
--   set local request.jwt.claim.sub = '<user_uuid>';
--   set local request.jwt.claim.role = 'authenticated';
-- lalu jalankan SELECT/INSERT/UPDATE/DELETE yang diuji; kemudian rollback.

-- ============================================================
-- D9. STORAGE (manual, jika migration 0013 gagal karena hak schema storage)
-- ============================================================
-- Cek bucket:
-- select id, name, public from storage.buckets where id = 'erapor-documents';
-- Cek policy:
-- select policyname, cmd from pg_policies where schemaname = 'storage' and tablename = 'objects';
-- Uji upload/download via Supabase Storage API dengan user berhak/tidak berhak.

-- ============================================================
-- HASIL
-- ============================================================
-- Catat PASS/FAIL per item D1-D9 pada DATABASE_IMPLEMENTATION_REPORT.md.
-- Jika ada FAIL: perbaiki dengan migration baru (jangan edit migration yang sudah diterapkan di shared env).