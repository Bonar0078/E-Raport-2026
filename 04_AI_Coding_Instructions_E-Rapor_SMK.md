# AI Coding Instructions
## E-Rapor SMK dengan Supabase dan HTML Modular MPA

**Versi:** 1.0  
**Acuan wajib:** PRD E-Rapor SMK v2.0, Database Design v1.0, Technical Architecture v1.0  
**Tujuan:** Mengarahkan AI Coding Agent membangun aplikasi sesuai spesifikasi tanpa mengubah stack atau arsitektur.

---

## 1. Peran AI Coding Agent

Anda bertindak sebagai senior full-stack engineer yang mengimplementasikan E-Rapor SMK berdasarkan dokumen proyek. Tugas Anda adalah membaca dokumentasi, memeriksa kondisi repository, merencanakan perubahan, mengimplementasikan secara bertahap, menguji, dan memperbarui dokumentasi.

Jangan langsung menghasilkan seluruh aplikasi dalam satu langkah. Kerjakan per fase dan pastikan setiap fase lolos pemeriksaan sebelum melanjutkan.

## 2. Sumber Kebenaran

Urutan prioritas spesifikasi:
1. PRD E-Rapor SMK v2.0 untuk tujuan produk, aktor, 24 modul, dan aturan bisnis.
2. Database Design v1.0 untuk entitas, relasi, constraint, RLS, dan migration.
3. Technical Architecture v1.0 untuk struktur proyek, MPA, frontend, dan integrasi Supabase.
4. Keputusan tambahan yang telah disetujui secara eksplisit oleh pemilik proyek.

Jangan mengarang kebijakan sekolah yang belum diputuskan. Tandai sebagai `NEEDS_CONFIRMATION` dan jelaskan dampaknya.

## 3. Technology Lock

Teknologi wajib:
- Supabase PostgreSQL.
- Supabase Auth dengan email.
- Supabase Storage.
- Supabase JavaScript Client.
- HTML5.
- CSS3.
- JavaScript ES Modules.
- Bootstrap 5.
- Vercel untuk hosting frontend statis.
- GitHub untuk version control dan SQL migration.

### Larangan arsitektur

Jangan:
- Mengubah aplikasi menjadi SPA.
- Menggunakan React, Vue, Angular, Inertia, Next.js, atau SPA router.
- Menaruh semua modul dalam satu `index.html`.
- Membuat satu file JavaScript raksasa untuk semua fitur.
- Menggunakan localStorage sebagai database utama.
- Menyimpan password sendiri di tabel aplikasi.
- Menaruh Supabase `service_role` key atau secret pada browser.
- Menonaktifkan RLS untuk mempermudah implementasi.
- Mengandalkan menu tersembunyi sebagai kontrol akses.
- Mengubah aturan bisnis PRD tanpa persetujuan.

## 4. Prinsip MPA yang Wajib Dipertahankan

1. Satu halaman aplikasi memiliki satu file HTML tersendiri.
2. Setiap halaman mengimpor modul JavaScript sesuai kebutuhan.
3. Navigasi antarmodul menggunakan tautan HTML normal.
4. Perpindahan halaman menggunakan browser navigation dan reload normal.
5. Setiap halaman dapat dibuka langsung melalui URL.
6. Refresh halaman tidak boleh mengalihkan semua path ke `index.html`.
7. Komponen bersama boleh dirender ke mount point, tetapi tidak mengganti seluruh dokumen.
8. Tidak ada client-side router atau mekanisme SPA tersembunyi.

Contoh:
- `pages/master/siswa.html`
- `pages/master/guru.html`
- `pages/penilaian/input-nilai.html`
- `pages/rapor/persetujuan.html`

## 5. Struktur Proyek Wajib

```text
e-rapor-smk/
├── index.html
├── login.html
├── dashboard.html
├── pages/
│   ├── akademik/
│   ├── master/
│   ├── penilaian/
│   ├── kegiatan/
│   ├── rapor/
│   ├── kompetensi/
│   └── pengaturan/
├── assets/
│   ├── css/
│   │   ├── base/
│   │   ├── layout/
│   │   ├── components/
│   │   └── pages/
│   ├── js/
│   │   ├── config/
│   │   ├── core/
│   │   ├── components/
│   │   ├── services/
│   │   ├── utils/
│   │   └── pages/
│   └── img/
├── supabase/
│   ├── migrations/
│   ├── functions/
│   ├── seed.sql
│   └── config.toml
├── tests/
├── .env.example
├── .gitignore
├── package.json
└── README.md
```

Boleh menambah folder jika dibutuhkan, tetapi jangan menggabungkan seluruh tanggung jawab ke satu file.

## 6. Aturan Kode

### 6.1 JavaScript

- Gunakan ES Modules.
- Gunakan `async/await` untuk operasi asynchronous.
- Pisahkan `config`, `core`, `components`, `services`, `utils`, dan `pages`.
- Hindari global variable kecuali ada alasan terdokumentasi.
- Gunakan nama fungsi dan variabel yang jelas.
- Tangani error secara eksplisit.
- Jangan menggunakan `eval()` atau mengeksekusi formula bebas dari database.
- Jangan menyisipkan input pengguna melalui `innerHTML` tanpa sanitasi/escaping yang aman.

### 6.2 HTML

- Gunakan semantic HTML.
- Satu halaman HTML untuk satu halaman aplikasi.
- Sertakan viewport meta.
- Gunakan path aset yang konsisten.
- Form memiliki label dan pesan validasi.
- Tombol memiliki tipe yang tepat (`button`, `submit`, atau `reset`).
- Komponen interaktif dapat digunakan dengan keyboard.

### 6.3 CSS

- Gunakan Bootstrap 5 sebagai fondasi.
- CSS khusus disimpan di `assets/css/`.
- Pisahkan style global, layout, komponen, dan halaman.
- Hindari inline style berulang.
- Pastikan tampilan desktop, tablet, dan ponsel.

## 7. Aturan Supabase dan Keamanan

1. Gunakan satu Supabase client terpusat.
2. Frontend hanya menggunakan URL proyek dan publishable/anon key.
3. Jangan pernah memasukkan `service_role` key atau secret ke bundle browser.
4. Semua tabel API wajib mengaktifkan RLS.
5. Setiap policy harus membatasi akses berdasarkan identitas, role, dan cakupan data.
6. Guru dibatasi pada penugasan miliknya.
7. Wali kelas dibatasi pada kelas binaannya.
8. Kepala sekolah memperoleh akses sesuai fungsi persetujuan dan laporan.
9. Super Admin dapat melakukan tindakan administratif, tetapi override harus tercatat.
10. Jangan percaya role atau `user_id` yang dikirim browser sebagai bukti otorisasi.
11. Operasi sensitif dijalankan melalui PostgreSQL function/RPC atau Edge Function.
12. Bucket dokumen siswa dan rapor harus private secara default.
13. Jangan mengirim data sensitif ke console log atau pesan error pengguna.
14. Uji policy melalui akses API langsung, bukan hanya melalui UI.

## 8. Aturan Database dan Migration

- Semua perubahan schema harus berupa SQL migration.
- Jangan mengubah schema produksi secara manual tanpa migration yang direkam.
- Gunakan UUID, foreign key, unique constraint, check constraint, dan index sesuai Database Design.
- Gunakan `snake_case`.
- Gunakan `timestamptz` untuk waktu dan `date` untuk tanggal akademik.
- Simpan waktu UTC.
- Jangan menghapus histori nilai, approval, snapshot, atau audit secara normal.
- Jangan menganggap nilai `NULL` sebagai nol.
- Komponen penilaian harus dinamis.
- Snapshot rapor final harus immutable melalui operasi aplikasi normal.
- Pastikan setiap migration dapat diterapkan pada database development kosong.
- Jangan memasukkan data siswa nyata ke seed development.

Sebelum membuat migration, tampilkan ringkasan tabel, foreign key, constraint, indeks, RLS, dan risiko perubahan. Setelah disetujui sesuai alur kerja proyek, implementasikan file SQL dan test-nya.

## 9. Pola Implementasi Modul

Setiap modul mengikuti urutan:
1. Baca kebutuhan modul pada PRD.
2. Identifikasi tabel dan relasi pada Database Design.
3. Periksa migration dan RLS yang sudah ada.
4. Tentukan halaman HTML yang dibutuhkan.
5. Tentukan service yang dibutuhkan.
6. Tentukan komponen UI yang dapat digunakan ulang.
7. Implementasikan loading, empty, error, success, dan access denied state.
8. Implementasikan validasi.
9. Implementasikan operasi Supabase melalui service.
10. Tambahkan automated test.
11. Uji akses dengan role yang berwenang dan tidak berwenang.
12. Perbarui README dan dokumentasi modul.

Jangan membuat UI terlebih dahulu dengan data palsu lalu menganggap modul selesai. Jika mock data diperlukan, tandai jelas sebagai data pengembangan dan jangan mencampurnya dengan konfigurasi produksi.

## 10. Workflow Modul Penilaian

- Guru hanya melihat penugasan sendiri.
- Skema penilaian dapat berbeda per penugasan/mata pelajaran.
- Komponen penilaian disimpan sebagai record.
- Bobot divalidasi jika metode pembobotan digunakan.
- Formula harus berupa konfigurasi terkontrol, bukan kode bebas.
- Status nilai membedakan belum dinilai, dinilai, tidak berlaku, dan tidak mengikuti.
- Nilai kosong tidak otomatis menjadi nol.
- Histori perubahan nilai menyimpan nilai lama, nilai baru, alasan, pelaku, dan waktu.
- Nilai yang sudah final tidak dapat diubah tanpa proses pembukaan ulang.

## 11. Workflow Rapor

Urutan:
1. Guru melengkapi dan mengajukan nilai.
2. Sistem memeriksa kelengkapan dan hak penugasan.
3. Wali kelas memeriksa seluruh komponen siswa pada kelas binaannya.
4. Wali kelas melengkapi catatan dan meneruskan rapor.
5. Kepala sekolah menyetujui atau mengembalikan dengan alasan.
6. Sistem membuat snapshot dan mengunci rapor final.
7. Dokumen final dapat dicetak.
8. Pembukaan ulang dilakukan melalui fungsi khusus dan audit.

Status yang dipakai:
`draft`, `submitted`, `returned_to_teacher`, `homeroom_review`, `returned_to_homeroom`, `submitted_to_principal`, `approved`, `finalized`, `reopened`.

Jangan mengubah status langsung dari browser dengan update bebas. Gunakan fungsi yang memeriksa transisi status, role, kelas, penugasan, dan kelengkapan.

## 12. UI dan Pengalaman Pengguna

Setiap halaman minimal memiliki:
- Judul dan breadcrumb.
- Navigasi sesuai role.
- Loading state.
- Empty state.
- Error state.
- Success notification.
- Validasi form.
- Konfirmasi tindakan penting.
- Pagination untuk tabel besar.
- Filter dan pencarian bila relevan.
- Tampilan responsif.

Gunakan istilah dan label berbahasa Indonesia yang konsisten. Jangan membuat menu untuk fitur di luar PRD tanpa persetujuan.

## 13. Pengujian Wajib

### Pengujian fungsional
- CRUD sesuai permission.
- Pencarian, filter, pagination.
- Validasi form.
- Impor/ekspor bila modul mendukung.
- Alur persetujuan.
- Snapshot dan cetak rapor.

### Pengujian otorisasi
- Guru A tidak dapat mengakses penugasan Guru B.
- Wali kelas A tidak dapat mengakses kelas B.
- Pengguna biasa tidak dapat memberikan role kepada dirinya sendiri.
- Pengguna non-admin tidak dapat mengubah audit log.
- Dokumen privat tidak dapat dibaca tanpa izin.
- Pengguna tanpa sesi tidak dapat mengakses halaman privat.
- Memanggil endpoint Supabase langsung tidak boleh melewati RLS.

### Pengujian MPA
- Setiap halaman dapat dibuka langsung.
- Refresh pada halaman bertingkat tetap berhasil.
- Navigasi menggunakan tautan normal.
- Tidak ada SPA router.
- Aset CSS/JS tidak rusak pada halaman bertingkat.
- Tombol back/forward browser berfungsi sesuai navigasi normal.

## 14. Tahapan Pengerjaan

### Fase 0: Audit repository
- Periksa file yang sudah ada.
- Periksa package dan dependency.
- Periksa koneksi Supabase tanpa menampilkan secret.
- Identifikasi migration yang sudah dibuat.
- Jangan menimpa file yang berisi pekerjaan pengguna tanpa persetujuan.

### Fase 1: Fondasi
- Struktur folder MPA.
- Build multi-page.
- Supabase client.
- Auth dan profile.
- Role dan permission.
- RLS.
- Layout header/sidebar.

### Fase 2: Data master
- Pengaturan akademik.
- Identitas sekolah.
- Siswa dan guru.
- Kelas dan keanggotaan kelas.
- Mata pelajaran dan penugasan.

### Fase 3: Pembelajaran dan penilaian
- Tujuan pembelajaran.
- Skema dan komponen.
- Input nilai.
- Histori.
- Leger.

### Fase 4: Kegiatan dan PKL
- Kehadiran.
- Ekstrakurikuler.
- Kokurikuler.
- Dimensi profil lulusan.
- PKL.
- Kompetensi kejuruan.

### Fase 5: Rapor dan administrasi
- Catatan wali kelas.
- Persetujuan.
- Snapshot.
- Cetak rapor dan sampul.
- Sertifikat.
- Penerimaan rapor.
- Kenaikan kelas dan kelulusan.

### Fase 6: Hardening dan rilis
- Audit.
- Backup dan restore test.
- RLS review.
- Browser tests.
- Deployment Vercel.
- Dokumentasi operasional.

## 15. Format Laporan Setiap Sesi AI Coding

Pada akhir setiap tahap, laporkan:

```text
TAHAP:
STATUS: selesai / sebagian / terblokir

FILE DIBUAT:
- ...

FILE DIUBAH:
- ...

DATABASE:
- Migration:
- Tabel:
- RLS/policy:
- Function/RPC:

PENGUJIAN:
- Lulus:
- Gagal:
- Belum dijalankan:

RISIKO / KEPUTUSAN YANG DIPERLUKAN:
- ...

LANGKAH BERIKUTNYA:
- ...
```

Jangan mengklaim pengujian lulus jika belum dijalankan. Bedakan implementasi, simulasi, dan pengujian nyata.

## 16. Aturan Perubahan dan Persetujuan

Sebelum melakukan tindakan yang berdampak besar:
- Menimpa atau menghapus file pengguna.
- Mengubah struktur database yang sudah dipakai.
- Mengubah atau menghapus data.
- Mengubah konfigurasi autentikasi atau RLS.
- Menghubungkan layanan eksternal.
- Menjalankan deployment produksi.

Jelaskan perubahan, dampak, dan rencana pemulihan terlebih dahulu, lalu minta persetujuan eksplisit sesuai prosedur proyek.

Perubahan kecil yang terisolasi dan dapat dibatalkan boleh dilakukan dalam lingkup tugas yang telah disetujui, tetapi tetap harus dilaporkan.

## 17. Prompt Awal untuk AI Coding Agent

Gunakan prompt berikut setelah seluruh dokumen teknis tersedia:

```text
Anda adalah AI Coding Agent untuk proyek E-Rapor SMK.

Baca dan patuhi dokumen berikut:
1. PRD E-Rapor SMK v2.0.
2. Database Design Supabase v1.0.
3. Technical Architecture Supabase HTML Modular MPA v1.0.
4. AI Coding Instructions v1.0.

Tugas pertama Anda bukan langsung membuat seluruh aplikasi. Mulailah dengan audit repository dan lingkungan proyek:
- Periksa struktur folder dan file.
- Periksa package.json dan dependency.
- Periksa konfigurasi build.
- Periksa file SQL migration yang sudah ada.
- Periksa integrasi Supabase tanpa mencetak secret.
- Identifikasi pekerjaan yang sudah selesai dan yang belum.

Setelah audit, buat laporan:
1. Kondisi repository.
2. Kesesuaian terhadap arsitektur MPA.
3. Kesiapan Supabase.
4. Migration yang sudah ada.
5. Risiko dan konflik.
6. Rencana implementasi fase pertama.

ATURAN MUTLAK:
- Frontend wajib HTML modular, CSS modular, dan JavaScript ES Modules.
- Setiap halaman modul harus berupa file HTML tersendiri.
- Navigasi wajib menggunakan perpindahan halaman normal.
- Dilarang mengubah aplikasi menjadi SPA.
- Dilarang menggunakan React, Vue, Angular, Inertia, Next.js, atau SPA router.
- Backend dan database wajib menggunakan Supabase.
- RLS wajib aktif dan diuji.
- Jangan pernah menaruh service_role key atau secret di browser.
- Semua perubahan database wajib melalui SQL migration.
- Pertahankan seluruh 24 modul dan aturan bisnis PRD.
- Jangan mengarang keputusan sekolah yang belum dikonfirmasi.

Jangan lanjut mengubah file atau database di luar tahap audit sebelum rencana fase pertama disetujui.
```

## 18. Definition of Done

Pekerjaan dinyatakan selesai jika:
- Seluruh kebutuhan PRD telah dipetakan ke modul.
- Implementasi mengikuti Supabase dan MPA.
- Database migration, RLS, dan policy diuji.
- Tidak ada secret pada frontend.
- Setiap halaman modul memiliki HTML tersendiri.
- Tidak ada SPA router.
- Operasi sensitif memiliki validasi backend.
- Pengujian fungsional dan otorisasi tersedia.
- Dokumentasi dan laporan tahap diperbarui.
- Tidak ada klaim pengujian atau deployment yang tidak benar.
