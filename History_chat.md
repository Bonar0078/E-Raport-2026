# History Chat — E-Rapor SMK (Banawa-Raport)

Tanggal simpan: 2026-12-07  
Workspace: `C:\Users\Administrator\Pictures\SIM\Banawa-Raport`  
Repo: `https://github.com/Bonar0078/E-Raport-2026.git` (branch `main`)

## Ringkasan
Proyek ini membangun fondasi **E-Rapor SMK** berbasis **Supabase PostgreSQL** + frontend **HTML/CSS/JS modular (MPA)** sesuai dokumen:
- `Master_Prompt.md`
- `PRD_E-Rapor_SMK_Supabase_HTML_Modular.md`
- `02_Database_Design_E-Rapor_SMK_Supabase.md`
- `03_Technical_Architecture_E-Rapor_SMK.md`
- `04_AI_Coding_Instructions_E-Rapor_SMK.md`

Keputusan utama yang disepakati user:
- Ikuti **PRD/Database Design**: **4 role saja** (`super_admin`, `teacher`, `homeroom_teacher`, `principal`), **tanpa role Operator**.
- Untuk item yang belum diputuskan, pakai **default aman yang direkomendasikan**.
- Jangan masukkan secret ke repo (`.env` di-ignore).

## Status Fase

### FASE A–E (Fondasi Database) — selesai
- FASE A audit: selesai.
- FASE B perencanaan: selesai.
- FASE C implementasi migration/seed: selesai.
- FASE D validasi: **lulus (user-reported)** setelah `supabase db push` dan pengecekan D1–D9.
- FASE E serah terima: `DATABASE_IMPLEMENTATION_REPORT.md` dibuat/diperbarui.

### Implementasi Aplikasi (setelah DB)
- Fondasi frontend MPA: selesai.
- Langkah 1 (Master Data CRUD Super Admin): selesai.
- Langkah 2 (Input Nilai guru/wali kelas): selesai.
- Langkah 3 (Wali Kelas: keanggotaan kelas, kehadiran rekap semester, catatan wali kelas, rekap kelengkapan nilai): **belum mulai** (next).

## Yang Sudah Dibuat

### 1) Database Supabase (SQL)
Folder `supabase/`:
- `supabase/config.toml`
- `supabase/migrations/0001_extensions_and_helpers.sql` … `0013_storage_policies.sql` (13 migration)
- `supabase/seed.sql` (role/permission/dimensi/data contoh minimal, idempotent)
- `supabase/seed_test_accounts.sql` (mapping akun Auth ke profiles/roles/teacher_profiles; jalankan setelah user Auth dibuat)
- `supabase/seed_master_demo.sql` (data demo master: tahun ajaran/semester/kelas/siswa/mapel/penugasan/skema penilaian)
- `supabase/PHASE_D_VALIDATION.sql` (checklist validasi D1–D9)
- `supabase/README.md`

Cakupan DB:
- 54 tabel (identitas/akses, akademik, master orang, penugasan, penilaian, kehadiran/kegiatan, PKL/kompetensi, rapor/persetujuan, keputusan/dokumen, audit/operasional).
- RLS aktif pada semua tabel publik, policy scoped (tanpa `USING (true)` / `WITH CHECK (true)`).
- Helper fungsi/trigger: `set_updated_at`, `handle_new_user`, helper RLS (`get_my_role_codes`, `has_role`, `is_super_admin`, `is_principal`, `current_teacher_id`, `is_teacher_for_assignment`, `is_homeroom_teacher_for_class`, `is_homeroom_teacher_for_student`, `can_access_student`), validasi assignment/score, `log_grade_history`, `record_audit_event`.
- RPC workflow rapor: `review_report`, `finalize_report`, `reopen_report`.
- Storage migration: bucket privat `erapor-documents` + policy (`0013_storage_policies.sql`) — butuh hak admin schema `storage` bila dijalankan via SQL.

### 2) Frontend MPA (Vite + HTML/CSS/JS ES Modules)
- `vite.config.js` (multi-page build, MPA)
- `index.html`, `login.html`, `dashboard.html`, `404.html`
- `pages/master/siswa.html`, `pages/master/guru.html`, `pages/master/mapel.html`, `pages/master/kelas.html`, `pages/master/penugasan.html`
- `pages/penilaian/input-nilai.html`
- `assets/css/*` (base/layout/components/pages, style modern minimal)
- `assets/js/config/supabase-client.js` (pakai `VITE_SUPABASE_URL` + `VITE_SUPABASE_PUBLISHABLE_KEY`)
- `assets/js/core/auth-guard.js`, `assets/js/core/session-store.js`
- `assets/js/components/sidebar.js`, `header.js`, `alerts.js`
- `assets/js/services/*` (academic/students/teachers/subjects/classes/assignments/grading)
- `assets/js/pages/*` (index/login/dashboard/students/teachers/subjects/classes/assignments/input-nilai)

Fitur frontend saat ini:
- Login Supabase Auth (email/password), redirect session, logout.
- Guard: wajib session + profil aktif + role; redirect sesuai akses.
- Dashboard ringkasan (stat untuk admin/principal).
- Master Data CRUD Super Admin: Siswa, Guru, Mata Pelajaran, Kelas, Penugasan Guru.
- Input Nilai (Guru/Wali Kelas): pilih penugasan, load siswa kelas, auto-create skema penilaian default bila belum ada, input skor per komponen, Simpan Draft / Simpan & Ajukan (`student_assessments` upsert + `grade_submissions`).

## Validasi / Hasil Penting
- Cek statis SQL lokal: lulus (begin/commit seimbang, delimiter `$$` seimbang, tidak ada policy permissive true, tidak ada `service_role`).
- User melaporkan `supabase db push` berhasil:
  - `Schema migrations are up to date.`
  - `Seeding data from supabase/seed.sql...`
  - `Finished supabase db push.`
- Validasi FASE D (dilaporkan user): D1-D3, D5-D9 PASS; D4 query checklist sempat error karena typo `tc.table_type` (sudah diperbaiki ke `tc.constraint_type` di `PHASE_D_VALIDATION.sql`), FK detail OK.
- `npm run build` frontend: lulus.

## Masalah yang Ditemukan & Perbaikan
1. `supabase/migrations/0012_rls_policies.sql` sempat rusak/terduplikasi saat pembuatan awal (9 tabel tanpa policy). **Sudah diperbaiki** dan cek statis ulang lulus.
2. Typo checklist D4 (`table_type` -> `constraint_type`) di `supabase/PHASE_D_VALIDATION.sql`. **Sudah diperbaiki**.
3. Frontend auth guard awal memakai `profiles.status` padahal schema pakai `profiles.is_active`. **Sudah diperbaiki** (`assets/js/core/auth-guard.js`, `assets/js/pages/students.js`).

## Setup / Cara Jalankan

### Frontend
```bash
npm install
npm run dev
```
Build:
```bash
npm run build
```

### Env (lokal, jangan commit)
`.env` (sudah ada lokal, di-ignore). Contoh ada di `.env.example`:
- `VITE_SUPABASE_URL=...`
- `VITE_SUPABASE_PUBLISHABLE_KEY=...`

### DB / Seed (Supabase)
Urutan yang dipakai:
1. `supabase/migrations/0001` s/d `0013` (sudah dipush)
2. `supabase/seed.sql` (sudah dijalankan saat push)
3. Buat user di Supabase Auth Dashboard (contoh): `admin@erapor.test`, `guru@erapor.test`, `walikelas@erapor.test`, `kepsek@erapor.test`
4. Jalankan `supabase/seed_test_accounts.sql`
5. Jalankan `supabase/seed_master_demo.sql`

Catatan: `seed_test_accounts.sql` memetakan user Auth yang sudah ada berdasarkan email. Password tetap di Supabase Auth.

## Git / Commit Penting
- `102e9ba` — `feat(db): add Supabase schema migrations and validation`
- `687cd03` — `feat(web): scaffold MPA frontend foundation`
- `516d09d` — `fix(login): remove non-functional remember-me option`
- `9d0ded4` — `chore(seed): add test account mapping and demo master data`
- `211e8e8` — `fix(auth): use profiles.is_active field from schema`
- `b290c77` — `feat(master): add super-admin CRUD pages for core master data`
- `37ca7f3` — `feat(grading): implement teacher score input workflow`

## Catatan Keamanan / Operasional
- Jangan commit `.env` / secret / service role key.
- RLS adalah kontrol akses utama; guard frontend hanya UX.
- Migration `0013` (storage schema) bisa gagal jika hak DB terbatas; fallback via Dashboard.
- Jika migration sudah pernah diterapkan di environment shared, jangan edit migration lama — buat migration baru.

## Rencana Lanjut Besok (Prioritas)
1. **Langkah 3 (Wali Kelas)**: keanggotaan kelas, kehadiran rekap semester (`attendance_records`), catatan wali kelas (`homeroom_notes`), rekap kelengkapan nilai per kelas.
2. **Langkah 4 (Rapor & Approval)**: buat/kelola `report_cards`, review wali kelas, approval/finalize/reopen via RPC (`review_report`, `finalize_report`, `reopen_report`), tampil histori/snapshot.
3. **Langkah 5 (Hardening/Deploy)**: env Vercel, uji end-to-end 4 role, audit log, backup/log operasional.

## Cara Melanjutkan Chat/Proyek
Saat mulai besok, buka file ini dulu (`History_chat.md`) lalu lanjut dari:
- **"lanjut langkah 3"** (modul wali kelas) — ini next step yang disepakati.
