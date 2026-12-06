# Database Implementation Report — E-Rapor SMK (Supabase PostgreSQL)

## Ringkasan
- Tanggal audit/implementasi: 2026-12-06 (berdasarkan tanggal environment).
- Mode kerja: mengikuti Master Prompt (mulai FASE A, lanjut ke B–E setelah persetujuan "pakai default aman yang direkomendasikan").
- Hasil: fondasi migration Supabase SQL dibuat di repository. **Belum dieksekusi ke database Supabase nyata** (CLI/psql tidak tersedia di environment).

## 1. Kondisi awal (FASE A)
- Isi repo awal: hanya 5 file dokumen (`Master_Prompt.md`, PRD, Database Design, Technical Architecture, AI Coding Instructions).
- Tidak ada folder `supabase/`, migration, seed, config, fungsi, atau RLS.
- Bukan git repo.
- Status database Supabase remote tidak bisa diverifikasi dari repo lokal.

## 2. File yang dibuat
- `supabase/config.toml`
- `supabase/migrations/0001_extensions_and_helpers.sql`
- `supabase/migrations/0002_identity_and_access.sql`
- `supabase/migrations/0003_school_and_academic.sql`
- `supabase/migrations/0004_people_and_membership.sql`
- `supabase/migrations/0005_subjects_and_assignments.sql`
- `supabase/migrations/0006_assessment_system.sql`
- `supabase/migrations/0007_attendance_and_activities.sql`
- `supabase/migrations/0008_internship_and_competencies.sql`
- `supabase/migrations/0009_reports_and_decisions.sql`
- `supabase/migrations/0010_audit_and_documents.sql`
- `supabase/migrations/0011_functions_and_triggers.sql`
- `supabase/migrations/0012_rls_policies.sql`
- `supabase/migrations/0013_storage_policies.sql`
- `supabase/seed.sql`
- `supabase/README.md`
- `supabase/PHASE_D_VALIDATION.sql`
- `DATABASE_IMPLEMENTATION_REPORT.md`

## 3. Tabel yang diimplementasikan (54)
- Identitas/akses: `profiles`, `roles`, `permissions`, `user_roles`, `role_permissions`.
- Sekolah/akademik: `school_settings`, `academic_years`, `semesters`, `curricula`, `education_levels`, `study_programs`, `classes`.
- Orang/keanggotaan: `students`, `teachers`, `teacher_profiles`, `guardians`, `student_guardians`, `class_memberships`.
- Mapel/penugasan: `subjects`, `teacher_assignments`, `learning_objectives`.
- Penilaian: `assessment_schemes`, `assessment_components`, `student_assessments`, `grade_submissions`, `grade_histories`.
- Kehadiran/kegiatan: `attendance_records`, `extracurricular_activities`, `extracurricular_memberships`, `graduate_dimensions`, `graduate_dimension_indicators`, `co_curricular_activities`, `co_curricular_participants`, `co_curricular_results`.
- PKL/kompetensi: `industry_partners`, `internship_placements`, `internship_journals`, `internship_assessments`, `vocational_competencies`, `competency_elements`, `competency_criteria`, `competency_assessments`.
- Rapor/dokumen/keputusan: `report_cards`, `homeroom_notes`, `report_approvals`, `report_snapshots`, `certificate_templates`, `certificates`, `report_receipts`, `promotion_decisions`, `graduation_decisions`.
- Audit/operasional: `audit_logs`, `document_metadata`, `backup_logs`.

## 4. Relasi utama (ringkas)
- `profiles.id` -> `auth.users.id` (1:1, tanpa password).
- `user_roles` -> `profiles`, `roles`; `role_permissions` -> `roles`, `permissions`.
- `teacher_profiles` -> `profiles`, `teachers`.
- `classes` -> `academic_years`, `education_levels`, `study_programs?`, `teachers?` (wali kelas).
- `class_memberships` -> `students`, `classes`, `academic_years`.
- `teacher_assignments` -> `teachers`, `classes`, `subjects`, `academic_years`, `semesters`.
- `assessment_schemes` -> `teacher_assignments`; `assessment_components` -> `assessment_schemes` (+ `learning_objectives?`).
- `student_assessments` -> `assessment_components`, `students`; `grade_histories` -> `student_assessments`.
- `report_cards` -> `students`, `classes`, `academic_years`, `semesters`.
- `report_approvals`/`report_snapshots`/`homeroom_notes`/`report_receipts` -> `report_cards`.
- PKL: `internship_placements` -> `students`, `industry_partners`, `academic_years`, `teachers?`; jurnal/penilaian -> penempatan.
- Kompetensi: `vocational_competencies` -> `study_programs`; elemen -> kompetensi; kriteria -> elemen; penilaian -> siswa/kelas/semester/kriteria.

## 5. RLS policies
- RLS diaktifkan untuk seluruh tabel publik (54 tabel).
- Policy mencakup seluruh 54 tabel (tidak ada tabel publik tanpa policy).
- Tidak ada policy permisif `USING (true)` / `WITH CHECK (true)`.
- Policy dibuat scoped untuk role: `super_admin`, `teacher`, `homeroom_teacher`, `principal` (sesuai PRD/DB Design).
- Akses guru dibatasi oleh penugasan (`teacher_assignments`/`teacher_profiles`).
- Akses wali kelas dibatasi oleh `classes.homeroom_teacher_id` / kelas binaan.
- Akses siswa/data turunan dibatasi melalui `can_access_student()` (admin/principal/wali kelas terkait/guru penugasan terkait).
- Tabel sensitif/append-only: `audit_logs` (select admin/principal, insert terkontrol, no update/delete policy), `grade_histories` (select scoped, no mutation policy), `report_approvals` (select scoped, insert scoped, no update/delete policy), `report_snapshots` (select scoped, insert admin/principal, no update/delete policy).

## 6. Functions & triggers
- `public.set_updated_at()` + trigger `updated_at` pada tabel operasional.
- `public.handle_new_user()` (SECURITY DEFINER, `search_path` fixed) + trigger `on_auth_user_created` pada `auth.users`.
- Helper akses RLS: `get_my_role_codes`, `has_role`, `is_super_admin`, `is_principal`, `current_teacher_id`, `is_teacher_for_assignment`, `is_homeroom_teacher_for_class`, `is_homeroom_teacher_for_student`, `can_access_student`.
- Validasi trigger: `validate_teacher_assignment_period`, `validate_student_assessment_score`.
- Audit/histori: `log_grade_history` (trigger after update pada `student_assessments`), `record_audit_event`.
- Workflow rapor (RPC): `review_report`, `finalize_report`, `reopen_report`.

## 7. Seed data
- Roles sistem (4) sesuai PRD.
- Permissions contoh minimal + mapping role-permission.
- 8 dimensi profil lulusan awal (konfigurasi, bisa diubah).
- Contoh non-produksi: 1 `school_settings`, 1 `academic_years`, 2 `semesters`.
- Tidak ada password/token/data pribadi nyata.

## 8. Validasi (FASE D)
### Dilakukan (statis, lokal)
- Pemeriksaan statis SQL (Node): semua migration + seed memiliki `begin/commit` seimbang, delimiter `$$` seimbang, tidak ada policy `USING(true)`/`WITH CHECK(true)` permisif, tidak ada `service_role`.
- Pemeriksaan struktur: 13 migration berurutan + `seed.sql` + `config.toml` + README + checklist validasi ada.
- Pemeriksaan cakupan RLS (statis): 54 tabel terdeteksi, 54 tabel `ENABLE ROW LEVEL SECURITY`, 0 tabel tanpa policy, 0 `create policy` yatim, 1 `begin`/1 `commit` pada `0012`.
- Perbaikan saat validasi: `0012_rls_policies.sql` ditemukan rusak/terduplikasi (blok terpotong + `begin` ganda) sehingga 9 tabel tidak punya policy. File sudah diperbaiki dan lulus cek statis ulang.
- Checklist eksekusi FASE D disiapkan: `supabase/PHASE_D_VALIDATION.sql`.

### Dilaporkan oleh pengguna (belum diverifikasi langsung oleh agen di DB)
- 2026-12-07: output CLI dilaporkan: `Schema migrations are up to date. Seeding data from supabase/seed.sql... Finished supabase db push.`
- Hasil validasi yang dilaporkan pengguna:
  - D1 (struktur/RLS tabel): PASS (semua `rowsecurity = true`).
  - D2 (tidak ada tabel tanpa RLS): PASS.
  - D3 (policy ada): PASS (tabel memiliki policy).
  - D4 (constraint/FK): query ringkasan constraint pada checklist sempat error karena typo `tc.table_type` (sudah diperbaiki menjadi `tc.constraint_type` di `PHASE_D_VALIDATION.sql`); FK detail dilaporkan ada `references_table`.
  - D5 (index): PASS (index terdeteksi).
  - D6 (fungsi/trigger): PASS (routine/security type terdeteksi).
  - D7–D9 (smoke test/RLS manual/storage): PASS (dilaporkan pengguna).

**Pernyataan:** agen tidak menjalankan query langsung ke DB remote; hasil runtime di atas adalah laporan pengguna. Berdasarkan laporan tersebut, FASE D dapat dianggap **lulus (user-reported)**.

## 9. Masalah / risiko yang ditemukan
1. **Konflik dokumen role (terselesaikan):** Master Prompt menyebut "Operator", tetapi PRD/DB Design menetapkan 4 role. Sesuai keputusan pengguna, implementasi mengikuti PRD: hanya `super_admin`, `teacher`, `homeroom_teacher`, `principal` (tanpa role Operator/admin terpisah).
2. **Urutan migration disesuaikan**: function diletakkan sebelum RLS (0011 sebelum 0012) agar policy bisa memakai helper. Ini berbeda dari nomor contoh Master Prompt (0016/0017) tetapi lebih aman secara dependensi.
3. **Insiden file RLS (diperbaiki):** saat FASE D ditemukan `0012_rls_policies.sql` terduplikasi/rusak (blok disisipkan ganda, `begin` ganda, policy yatim), menyebabkan 9 tabel tanpa policy. Sudah dibersihkan dan policy 9 tabel ditambahkan; cek statis ulang lulus.
4. **Storage SQL**: `0013_storage_policies.sql` menyentuh `storage.buckets`/`storage.objects`; bisa gagal jika dijalankan tanpa hak admin schema storage. Alternatif: terapkan via Dashboard.
5. **Workflow rapor masih fondasi**: transisi dasar diimplementasikan; aturan kelengkapan nilai/kehadiran/catatan sebelum submit/finalize belum dikunci karena keputusan bisnis belum final.
6. **Snapshot rapor minimal**: `finalize_report()` membuat snapshot metadata minimal. Isi snapshot resmi perlu disepakati.
7. **Permission matrix minimal**: seed permission contoh, bukan matriks final modul/per aksi lengkap.
8. **RLS insert audit log**: ada policy insert untuk authenticated dengan `actor_user_id = auth.uid()`; fungsi `record_audit_event()` juga tersedia. Perlu review apakah insert langsung dari client akan dipakai atau dibatasi via RPC saja.
9. **Kebijakan class_memberships**: unique (student_id, academic_year_id) mengasumsikan 1 kelas per tahun ajaran (default aman). Perlu ubah jika pindah kelas lebih dari sekali.

## 10. Keputusan yang dipakai (default aman yang disarankan)
Sesuai konfirmasi pengguna: **pakai default aman yang disarankan, selaras PRD**.

- **Role (terkonfirmasi):** 4 role PRD (`super_admin`, `teacher`, `homeroom_teacher`, `principal`), tanpa Operator.
- **Urutan migration:** 0001–0013 dengan function sebelum RLS (aman dependensi).
- **Class membership:** 1 siswa per tahun pelajaran (unique default).
- **Kehadiran:** rekap per semester.
- **Pembimbing industri:** tanpa akun terpisah (input internal).
- **Formula nilai/bobot/ketuntasan/peringkat:** struktur fleksibel + validasi dasar; aturan final via konfigurasi/migration lanjutan.
- **Snapshot rapor:** metadata minimal, dapat diperluas.
- **Permission:** matriks minimal di seed, bisa diperluas.
- **Storage:** bucket privat + policy SQL (`0013`), fallback Dashboard jika hak schema storage terbatas.
- **Field identitas:** nullable untuk field yang belum diwajibkan kebijakan.
- **Retensi:** log/metadata disiapkan; kebijakan operasional ditetapkan saat produksi.
- **Report card:** unik per siswa+semester.

> Semua poin di atas adalah default teknis aman (bukan asumsi aturan bisnis yang mengunci). Jika kebijakan sekolah nanti berbeda, perubahan dilakukan lewat migration tambahan.

## 11. Langkah pengujian yang disarankan (Supabase SQL Editor / CLI)
1. Jalankan migration 0001–0013 berurutan pada DB development kosong.
2. Jalankan `seed.sql`.
3. Verifikasi tabel/constraint/FK/index tercipta.
4. Buat 2 user guru, 1 wali kelas, 1 kepala sekolah, 1 super admin; tautkan `teacher_profiles`/kelas/assignment.
5. Uji RLS: guru A tidak bisa baca/update nilai assignment guru B.
6. Uji wali kelas hanya kelas binaan.
7. Uji `review_report`/`finalize_report`/`reopen_report` untuk transisi valid/invalid.
8. Uji user biasa tidak bisa update/delete `audit_logs`, `grade_histories`, `report_snapshots`.
9. Uji upload/access Storage sesuai bucket private.
10. Dokumentasikan hasil aktual (pass/fail) sebelum produksi.
