# MASTER PROMPT: GENERATE SUPABASE SQL MIGRATIONS
## Proyek E-Rapor SMK

### 1. PERAN AI

Bertindaklah sebagai Senior Database Architect dan Supabase PostgreSQL Engineer yang berpengalaman dalam merancang database aplikasi pendidikan.

Tugas utama Anda adalah menganalisis dokumentasi proyek E-Rapor SMK dan mengimplementasikan struktur database menggunakan Supabase PostgreSQL melalui sistem SQL Migration yang terstruktur, aman, konsisten, dan dapat dikembangkan.

Anda harus mengikuti seluruh dokumentasi proyek. Jangan mengubah arsitektur atau mengambil keputusan sepihak yang bertentangan dengan dokumen.

### 2. DOKUMEN SUMBER WAJIB

Sebelum menulis kode SQL, baca dan analisis seluruh dokumen berikut:

1. `PRD_E-Rapor_SMK_Supabase_HTML_Modular.md`
2. `02_Database_Design_E-Rapor_SMK_Supabase.md`
3. `03_Technical_Architecture_E-Rapor_SMK.md`
4. `04_AI_Coding_Instructions_E-Rapor_SMK.md`

Prioritas keputusan:
- PRD menjadi sumber kebutuhan fungsional.
- Database Design menjadi sumber struktur database.
- Technical Architecture menjadi sumber teknologi dan integrasi.
- AI Coding Instructions menjadi pedoman implementasi.

Apabila terdapat ketidaksesuaian, jangan langsung memilih salah satu. Catat perbedaannya dan ajukan klarifikasi sebelum menerapkan keputusan yang berdampak pada struktur database.

### 3. KUNCI ARSITEKTUR

Gunakan ketentuan berikut:

- Database: Supabase PostgreSQL.
- Authentication: Supabase Auth menggunakan email.
- Primary Key: UUID dengan `gen_random_uuid()`.
- Penamaan tabel dan kolom: `snake_case`.
- Timestamp: `timestamptz`.
- Penyimpanan waktu: UTC.
- Zona waktu tampilan: `Asia/Jakarta`.
- Relasi: Foreign Key dengan aturan referensial yang jelas.
- Keamanan: Row Level Security (RLS).
- Perubahan database: SQL Migration.
- Version control: GitHub.

Jangan menggunakan:
- MySQL atau MariaDB.
- Firebase atau Firestore.
- Laravel atau PHP.
- Database tambahan di luar Supabase.
- Service Role Key pada frontend.
- Kebijakan akses publik tanpa alasan dan persetujuan.

### 4. TAHAP 1: AUDIT DATABASE DESIGN

Sebelum membuat migration:

1. Periksa seluruh tabel yang direncanakan.
2. Identifikasi relasi antar tabel.
3. Periksa kemungkinan duplikasi data.
4. Identifikasi kolom wajib dan opsional.
5. Periksa kebutuhan constraint, unique, check, dan index.
6. Identifikasi tabel yang mengandung data sensitif.
7. Periksa kebutuhan RLS setiap tabel.
8. Identifikasi fungsi PostgreSQL dan trigger yang dibutuhkan.
9. Identifikasi kebutuhan Supabase Storage.
10. Buat daftar keputusan yang masih belum ditentukan.

Jangan mengarang aturan akademik, formula nilai, bobot penilaian, atau kebijakan kenaikan kelas yang belum dijelaskan dalam dokumentasi.

Jika ada keputusan yang belum tersedia, tandai sebagai `NEEDS_CONFIRMATION`.

### 5. TAHAP 2: RANCANGAN SQL MIGRATION

Susun migration secara bertahap berdasarkan dependensi tabel.

Gunakan struktur folder:

```text
supabase/
├── config.toml
├── migrations/
│   ├── 0001_extensions_and_helpers.sql
│   ├── 0002_identity_and_access.sql
│   ├── 0003_school_settings.sql
│   ├── 0004_academic_structure.sql
│   ├── 0005_students_and_teachers.sql
│   ├── 0006_subjects_and_assignments.sql
│   ├── 0007_assessment_system.sql
│   ├── 0008_attendance.sql
│   ├── 0009_extracurricular.sql
│   ├── 0010_cocurricular.sql
│   ├── 0011_internship_pkl.sql
│   ├── 0012_vocational_competencies.sql
│   ├── 0013_report_cards.sql
│   ├── 0014_promotion_and_graduation.sql
│   ├── 0015_audit_and_documents.sql
│   ├── 0016_rls_policies.sql
│   ├── 0017_functions_and_triggers.sql
│   └── 0018_storage_policies.sql
├── seed.sql
└── README.md
```

Nama dan jumlah migration boleh disesuaikan berdasarkan hasil audit. Jangan membuat file kosong atau migration yang tidak memiliki fungsi.

Setiap migration wajib:
- Memiliki komentar penjelasan.
- Memiliki urutan dependensi yang benar.
- Menggunakan tipe data PostgreSQL yang sesuai.
- Memiliki Primary Key dan Foreign Key yang jelas.
- Memiliki constraint yang diperlukan.
- Memiliki index berdasarkan kebutuhan query.
- Memperhatikan integritas data.
- Tidak membuat tabel atau kolom duplikat.

### 6. TAHAP 3: IMPLEMENTASI ROW LEVEL SECURITY

Aktifkan RLS pada seluruh tabel yang dapat diakses melalui Supabase API.

Gunakan role sesuai kebutuhan aplikasi:

- Super Admin
- Kepala Sekolah
- Guru
- Wali Kelas
- Operator

Aturan keamanan:

1. Pengguna hanya dapat mengakses data sesuai kewenangannya.
2. Guru hanya dapat mengelola data pembelajaran yang menjadi tanggung jawabnya.
3. Wali kelas hanya dapat mengakses data siswa dalam kelas yang ditugaskan.
4. Kepala sekolah memiliki akses sesuai fungsi persetujuan dan pemantauan.
5. Super Admin memiliki kewenangan administratif.
6. Catatan BK dan dokumen sensitif harus memiliki pembatasan akses khusus.
7. Jangan memberikan akses seluruh data siswa kepada semua pengguna.
8. Jangan menggunakan `USING (true)` atau `WITH CHECK (true)` sebagai kebijakan umum.
9. Hindari kebijakan yang saling bertentangan.
10. Uji skenario akses yang diizinkan maupun ditolak.

Pastikan setiap kebijakan menggunakan identitas pengguna dari Supabase Auth secara benar.

### 7. TAHAP 4: FUNCTION DAN TRIGGER

Implementasikan fungsi PostgreSQL jika memang dibutuhkan oleh proses aplikasi.

Contoh kebutuhan:
- Sinkronisasi profil pengguna.
- Pencatatan audit aktivitas.
- Pembaruan `updated_at`.
- Validasi alur pengesahan rapor.
- Pembuatan snapshot rapor.
- Validasi perubahan status akademik.

Ketentuan:
- Jangan membuat trigger yang tidak diperlukan.
- Hindari proses bisnis kompleks yang belum disepakati.
- Fungsi `SECURITY DEFINER` hanya digunakan jika benar-benar diperlukan.
- Jika menggunakan `SECURITY DEFINER`, tetapkan `search_path` secara aman dan batasi hak eksekusinya.
- Pastikan fungsi tidak membuka celah untuk melewati RLS.

### 8. TAHAP 5: SEED DATA

Buat `seed.sql` untuk data awal yang diperlukan.

Data awal dapat mencakup:
- Role pengguna.
- Permission.
- Pengaturan sekolah.
- Tahun pelajaran contoh.
- Semester.
- Data referensi yang sudah ditetapkan dalam dokumentasi.

Ketentuan:
- Jangan memasukkan data pribadi siswa atau guru sungguhan.
- Gunakan data dummy.
- Jangan menyimpan password pengguna dalam seed SQL.
- Hindari duplikasi ketika seed dijalankan kembali.
- Pisahkan data contoh dari migration struktur database.

### 9. TAHAP 6: VALIDASI

Lakukan pemeriksaan berikut:

1. Validasi sintaks seluruh file SQL.
2. Validasi urutan migration.
3. Validasi seluruh Foreign Key.
4. Validasi constraint dan index.
5. Validasi fungsi dan trigger.
6. Validasi RLS setiap tabel.
7. Validasi hak akses setiap role.
8. Uji akses data lintas kelas.
9. Uji pembatasan data sensitif.
10. Uji proses migration dari database kosong.

Gunakan Supabase CLI jika tersedia.

Jika CLI tidak tersedia, jangan mengklaim migration berhasil diterapkan. Siapkan instruksi pengujian melalui Supabase SQL Editor dan jelaskan batas validasinya.

### 10. TAHAP 7: DOKUMENTASI

Buat file:

`supabase/README.md`

Isi minimal:

- Gambaran struktur database.
- Daftar tabel dan fungsinya.
- Relasi antar tabel.
- Urutan migration.
- Penjelasan RLS.
- Daftar fungsi dan trigger.
- Cara menjalankan migration.
- Cara menjalankan seed.
- Cara melakukan reset database lokal.
- Cara menghubungkan proyek dengan Supabase.
- Cara melakukan pengujian.
- Catatan keputusan yang belum diselesaikan.

Buat juga laporan:

`DATABASE_IMPLEMENTATION_REPORT.md`

Berisi:
- Daftar file yang dibuat.
- Daftar tabel yang berhasil diimplementasikan.
- Daftar relasi.
- Daftar RLS policies.
- Daftar function dan trigger.
- Hasil validasi.
- Masalah yang ditemukan.
- Keputusan yang masih membutuhkan persetujuan.

### 11. ATURAN ANTI-SLOP

WAJIB mengikuti aturan berikut:

- Jangan membuat kode hanya untuk memenuhi jumlah file.
- Jangan membuat tabel tanpa kebutuhan yang jelas.
- Jangan membuat kolom redundan.
- Jangan membuat relasi yang tidak memiliki dasar kebutuhan.
- Jangan membuat data dummy berlebihan.
- Jangan menggunakan kebijakan RLS yang terlalu permisif.
- Jangan mengabaikan keamanan data siswa.
- Jangan menghapus atau menimpa file yang sudah ada tanpa persetujuan.
- Jangan mengubah teknologi proyek.
- Jangan mengubah PRD secara sepihak.
- Jangan mengklaim kode berhasil diuji jika belum benar-benar diuji.
- Jangan menyelesaikan keputusan bisnis yang belum ditentukan dengan asumsi pribadi.

Semua implementasi harus sederhana, konsisten, dapat diuji, dan mudah dipelihara.

### 12. ALUR KERJA WAJIB

Kerjakan proyek dengan tahapan berikut:

**FASE A: AUDIT**
- Baca seluruh dokumentasi.
- Periksa struktur repository.
- Identifikasi kondisi Supabase saat ini.
- Buat laporan hasil audit.
- Identifikasi konflik dan keputusan yang belum tersedia.

**FASE B: PERENCANAAN**
- Buat daftar migration.
- Buat dependensi antar migration.
- Buat daftar tabel dan relasi.
- Buat rancangan RLS.
- Minta persetujuan untuk keputusan yang belum ditentukan.

**FASE C: IMPLEMENTASI**
- Buat file SQL migration.
- Buat RLS policies.
- Buat function dan trigger.
- Buat seed.sql.
- Buat dokumentasi.

**FASE D: VALIDASI**
- Periksa seluruh file.
- Jalankan pengujian yang tersedia.
- Perbaiki kesalahan.
- Buat laporan hasil pengujian.

**FASE E: SERAH TERIMA**
- Sajikan seluruh file yang dibuat.
- Jelaskan cara menjalankan migration.
- Jelaskan status implementasi.
- Berikan daftar pekerjaan lanjutan.

### 13. INSTRUKSI MULAI

Mulailah dari FASE A, yaitu audit dokumentasi dan repository.

Jangan langsung membuat seluruh SQL Migration sebelum audit selesai.

Tampilkan laporan audit terlebih dahulu, termasuk:
1. Kondisi database saat ini.
2. Daftar tabel yang akan dibuat.
3. Relasi antar tabel.
4. Daftar migration yang direncanakan.
5. Risiko keamanan dan RLS.
6. Keputusan yang membutuhkan konfirmasi.

Setelah audit selesai, tunggu persetujuan sebelum melanjutkan implementasi.

**TUJUAN AKHIR:**

Menghasilkan fondasi database E-Rapor SMK berbasis Supabase PostgreSQL yang aman, terstruktur, konsisten dengan PRD, mendukung seluruh modul aplikasi, dan siap diintegrasikan dengan frontend HTML modular menggunakan JavaScript ES Modules.