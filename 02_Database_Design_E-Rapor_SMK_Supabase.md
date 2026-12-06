# Database Design E-Rapor SMK
## Supabase PostgreSQL, Relasi, RLS, dan Strategi SQL Migration

**Versi:** 1.0  
**Acuan:** PRD E-Rapor SMK v2.0  
**Backend:** Supabase  
**Database:** PostgreSQL  
**Cakupan:** Satu sekolah  
**Autentikasi:** Supabase Auth dengan email  
**Status:** Rancangan teknis untuk ditinjau sebelum migration produksi

---

## 1. Tujuan Dokumen

Dokumen ini menetapkan rancangan basis data E-Rapor SMK agar seluruh 24 modul pada PRD dapat dikembangkan dengan struktur yang konsisten. Dokumen mencakup kelompok tabel, atribut inti, relasi, aturan integritas, strategi autentikasi, RLS, Storage, audit, dan urutan migration.

Dokumen ini adalah rancangan database, bukan klaim bahwa seluruh tabel sudah dibuat pada proyek Supabase. Nama kolom dan aturan yang masih bergantung pada kebijakan sekolah ditandai sebagai konfigurasi yang perlu dikonfirmasi.

## 2. Prinsip Desain Database

1. PostgreSQL pada Supabase menjadi sumber data utama.
2. Primary key menggunakan UUID dengan `gen_random_uuid()` kecuali tabel yang secara teknis memerlukan key lain.
3. Tabel menggunakan `snake_case`.
4. Kolom waktu menggunakan `timestamptz`; tanggal akademik menggunakan `date`.
5. Waktu disimpan dalam UTC dan ditampilkan dalam zona `Asia/Jakarta`.
6. Relasi menggunakan foreign key. Aturan unik dan rentang nilai menggunakan constraint.
7. Data historis akademik tidak ditimpa ketika tahun pelajaran berganti.
8. Nilai dinamis disimpan sebagai baris komponen penilaian, bukan kolom tetap seperti `tp_1`, `tp_2`, dan seterusnya.
9. Nilai kosong tidak disamakan dengan nol.
10. Rapor final disimpan sebagai snapshot agar tidak berubah ketika data master diperbarui.
11. RLS wajib aktif pada tabel yang terekspos melalui Supabase API.
12. Secret `service_role` tidak pernah digunakan di browser.
13. Operasi finalisasi dan transisi status penting dijalankan secara atomik melalui PostgreSQL function/RPC atau Edge Function yang aman.
14. Penghapusan data akademik yang telah dipakai dalam proses finalisasi harus dibatasi. Gunakan status nonaktif atau arsip bila sesuai.

## 3. Konvensi dan Tipe Data

| Kebutuhan | Tipe/konvensi |
|---|---|
| ID | `uuid primary key default gen_random_uuid()` |
| Waktu pembuatan/perubahan | `timestamptz not null default now()` |
| Tanggal akademik | `date` |
| Nilai numerik | `numeric(6,2)` atau presisi sesuai kebijakan |
| Status terbatas | `text` dengan `check constraint` atau PostgreSQL enum bila stabil |
| Data snapshot | `jsonb` |
| Email | `text`, validasi dan normalisasi pada proses aplikasi |
| Status aktif | `boolean not null default true` |
| Relasi pengguna | `uuid references auth.users(id)` untuk identitas login |
| Relasi profil | `uuid references public.profiles(id)` |

Disarankan memakai `text` + `check constraint` untuk status workflow yang mungkin berkembang, agar perubahan status tidak selalu memerlukan perubahan enum PostgreSQL.

Kolom standar yang dapat digunakan pada tabel operasional:
- `id`
- `created_at`
- `updated_at`
- `created_by`
- `updated_by`

Tidak semua tabel wajib memiliki semua kolom tersebut. Tabel histori dan audit bersifat append-only dan tidak menggunakan pola update biasa.

## 4. Kelompok Tabel dan Struktur Inti

### 4.1 Identitas, profil, role, dan permission

#### `profiles`
Profil aplikasi yang terhubung satu-ke-satu dengan akun Supabase Auth.

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | uuid PK | Sama dengan `auth.users.id` |
| `full_name` | text | Nama pengguna |
| `email` | text | Email untuk tampilan, disinkronkan secara terkontrol |
| `phone` | text nullable | Kontak bila diperlukan |
| `is_active` | boolean | Status akses aplikasi |
| `created_at` | timestamptz | Waktu dibuat |
| `updated_at` | timestamptz | Waktu diperbarui |

Jangan menyimpan password pada tabel ini. Password dan sesi dikelola Supabase Auth.

#### `roles`
Kolom inti: `id`, `code`, `name`, `description`, `is_system`, `created_at`.

Kode role awal:
- `super_admin`
- `teacher`
- `homeroom_teacher`
- `principal`

Tidak ada role Admin terpisah pada PRD.

#### `permissions`
Kolom inti: `id`, `code`, `module`, `action`, `description`.

Contoh permission:
- `students.read`
- `students.create`
- `students.update`
- `grades.read`
- `grades.manage_assigned`
- `grades.submit`
- `reports.review_class`
- `reports.approve`
- `reports.finalize`
- `users.manage`
- `settings.manage`
- `audit.read`

#### `user_roles`
Kolom inti: `id`, `user_id`, `role_id`, `assigned_by`, `created_at`.

Constraint:
- `user_id` mengacu ke `profiles.id`.
- `role_id` mengacu ke `roles.id`.
- Unique gabungan (`user_id`, `role_id`).

#### `role_permissions`
Kolom inti: `id`, `role_id`, `permission_id`.

Constraint unique gabungan (`role_id`, `permission_id`).

**Catatan keamanan:** perubahan role tidak boleh dilakukan langsung oleh browser tanpa policy dan validasi. Pemberian role istimewa dilakukan melalui jalur administrasi tepercaya.

### 4.2 Identitas sekolah dan pengaturan akademik

#### `school_settings`
Untuk cakupan single school, tabel ini menyimpan satu konfigurasi identitas sekolah.

Kolom inti:
- `id`
- `school_name`
- `npsn`
- `address`
- `phone`
- `email`
- `logo_path`
- `principal_teacher_id` nullable
- `document_settings` jsonb
- `created_at`
- `updated_at`

Aturan: aplikasi harus memastikan hanya satu konfigurasi sekolah aktif. Gunakan unique singleton key atau constraint yang setara.

#### `academic_years`
Kolom inti:
- `id`
- `name` (contoh label tahun pelajaran)
- `start_date`
- `end_date`
- `is_active`
- `created_at`
- `updated_at`

Aturan: `start_date <= end_date`. Hanya satu tahun pelajaran aktif pada satu waktu.

#### `semesters`
Kolom inti:
- `id`
- `academic_year_id`
- `name`
- `semester_number`
- `start_date`
- `end_date`
- `is_active`

Constraint: unique (`academic_year_id`, `semester_number`); tanggal awal tidak boleh melewati tanggal akhir.

#### `curricula`
Kolom inti: `id`, `code`, `name`, `description`, `is_active`.

#### `education_levels`
Kolom inti: `id`, `code`, `name`, `sequence`.

Dipakai untuk tingkat/fase sesuai konfigurasi sekolah.

#### `study_programs`
Kolom inti: `id`, `code`, `name`, `description`, `is_active`.

#### `classes`
Kolom inti:
- `id`
- `name`
- `grade_level_id`
- `study_program_id` nullable
- `academic_year_id`
- `homeroom_teacher_id` nullable
- `is_active`

Kelas harus terikat pada tahun pelajaran agar histori kelas terjaga.

### 4.3 Data siswa, guru, wali, dan keanggotaan kelas

#### `students`
Kolom inti:
- `id`
- `student_number` nullable
- `nisn` nullable
- `full_name`
- `gender` nullable
- `birth_place` nullable
- `birth_date` nullable
- `address` nullable
- `admission_year` nullable
- `is_active`
- `created_at`
- `updated_at`

NISN dan nomor induk diberi unique constraint hanya bila nilai tersedia dan aturan identitas sekolah sudah ditetapkan. Gunakan partial unique index untuk nilai non-null jika diperlukan.

#### `teachers`
Kolom inti:
- `id`
- `employee_number` nullable
- `full_name`
- `email` nullable
- `phone` nullable
- `is_active`
- `created_at`
- `updated_at`

#### `teacher_profiles`
Relasi antara akun aplikasi dan data guru:
- `id`
- `user_id` references `profiles.id`
- `teacher_id` references `teachers.id`
- `is_primary`
- `created_at`

Constraint: satu akun tidak boleh terhubung ke beberapa profil guru utama secara bersamaan.

#### `guardians`
Kolom inti: `id`, `full_name`, `relationship`, `phone`, `address`.

#### `student_guardians`
Kolom inti: `id`, `student_id`, `guardian_id`, `is_primary`, `notes`.

Relasi many-to-many siswa dan wali.

#### `class_memberships`
Riwayat siswa dalam kelas:
- `id`
- `student_id`
- `class_id`
- `academic_year_id`
- `membership_status`
- `start_date`
- `end_date` nullable
- `created_at`

Constraint unique (`student_id`, `academic_year_id`) jika satu siswa hanya boleh berada di satu kelas pada satu tahun pelajaran. Jika kebijakan sekolah memungkinkan riwayat pindah kelas dalam tahun yang sama, gunakan desain riwayat dengan validasi rentang tanggal dan aturan agar periode keanggotaan tidak tumpang tindih.

### 4.4 Mata pelajaran dan penugasan guru

#### `subjects`
Kolom inti: `id`, `code`, `name`, `description`, `curriculum_id`, `is_active`.

#### `teacher_assignments`
Menghubungkan guru, kelas, mata pelajaran, semester, dan periode.

Kolom inti:
- `id`
- `teacher_id`
- `class_id`
- `subject_id`
- `academic_year_id`
- `semester_id`
- `assignment_status`
- `created_at`
- `updated_at`

Constraint dan validasi:
- Semester harus termasuk pada tahun pelajaran yang sama.
- Guru hanya dapat mengelola data pada penugasan yang masih berlaku.
- Kombinasi guru, kelas, mapel, dan semester harus dicegah dari duplikasi yang tidak disengaja.

### 4.5 Tujuan pembelajaran dan penilaian

#### `learning_objectives`
Kolom inti:
- `id`
- `subject_id`
- `curriculum_id`
- `education_level_id`
- `semester_id` nullable
- `code`
- `description`
- `sequence`
- `is_active`

#### `assessment_schemes`
Skema penilaian yang dapat berbeda per penugasan.

Kolom inti:
- `id`
- `teacher_assignment_id`
- `name`
- `calculation_method`
- `configuration` jsonb
- `is_active`
- `created_by`
- `created_at`
- `updated_at`

`configuration` hanya menyimpan parameter yang telah divalidasi, bukan kode JavaScript atau SQL bebas.

#### `assessment_components`
Kolom inti:
- `id`
- `assessment_scheme_id`
- `learning_objective_id` nullable
- `name`
- `component_type`
- `weight` numeric(6,2) nullable
- `maximum_score` numeric(6,2)
- `sequence`
- `is_required`
- `created_at`

Validasi: bobot tidak negatif; jumlah bobot harus sesuai aturan skema ketika metode pembobotan digunakan.

#### `student_assessments`
Nilai siswa untuk komponen penilaian.

Kolom inti:
- `id`
- `assessment_component_id`
- `student_id`
- `score` numeric(6,2) nullable
- `assessment_status`
- `description` nullable
- `assessed_by`
- `assessed_at`
- `updated_at`

Status minimum:
- `not_assessed`
- `assessed`
- `not_applicable`
- `not_participating`

Nilai `NULL` tidak boleh otomatis diperlakukan sebagai angka nol. Constraint rentang nilai mengikuti `maximum_score` komponen terkait dan perlu divalidasi melalui fungsi database.

#### `grade_submissions`
Pengajuan nilai oleh guru.

Kolom inti:
- `id`
- `teacher_assignment_id`
- `semester_id`
- `status`
- `submitted_by`
- `submitted_at`
- `reviewed_by` nullable
- `reviewed_at` nullable
- `review_comment` nullable

#### `grade_histories`
Histori perubahan nilai:
- `id`
- `student_assessment_id`
- `old_score` nullable
- `new_score` nullable
- `old_status`
- `new_status`
- `reason`
- `changed_by`
- `changed_at`

Histori tidak boleh diubah oleh pengguna biasa.

### 4.6 Kehadiran, ekstrakurikuler, kokurikuler, dan dimensi profil

#### `attendance_records`
Kolom inti:
- `id`
- `student_id`
- `class_id`
- `semester_id`
- `sick_count`
- `permission_count`
- `unexcused_count`
- `source`
- `notes` nullable
- `recorded_by`
- `created_at`
- `updated_at`

Unique (`student_id`, `semester_id`) bila sistem menyimpan rekap per semester. Jika nantinya diperlukan presensi per hari, buat tabel kehadiran harian terpisah.

#### `extracurricular_activities`
Kolom inti: `id`, `name`, `description`, `supervisor_teacher_id`, `academic_year_id`, `is_active`.

#### `extracurricular_memberships`
Kolom inti: `id`, `activity_id`, `student_id`, `predicate`, `description`, `created_at`.

#### `graduate_dimensions`
Kolom inti: `id`, `code`, `name`, `description`, `sequence`, `is_active`.

#### `graduate_dimension_indicators`
Kolom inti: `id`, `dimension_id`, `code`, `description`, `sequence`, `is_active`.

#### `co_curricular_activities`
Kolom inti:
- `id`
- `name`
- `description`
- `academic_year_id`
- `start_date`
- `end_date`
- `responsible_teacher_id`
- `status`

#### `co_curricular_participants`
Kolom inti: `id`, `activity_id`, `student_id`, `class_id`.

#### `co_curricular_results`
Kolom inti:
- `id`
- `activity_id`
- `student_id`
- `dimension_id`
- `indicator_id` nullable
- `achievement_description`
- `predicate` nullable
- `assessed_by`
- `created_at`
- `updated_at`

### 4.7 PKL dan kompetensi kejuruan

#### `industry_partners`
Kolom inti: `id`, `name`, `address`, `contact_name`, `contact_phone`, `email`, `is_active`.

#### `internship_placements`
Kolom inti:
- `id`
- `student_id`
- `industry_partner_id`
- `academic_year_id`
- `start_date`
- `end_date`
- `school_supervisor_id`
- `industry_supervisor_name` nullable
- `industry_supervisor_contact` nullable
- `placement_status`
- `created_at`
- `updated_at`

#### `internship_journals`
Kolom inti:
- `id`
- `placement_id`
- `activity_date`
- `activity_description`
- `learning_outcome` nullable
- `verification_status`
- `verified_by` nullable
- `verified_at` nullable
- `created_at`

#### `internship_assessments`
Kolom inti:
- `id`
- `placement_id`
- `assessor_type`
- `assessor_name` nullable
- `assessor_user_id` nullable
- `assessment_data` jsonb
- `final_score` numeric(6,2) nullable
- `description` nullable
- `assessed_at`

Akun pembimbing industri belum diputuskan pada PRD. Karena itu, `assessor_name` dapat digunakan untuk pencatatan penilaian yang dimasukkan oleh guru. Pembuatan akun eksternal memerlukan keputusan dan desain akses tersendiri.

#### `vocational_competencies`
Kolom inti: `id`, `study_program_id`, `code`, `name`, `description`, `is_active`.

#### `competency_elements`
Kolom inti: `id`, `competency_id`, `code`, `name`, `description`, `sequence`.

#### `competency_criteria`
Kolom inti: `id`, `element_id`, `code`, `description`, `sequence`.

#### `competency_assessments`
Kolom inti:
- `id`
- `student_id`
- `class_id`
- `semester_id`
- `criterion_id`
- `assessment_type`
- `score` nullable
- `description` nullable
- `assessed_by`
- `created_at`
- `updated_at`

### 4.8 Rapor, catatan wali kelas, persetujuan, dan snapshot

#### `report_cards`
Satu record rapor untuk seorang siswa dalam satu semester.

Kolom inti:
- `id`
- `student_id`
- `class_id`
- `academic_year_id`
- `semester_id`
- `status`
- `current_version`
- `created_at`
- `updated_at`

Constraint: unique (`student_id`, `semester_id`) jika kebijakan rapor satu kali per siswa per semester.

Status mengikuti PRD:
`draft`, `submitted`, `returned_to_teacher`, `homeroom_review`, `returned_to_homeroom`, `submitted_to_principal`, `approved`, `finalized`, `reopened`.

#### `homeroom_notes`
Kolom inti:
- `id`
- `report_card_id`
- `student_id`
- `note`
- `created_by`
- `created_at`
- `updated_at`

#### `report_approvals`
Histori alur persetujuan:
- `id`
- `report_card_id`
- `stage`
- `action`
- `comment` nullable
- `acted_by`
- `acted_at`
- `from_status`
- `to_status`

`stage` minimal: `teacher`, `homeroom_teacher`, `principal`.
`action` minimal: `submitted`, `approved`, `returned`, `rejected`, `finalized`, `reopened`.

#### `report_snapshots`
Snapshot data rapor final:
- `id`
- `report_card_id`
- `version`
- `snapshot_data` jsonb
- `snapshot_hash` nullable
- `created_by`
- `created_at`
- `is_final`

Snapshot dibuat melalui fungsi database saat proses finalisasi. Snapshot final tidak boleh diperbarui atau dihapus melalui operasi aplikasi normal. Koreksi harus melalui pembukaan ulang yang tercatat dan menghasilkan versi baru.

### 4.9 Sertifikat, penerimaan rapor, kenaikan kelas, dan kelulusan

#### `certificate_templates`
Kolom inti: `id`, `name`, `template_config` jsonb, `is_active`, `created_at`, `updated_at`.

#### `certificates`
Kolom inti: `id`, `student_id`, `template_id`, `title`, `issued_at`, `document_path` nullable, `issued_by`.

#### `report_receipts`
Kolom inti:
- `id`
- `report_card_id`
- `recipient_name`
- `relationship`
- `received_at` nullable
- `signature_path` nullable
- `recorded_by`
- `notes` nullable

#### `promotion_decisions`
Kolom inti:
- `id`
- `student_id`
- `from_class_id`
- `to_class_id` nullable
- `academic_year_id`
- `decision`
- `reason`
- `decided_by`
- `decided_at`

#### `graduation_decisions`
Kolom inti:
- `id`
- `student_id`
- `academic_year_id`
- `decision`
- `criteria_snapshot` jsonb
- `reason`
- `decided_by`
- `decided_at`

Keputusan kenaikan kelas dan kelulusan tetap manual sesuai PRD. Sistem hanya menyajikan pemeriksaan dan rekomendasi berdasarkan kriteria yang dikonfigurasi.

### 4.10 Audit dan backup

#### `audit_logs`
Kolom inti:
- `id`
- `actor_user_id`
- `action`
- `entity_table`
- `entity_id`
- `old_data` jsonb nullable
- `new_data` jsonb nullable
- `reason` nullable
- `ip_address` nullable
- `user_agent` nullable
- `created_at`

Jangan menyimpan password, token, secret, atau data autentikasi sensitif ke audit log. Batasi akses audit. Pengguna biasa tidak boleh mengubah atau menghapus record audit.

#### `backup_logs`
Kolom inti:
- `id`
- `backup_type`
- `storage_location` nullable
- `status`
- `started_at`
- `completed_at` nullable
- `created_by` nullable
- `notes` nullable

Tabel ini mencatat metadata backup, bukan menggantikan proses backup database dan Storage.

#### `document_metadata`
Kolom inti:
- `id`
- `owner_table`
- `owner_id`
- `bucket_id`
- `object_path`
- `file_name`
- `mime_type`
- `file_size`
- `uploaded_by`
- `created_at`

### 4.11 Relasi inti

```text
auth.users
   |
   +-- profiles
          |
          +-- user_roles -- roles -- role_permissions -- permissions
          |
          +-- teacher_profiles -- teachers
                                      |
                                      +-- teacher_assignments
                                                |
                                                +-- classes
                                                +-- subjects
                                                +-- semesters
                                                +-- assessment_schemes
                                                        |
                                                        +-- assessment_components
                                                                |
                                                                +-- student_assessments
                                                                        |
                                                                        +-- grade_histories

academic_years
   +-- semesters
   +-- classes
   +-- class_memberships
   +-- teacher_assignments

students
   +-- class_memberships
   +-- student_guardians -- guardians
   +-- attendance_records
   +-- extracurricular_memberships
   +-- co_curricular_results
   +-- internship_placements
   +-- competency_assessments
   +-- report_cards
          +-- homeroom_notes
          +-- report_approvals
          +-- report_snapshots
          +-- report_receipts
```

Relasi di atas merupakan gambaran konseptual. ERD final harus dibuat dari seluruh foreign key pada migration yang disetujui.

## 5. Matriks Akses dan RLS

### 5.1 Prinsip umum

- RLS diaktifkan pada semua tabel yang terekspos melalui API.
- Policy harus membatasi operasi berdasarkan identitas `auth.uid()`, role, serta relasi penugasan atau kelas.
- Role tidak boleh diterima begitu saja dari parameter browser.
- Gunakan helper function `SECURITY DEFINER` hanya bila benar-benar diperlukan, dengan `search_path` yang ditetapkan secara eksplisit dan hak `EXECUTE` dibatasi.
- Hindari policy yang saling memanggil secara rekursif melalui tabel role.
- Uji akses dengan akun masing-masing role dan akun tanpa role.

### 5.2 Matriks kewenangan ringkas

| Data/modul | Super Admin | Guru | Wali Kelas | Kepala Sekolah |
|---|---|---|---|---|
| Identitas sekolah | Kelola | Baca terbatas | Baca | Baca |
| Tahun/semester/kurikulum | Kelola | Baca | Baca | Baca |
| Siswa | Kelola | Siswa pada penugasan | Siswa kelas binaan | Baca seluruh sekolah |
| Guru | Kelola | Profil sendiri | Baca seperlunya | Baca |
| Penugasan | Kelola | Baca milik sendiri | Baca sesuai kelas | Baca |
| Tujuan pembelajaran | Kelola | Kelola sesuai penugasan | Baca | Baca |
| Nilai | Override tercatat | Kelola penugasan sendiri | Baca dan periksa kelengkapan | Baca dan tinjau |
| Kehadiran | Kelola | Input sesuai kewenangan | Kelola/validasi kelas binaan | Baca |
| Ekstrakurikuler/kokurikuler | Kelola | Input jika ditugaskan | Baca/validasi kelas binaan | Baca |
| PKL | Kelola | Kelola penempatan yang ditugaskan | Baca siswa binaan sesuai kewenangan | Baca |
| Catatan wali kelas | Override khusus tercatat | Tidak | Kelola kelas binaan | Baca sesuai kewenangan |
| Persetujuan rapor | Override khusus tercatat | Ajukan nilai | Review kelas binaan | Setujui/finalisasi |
| Pengguna dan role | Kelola | Tidak | Tidak | Tidak, kecuali ditetapkan khusus |
| Audit | Baca administratif | Tidak | Tidak | Baca terbatas |
| Backup | Kelola | Tidak | Tidak | Baca status bila diizinkan |

Matriks ini merupakan baseline. Permission rinci harus diputuskan sebelum policy final ditulis.

### 5.3 Policy berdasarkan cakupan data

**Guru**
- Dapat membaca penugasan yang terhubung dengan profil gurunya.
- Dapat mengubah tujuan pembelajaran, komponen, dan nilai hanya pada penugasan yang menjadi kewenangannya.
- Tidak dapat mengubah nilai setelah status final kecuali proses pembukaan ulang sah.

**Wali Kelas**
- Dapat membaca siswa dan komponen rapor pada kelas binaannya untuk periode terkait.
- Dapat mengelola catatan wali kelas pada kelas binaannya.
- Dapat mengirim hasil review hanya untuk rapor kelas binaannya.

**Kepala Sekolah**
- Dapat membaca rekap sekolah.
- Dapat melakukan persetujuan dan finalisasi sesuai workflow.
- Tidak otomatis memperoleh hak mengubah seluruh data master.

**Super Admin**
- Memiliki kewenangan administratif luas.
- Tindakan override harus melalui fungsi khusus, memerlukan alasan, dan menghasilkan audit log.
- Tidak boleh menghapus histori finalisasi atau audit.

### 5.4 Uji RLS wajib

Untuk setiap tabel yang terekspos, buat skenario:
1. Pengguna tanpa sesi tidak dapat membaca data privat.
2. Guru A tidak dapat membaca atau mengubah penugasan Guru B.
3. Guru tidak dapat mengubah nilai siswa di kelas yang tidak ditugaskan.
4. Wali kelas A tidak dapat membaca catatan kelas B.
5. Wali kelas tidak dapat memvalidasi rapor kelas lain.
6. Kepala sekolah dapat membaca rekap yang diizinkan dan menjalankan persetujuan sesuai status.
7. Pengguna non-admin tidak dapat memberikan role kepada dirinya sendiri.
8. Pengguna biasa tidak dapat mengubah atau menghapus audit log.
9. Pengguna tanpa izin tidak dapat membaca file privat Storage.
10. Pengguna tidak dapat melewati aturan hanya dengan memanggil Supabase API secara langsung.

## 6. Supabase Storage

Bucket yang disarankan:

| Bucket | Akses | Isi |
|---|---|---|
| `school-assets` | Public terbatas atau private sesuai keputusan | Logo dan aset identitas sekolah |
| `student-documents` | Private | Dokumen pendukung siswa |
| `internship-documents` | Private | Dokumen PKL |
| `report-exports` | Private | PDF rapor final |
| `certificate-files` | Private | Sertifikat yang diterbitkan |
| `import-staging` | Private | File impor sementara |

Ketentuan:
- Bucket privat menjadi pilihan default untuk dokumen siswa.
- Terapkan policy `storage.objects` berdasarkan role, pemilik, penugasan, dan kelas yang berwenang.
- Gunakan signed URL berumur terbatas untuk unduhan dokumen privat.
- Validasi ekstensi, MIME type, ukuran, dan nama file.
- Jangan menyimpan file sensitif pada bucket publik.
- Simpan metadata file pada `document_metadata` bila diperlukan untuk pelacakan.

## 7. Fungsi Database/RPC yang Dibutuhkan

Fungsi berikut adalah rancangan kebutuhan, bukan SQL final:

| Fungsi | Tujuan |
|---|---|
| `get_my_role_codes()` | Mengambil role pengguna aktif secara aman |
| `is_super_admin()` | Memeriksa kewenangan super admin |
| `is_teacher_for_assignment(assignment_id)` | Memeriksa hubungan guru dan penugasan |
| `is_homeroom_teacher_for_class(class_id)` | Memeriksa wali kelas |
| `can_access_student(student_id)` | Memeriksa akses siswa berdasarkan cakupan |
| `submit_grade_assignment(assignment_id)` | Memvalidasi dan mengajukan nilai |
| `review_report(report_id, action, comment)` | Menjalankan review sesuai role dan status |
| `finalize_report(report_id, reason)` | Membuat snapshot dan finalisasi secara atomik |
| `reopen_report(report_id, reason)` | Membuka kembali rapor dengan audit |
| `record_audit_event(...)` | Mencatat aktivitas sensitif melalui jalur tepercaya |

Fungsi yang dipanggil browser wajib memverifikasi `auth.uid()` dan kewenangan di dalam fungsi. Jangan menerima `user_id`, role, atau identitas pelaku dari parameter browser sebagai bukti otorisasi.

## 8. Strategi SQL Migration

Urutan migration yang disarankan:

1. **Foundation:** extension yang dibutuhkan, helper timestamp, schema dasar.
2. **Identity and access:** `profiles`, `roles`, `permissions`, `user_roles`, `role_permissions`, trigger profil bila digunakan.
3. **Academic foundation:** sekolah, tahun pelajaran, semester, kurikulum, tingkat, program, kelas.
4. **Master data:** siswa, guru, wali, relasi siswa-wali, keanggotaan kelas.
5. **Teaching assignments:** mata pelajaran, penugasan guru, tujuan pembelajaran.
6. **Assessment:** skema, komponen, nilai, pengajuan, histori nilai.
7. **Student activities:** kehadiran, ekstrakurikuler, kokurikuler, dimensi dan indikator.
8. **Internship and competencies:** mitra, penempatan, jurnal, penilaian PKL, kompetensi kejuruan.
9. **Reports:** rapor, catatan wali kelas, approval, snapshot, penerimaan rapor.
10. **Administration:** sertifikat, kenaikan kelas, kelulusan.
11. **Audit and documents:** audit log, metadata dokumen, backup log.
12. **RLS and policies:** aktifkan RLS dan pasang policy secara bertahap per kelompok tabel.
13. **Functions and RPC:** helper akses dan workflow.
14. **Seed data:** role, permission, dimensi awal, dan data referensi yang disepakati.

Setiap migration harus:
- Memiliki nama berurutan dan deskriptif.
- Dapat diterapkan pada database kosong.
- Tidak bergantung pada perubahan manual di Dashboard Supabase.
- Menyertakan constraint dan indeks yang relevan.
- Menyertakan atau diikuti policy RLS.
- Diuji pada lingkungan development sebelum production.
- Tidak memasukkan data pribadi siswa nyata ke seed development.

## 9. Data Seed Awal

Seed awal yang dapat disiapkan:
- Empat role sistem sesuai PRD.
- Daftar permission awal.
- Relasi role-permission.
- Delapan dimensi profil lulusan sebagai data konfigurasi yang dapat diedit sekolah.
- Status workflow rapor bila dimodelkan sebagai tabel referensi.
- Data contoh non-produksi untuk pengujian.

Jangan membuat akun Super Admin produksi dengan password tetap di file seed. Akun awal harus dibuat melalui proses provisioning yang aman.

## 10. Indeks dan Constraint Prioritas

Indeks awal yang perlu dievaluasi:
- `profiles(id)` sebagai primary key.
- `user_roles(user_id, role_id)` unique.
- `class_memberships(student_id, academic_year_id)`.
- `teacher_assignments(teacher_id, semester_id, class_id, subject_id)`.
- `student_assessments(assessment_component_id, student_id)` unique sesuai model penilaian.
- `attendance_records(student_id, semester_id)` unique jika satu rekap per semester.
- `report_cards(student_id, semester_id)` unique.
- `report_approvals(report_card_id, acted_at)`.
- `report_snapshots(report_card_id, version)` unique.
- Indeks foreign key pada tabel transaksi dan tabel yang sering difilter.

Indeks final harus mengikuti pola query aktual. Jangan menambahkan indeks berlebihan tanpa evaluasi dampaknya terhadap proses insert/update.

## 11. Kebijakan Retensi dan Penghapusan

- Data siswa, kelas, nilai, dan rapor yang telah dipakai dalam proses finalisasi tidak dihapus permanen melalui antarmuka normal.
- Data master yang tidak digunakan lagi dapat dinonaktifkan.
- Perubahan nilai menyimpan histori sebelum dan sesudah.
- Snapshot final dan audit log dilindungi dari perubahan biasa.
- Penghapusan dokumen harus mempertimbangkan keterkaitannya dengan dokumen final dan kebijakan sekolah.
- Masa retensi data dan backup perlu ditetapkan oleh sekolah sebelum produksi.

## 12. Hal yang Perlu Diputuskan Sebelum Migration Produksi

1. Apakah satu siswa dapat berpindah kelas lebih dari sekali dalam satu tahun pelajaran.
2. Apakah kehadiran hanya berupa rekap semester atau perlu data presensi harian.
3. Apakah pembimbing industri akan memiliki akun sendiri.
4. Formula nilai akhir dan aturan bobot per mata pelajaran.
5. Format dan isi snapshot rapor resmi.
6. Kebijakan peringkat dan ketuntasan.
7. Apakah satu siswa dapat memiliki lebih dari satu rapor untuk semester yang sama karena revisi atau jalur khusus.
8. Kebutuhan retensi dokumen dan backup.
9. Daftar data identitas siswa yang benar-benar diperlukan sekolah.
10. Apakah data orang tua/wali hanya disimpan sebagai kontak atau memerlukan relasi yang lebih rinci.

## 13. Kriteria Penerimaan Database

- Seluruh kelompok tabel yang dibutuhkan 24 modul telah dipetakan.
- Seluruh relasi utama menggunakan foreign key.
- Constraint untuk data unik, rentang nilai, dan tanggal telah ditentukan.
- Nilai kosong tidak dianggap nol.
- Histori perubahan nilai tersedia.
- Workflow persetujuan memiliki histori tindakan.
- Snapshot rapor final dapat dipertahankan sebagai versi yang tidak berubah.
- Role tidak dapat diberikan sendiri oleh pengguna biasa.
- RLS aktif pada seluruh tabel API dan policy telah diuji.
- Storage dokumen siswa menggunakan akses privat.
- Tidak ada secret service role pada frontend.
- Semua perubahan schema dikelola dengan SQL migration di Git.
- Migration dapat diterapkan secara berurutan pada database development yang kosong.

---

**Catatan implementasi:** Jangan langsung menjalankan rancangan ini sebagai migration produksi sebelum keputusan pada Bagian 12 dikonfirmasi. Setelah rancangan disetujui, tahap berikutnya adalah menyusun file SQL migration yang saling berurutan, lalu menguji constraint, RLS, dan workflow pada proyek Supabase development.
