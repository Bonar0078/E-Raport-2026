# Supabase Database Foundation — E-Rapor SMK

Fondasi database Supabase/PostgreSQL untuk proyek E-Rapor SMK. Dokumen ini mendeskripsikan migration yang ada di repository ini.

## Status
- Fase: fondasi database (migration + RLS + fungsi/trigger + seed + dokumen).
- Belum termasuk: frontend aplikasi, deployment produksi, pengujian RLS end-to-end pada proyek Supabase nyata.
- Validasi SQL otomatis di lingkungan ini: **belum dijalankan** (Supabase CLI dan `psql` tidak tersedia). Lihat bagian Validasi.

## Struktur
```text
supabase/
├── config.toml
├── migrations/
│   ├── 0001_extensions_and_helpers.sql
│   ├── 0002_identity_and_access.sql
│   ├── 0003_school_and_academic.sql
│   ├── 0004_people_and_membership.sql
│   ├── 0005_subjects_and_assignments.sql
│   ├── 0006_assessment_system.sql
│   ├── 0007_attendance_and_activities.sql
│   ├── 0008_internship_and_competencies.sql
│   ├── 0009_reports_and_decisions.sql
│   ├── 0010_audit_and_documents.sql
│   ├── 0011_functions_and_triggers.sql
│   ├── 0012_rls_policies.sql
│   └── 0013_storage_policies.sql
├── seed.sql
└── README.md
```

## Gambaran desain
- Database: Supabase PostgreSQL.
- Auth: Supabase Auth (email). Password dikelola Auth, bukan tabel aplikasi.
- ID: UUID (`gen_random_uuid()`).
- Waktu: `timestamptz` (UTC), tanggal akademik `date`.
- Penamaan: `snake_case`.
- Keamanan: RLS aktif pada tabel publik; policy berbasis `auth.uid()` + role + cakupan data.
- Workflow sensitif: RPC/fungsi database (`review_report`, `finalize_report`, `reopen_report`) memeriksa kewenangan.

## Daftar tabel (ringkas)
- Identitas/akses: `profiles`, `roles`, `permissions`, `user_roles`, `role_permissions`.
- Sekolah/akademik: `school_settings`, `academic_years`, `semesters`, `curricula`, `education_levels`, `study_programs`, `classes`.
- Orang/keanggotaan: `students`, `teachers`, `teacher_profiles`, `guardians`, `student_guardians`, `class_memberships`.
- Mapel/penugasan: `subjects`, `teacher_assignments`, `learning_objectives`.
- Penilaian: `assessment_schemes`, `assessment_components`, `student_assessments`, `grade_submissions`, `grade_histories`.
- Kehadiran/kegiatan: `attendance_records`, `extracurricular_activities`, `extracurricular_memberships`, `graduate_dimensions`, `graduate_dimension_indicators`, `co_curricular_activities`, `co_curricular_participants`, `co_curricular_results`.
- PKL/kompetensi: `industry_partners`, `internship_placements`, `internship_journals`, `internship_assessments`, `vocational_competencies`, `competency_elements`, `competency_criteria`, `competency_assessments`.
- Rapor/dokumen/keputusan: `report_cards`, `homeroom_notes`, `report_approvals`, `report_snapshots`, `certificate_templates`, `certificates`, `report_receipts`, `promotion_decisions`, `graduation_decisions`.
- Audit/operasional: `audit_logs`, `document_metadata`, `backup_logs`.

## Urutan migration
Jalankan berurutan dari `0001` sampai `0013`.

Alasan urutan:
- `0001` extension/helper (`updated_at`).
- `0002`–`0010` struktur tabel + FK/index/constraint.
- `0011` function/trigger/helper akses (sebelum RLS, karena policy memakai helper).
- `0012` RLS + policy.
- `0013` bucket/policy Storage (butuh hak admin pada schema `storage`).

## RLS (ringkasan)
- Semua tabel publik: RLS enabled.
- Tidak ada policy `USING (true)` / `WITH CHECK (true)`.
- `super_admin`: akses administratif penuh (dengan batasan khusus tabel append-only).
- `teacher`: terbatas pada penugasan sendiri (assignment/assessment/learning objectives) dan data siswa terkait penugasan.
- `homeroom_teacher` (wali kelas): terbatas pada kelas binaan.
- `principal`: baca data sekolah + persetujuan/finalisasi rapor sesuai fungsi.
- `audit_logs`: select terbatas (admin/principal), insert terkontrol, tanpa update/delete policy.
- `grade_histories` & `report_approvals`: append-only (tanpa update/delete policy).
- `report_snapshots`: insert terbatas, tanpa update/delete policy.

## Fungsi/trigger penting
- `set_updated_at()` + trigger `updated_at` pada tabel operasional.
- `handle_new_user()` trigger `on_auth_user_created` (sinkronisasi `auth.users` -> `profiles`; SECURITY DEFINER terbatas).
- Helper RLS: `get_my_role_codes()`, `has_role()`, `is_super_admin()`, `is_principal()`, `current_teacher_id()`, `is_teacher_for_assignment()`, `is_homeroom_teacher_for_class()`, `is_homeroom_teacher_for_student()`, `can_access_student()`.
- Validasi: `validate_teacher_assignment_period()`, `validate_student_assessment_score()`.
- Audit: `log_grade_history()` (trigger), `record_audit_event()`.
- Workflow rapor: `review_report()`, `finalize_report()`, `reopen_report()`.

## Cara menjalankan (Supabase CLI)
> Prasyarat: Supabase CLI terpasang dan project sudah di-link.

```bash
supabase link --project-ref <PROJECT_REF>
supabase db push
# atau untuk reset lokal development (menghapus data lokal):
supabase db reset
```

Jalankan seed (setelah migration):
```bash
supabase db reset
# db reset akan menjalankan seed.sql sesuai konfigurasi lokal, atau:
psql <CONNECTION_STRING> -f supabase/seed.sql
```

## Cara menjalankan (Supabase SQL Editor)
Jika CLI tidak tersedia:
1. Buka Supabase Dashboard > SQL Editor.
2. Jalankan isi migration berurutan dari `0001` sampai `0013`.
3. Jalankan `supabase/seed.sql`.
4. Catat: ini bukan bukti `supabase db push`/CLI berhasil; ini eksekusi manual.

## Cara uji cepat (manual)
- Pastikan tabel terbentuk dan RLS aktif.
- Buat user Auth test, cek `profiles` otomatis terisi.
- Beri role via `user_roles` (oleh admin/service-side), lalu uji SELECT/INSERT/UPDATE/DELETE sesuai role.
- Uji guru A tidak bisa akses assignment/nilai guru B.
- Uji wali kelas hanya bisa akses kelas binaan.
- Uji `finalize_report()` hanya untuk role berwenang dan status `approved`.
- Uji `reopen_report()` menolak tanpa alasan.
- Uji user biasa tidak bisa UPDATE/DELETE `audit_logs`, `grade_histories`, `report_snapshots`.

## Validasi yang dilakukan di repo ini
- Pemeriksaan statis: semua file punya `begin;`/`commit;` seimbang, delimiter `$$` seimbang, tidak ada policy `USING (true)`/`WITH CHECK (true)`, tidak ada `service_role`.
- **Tidak dilakukan:** eksekusi migration ke database Supabase nyata, test RLS runtime, test RPC runtime, test Storage policy runtime.

## Keputusan (default aman yang disarankan — dipakai)
Sesuai konfirmasi pengguna: gunakan default aman yang disarankan, selaras dengan PRD.

1. **Role:** 4 role saja (`super_admin`, `teacher`, `homeroom_teacher`, `principal`). Tidak ada role `operator`/admin terpisah.
2. **Urutan migration:** function/helper sebelum RLS (0011 sebelum 0012) untuk dependensi aman.
3. **Class membership:** 1 siswa per tahun pelajaran (`unique (student_id, academic_year_id)`). Model pindah kelas >1x dalam tahun yang sama belum diaktifkan.
4. **Kehadiran:** rekap per semester (`attendance_records` unik per siswa+semester); presensi harian belum dibuat.
5. **Pembimbing industri:** tidak dibuat akun terpisah; penilaian dicatat oleh pengguna internal (field asesor tersedia).
6. **Formula nilai/bobot/ketuntasan/peringkat:** tidak dikunci di DB; disediakan struktur (`assessment_schemes.configuration`, komponen, skor) + validasi dasar (skor >= 0 dan <= maksimum). Aturan bisnis final ditetapkan kemudian.
7. **Snapshot rapor:** `finalize_report()` membuat snapshot metadata minimal; isi snapshot resmi dapat diperluas saat format rapor final disepakati.
8. **Permission:** seed berisi matriks permission minimal (contoh) yang bisa diperluas.
9. **Storage:** bucket privat + policy SQL disediakan di migration `0013`; jika environment membatasi schema `storage`, terapkan via Dashboard.
10. **Field identitas siswa/wali:** field sensitif/opsional dibuat nullable agar tidak memaksa data yang belum ditetapkan wajib.
11. **Retensi backup/dokumen:** metadata/log disiapkan (`backup_logs`, `document_metadata`); kebijakan retensi operasional ditetapkan saat produksi.
12. **Report card:** 1 rapor per siswa per semester (`unique (student_id, semester_id)`), sesuai model default.

> Catatan: item 3–12 adalah default teknis aman agar fondasi bisa dipakai; perubahan kebijakan bisnis dapat ditangani dengan migration lanjutan.
