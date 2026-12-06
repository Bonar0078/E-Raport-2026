# PRD Final E-Rapor SMK
## Revisi Arsitektur Supabase dan HTML Modular Multi-Page

**Versi:** 2.0  
**Status:** Draf untuk persetujuan teknis  
**Platform:** Responsive Web Application  
**Cakupan:** Single school  
**Arsitektur:** Modular Multi-Page Application (MPA), bukan SPA  
**Backend:** Supabase  
**Database:** PostgreSQL melalui Supabase  
**Frontend:** HTML5, CSS3, JavaScript ES Modules  
**UI Framework:** Bootstrap 5 dengan CSS modular  
**Hosting frontend:** Vercel  
**Version control:** GitHub  

---

## 1. Ringkasan Produk

E-Rapor SMK adalah aplikasi web untuk mengelola data akademik, proses penilaian, kegiatan peserta didik, PKL, persetujuan rapor, dan penerbitan dokumen hasil belajar.

Aplikasi mengadopsi pola antarmuka referensi Raport Kita berdasarkan screenshot yang diberikan: dashboard progres, sidebar, tabel administrasi, formulir, dan pratinjau dokumen. Screenshot tidak membuktikan teknologi atau perilaku internal aplikasi referensi; bagian tersebut tidak dijadikan asumsi.

Aplikasi dibangun sebagai **Modular Multi-Page Application (MPA)**. Setiap fitur atau modul utama mempunyai halaman HTML tersendiri. Perpindahan halaman menggunakan navigasi browser normal melalui tautan atau formulir, bukan SPA, bukan satu file HTML yang memuat seluruh modul, dan bukan client-side router.

Supabase menyediakan layanan database PostgreSQL, autentikasi, penyimpanan file, serta kontrol akses melalui Row Level Security (RLS). Frontend statis di-deploy ke Vercel dan berkomunikasi dengan Supabase menggunakan Supabase JavaScript Client.

## 2. Keputusan Produk dan Teknologi

| Aspek | Keputusan |
|---|---|
| Cakupan | Seluruh 24 modul pada PRD |
| Sekolah | Satu sekolah |
| Kurikulum | Dapat dikonfigurasi |
| Penilaian | Fleksibel per mata pelajaran/penugasan |
| PKL | Terintegrasi |
| Persetujuan | Guru → Wali Kelas → Kepala Sekolah |
| Role | Super Admin, Guru, Wali Kelas, Kepala Sekolah |
| Backend service | Supabase |
| Database | Supabase PostgreSQL |
| Autentikasi | Supabase Auth, menggunakan email |
| Frontend | HTML5, CSS3, JavaScript ES Modules |
| UI framework | Bootstrap 5 + CSS modular |
| Arsitektur frontend | Modular MPA, satu halaman HTML per halaman/fungsi |
| Hosting | Vercel |
| Repository | GitHub |
| File storage | Supabase Storage |
| Server-side logic khusus | PostgreSQL functions/RPC dan Supabase Edge Functions bila diperlukan |

Role Admin terpisah tidak digunakan. Kewenangan administrasi sistem berada pada Super Admin. Tidak dibuat akun siswa/orang tua pada versi awal kecuali diputuskan kemudian.

### 2.1 Prinsip arsitektur MPA

1. Setiap halaman utama dibuat sebagai file HTML terpisah.
2. Setiap halaman hanya memuat JavaScript dan CSS yang dibutuhkan halaman tersebut.
3. Komponen bersama seperti navigasi, sidebar, header, footer, modal, dan notifikasi dibuat modular agar dapat digunakan ulang.
4. Navigasi antarhalaman menggunakan URL dan pemuatan halaman normal.
5. Tidak menggunakan React, Vue, Angular, Inertia, Next.js, atau framework SPA pada implementasi frontend versi ini.
6. Tidak membuat satu `index.html` besar yang menampung seluruh modul.
7. JavaScript menggunakan ES Modules (`import` dan `export`) agar fungsi dapat dipisahkan berdasarkan tanggung jawab.
8. Setiap halaman memeriksa sesi dan hak akses. Pemeriksaan frontend hanya untuk pengalaman pengguna; keamanan data tetap wajib diterapkan melalui RLS dan validasi sisi server/database.
9. URL halaman yang dibuka langsung harus tetap berfungsi setelah deployment dan refresh browser.
10. Gunakan konfigurasi rewrite Vercel hanya jika diperlukan untuk URL bersih. Jangan mengubah perilaku MPA menjadi SPA fallback.

## 3. Tujuan dan Indikator Keberhasilan

1. Guru dapat mengelola nilai hanya untuk penugasan yang dimilikinya.
2. Wali kelas dapat memeriksa kelengkapan rapor siswa pada kelas binaannya.
3. Kepala sekolah dapat menyetujui atau mengembalikan rapor.
4. Nilai akhir dihitung dari skema yang dapat dikonfigurasi.
5. Rapor final memiliki snapshot yang tidak berubah saat data master berubah.
6. Data PKL dapat dikelola dan dinilai.
7. Dokumen rapor dan dokumen pendukung dapat diekspor ke PDF.
8. Perubahan data penting dapat ditelusuri melalui audit log.
9. Pengguna dapat membuka halaman modul secara langsung melalui URL sesuai hak aksesnya.
10. Seluruh halaman utama menggunakan komponen dan pola UI yang konsisten tanpa menggandakan kode komponen bersama.

## 4. Di Luar Cakupan Versi Awal

- Portal login mandiri siswa dan orang tua.
- Pembayaran sekolah.
- Integrasi otomatis ke sistem eksternal/Dapodik.
- Aplikasi mobile native.
- Tanda tangan elektronik tersertifikasi.
- Pengiriman WhatsApp/email otomatis. Fitur tersebut dapat dipertimbangkan pada fase lanjutan.
- Arsitektur SPA dan client-side router.
- Backend Laravel atau server aplikasi khusus yang menggantikan Supabase.

## 5. Aktor dan Kewenangan

### 5.1 Super Admin

Mengelola konfigurasi sekolah, tahun pelajaran, semester, kurikulum, data master, pengguna, role/permission, konfigurasi storage, backup, dan tindakan administratif khusus. Tindakan override harus menyertakan alasan dan tercatat.

### 5.2 Guru

Melihat penugasan sendiri; mengelola TP dan nilai sesuai kewenangan penugasan; mengelola komponen penilaian yang diizinkan; mengajukan nilai; mengelola penilaian kegiatan/PKL apabila ditugaskan sebagai pembimbing.

### 5.3 Wali Kelas

Melihat siswa pada kelas binaan; memeriksa kelengkapan nilai, kehadiran, ekstrakurikuler, kokurikuler, PKL jika relevan; membuat catatan wali kelas; memvalidasi dan meneruskan rapor kepada kepala sekolah.

### 5.4 Kepala Sekolah

Melihat rekap seluruh sekolah; memeriksa dan menyetujui atau mengembalikan rapor; melakukan finalisasi sesuai kewenangan; melihat laporan dan audit terbatas.

**Prinsip:** akses ditentukan oleh role sekaligus cakupan data (penugasan guru, kelas binaan, dan kewenangan sekolah). Menyembunyikan menu di frontend bukan pengamanan. RLS, kebijakan akses Storage, dan fungsi database yang relevan wajib memeriksa hak akses.

## 6. Struktur Frontend Modular

### 6.1 Struktur direktori yang disarankan

```text
e-rapor-smk/
├── index.html
├── login.html
├── dashboard.html
├── pages/
│   ├── akademik/
│   │   ├── tahun-pelajaran.html
│   │   ├── semester.html
│   │   ├── kurikulum.html
│   │   ├── kelas.html
│   │   └── penugasan.html
│   ├── master/
│   │   ├── siswa.html
│   │   ├── guru.html
│   │   ├── orang-tua.html
│   │   ├── mata-pelajaran.html
│   │   └── anggota-kelas.html
│   ├── penilaian/
│   │   ├── tujuan-pembelajaran.html
│   │   ├── input-nilai.html
│   │   └── leger.html
│   ├── kegiatan/
│   │   ├── kehadiran.html
│   │   ├── ekstrakurikuler.html
│   │   ├── kokurikuler.html
│   │   ├── dimensi-profil.html
│   │   └── pkl.html
│   ├── rapor/
│   │   ├── catatan-wali-kelas.html
│   │   ├── cetak-rapor.html
│   │   ├── cetak-sampul.html
│   │   ├── sertifikat.html
│   │   ├── penerima-rapor.html
│   │   └── persetujuan.html
│   ├── kompetensi/
│   │   ├── kompetensi-kejuruan.html
│   │   ├── kenaikan-kelas.html
│   │   └── kelulusan.html
│   └── pengaturan/
│       ├── identitas-sekolah.html
│       ├── pengguna.html
│       ├── hak-akses.html
│       ├── audit-log.html
│       └── backup.html
├── assets/
│   ├── css/
│   │   ├── base/
│   │   │   ├── variables.css
│   │   │   ├── reset.css
│   │   │   └── typography.css
│   │   ├── layout/
│   │   │   ├── app-shell.css
│   │   │   ├── sidebar.css
│   │   │   └── header.css
│   │   ├── components/
│   │   │   ├── buttons.css
│   │   │   ├── forms.css
│   │   │   ├── tables.css
│   │   │   ├── cards.css
│   │   │   └── alerts.css
│   │   ├── pages/
│   │   │   ├── dashboard.css
│   │   │   ├── students.css
│   │   │   ├── grading.css
│   │   │   └── report.css
│   │   └── app.css
│   ├── js/
│   │   ├── config/
│   │   │   └── supabase-client.js
│   │   ├── core/
│   │   │   ├── auth-guard.js
│   │   │   ├── permissions.js
│   │   │   ├── page-init.js
│   │   │   ├── navigation.js
│   │   │   └── notifications.js
│   │   ├── components/
│   │   │   ├── sidebar.js
│   │   │   ├── header.js
│   │   │   ├── footer.js
│   │   │   ├── modal.js
│   │   │   └── data-table.js
│   │   ├── services/
│   │   │   ├── student-service.js
│   │   │   ├── teacher-service.js
│   │   │   ├── grading-service.js
│   │   │   ├── report-service.js
│   │   │   └── storage-service.js
│   │   ├── utils/
│   │   │   ├── validators.js
│   │   │   ├── formatters.js
│   │   │   ├── export-pdf.js
│   │   │   └── export-excel.js
│   │   └── pages/
│   │       ├── login.js
│   │       ├── dashboard.js
│   │       ├── students.js
│   │       ├── grading.js
│   │       └── report.js
│   └── img/
├── supabase/
│   ├── migrations/
│   ├── functions/
│   ├── seed.sql
│   └── config.toml
├── tests/
│   ├── authorization/
│   ├── database/
│   └── workflows/
├── .env.example
├── .gitignore
├── package.json
└── README.md
```

Struktur di atas merupakan rancangan awal. File halaman dapat ditambah atau dipecah sesuai kebutuhan, tetapi prinsip satu halaman HTML untuk satu halaman aplikasi harus dipertahankan.

### 6.2 Aturan implementasi halaman

- `login.html` khusus autentikasi.
- `dashboard.html` menjadi halaman awal setelah login.
- Setiap halaman modul mempunyai file HTML sendiri di dalam folder `pages/`.
- File HTML memuat komponen layout bersama dan file JavaScript halaman terkait.
- Komponen bersama dapat dirender melalui fungsi JavaScript modular ke elemen mount yang disediakan, misalnya `#app-sidebar` dan `#app-header`.
- Pemanggilan komponen bersama tidak boleh mengambil alih seluruh dokumen atau mengganti seluruh aplikasi menjadi SPA.
- Gunakan tautan HTML biasa seperti `<a href="/pages/master/siswa.html">` untuk navigasi.
- Formulir menggunakan validasi HTML dan JavaScript, lalu memanggil service yang berkomunikasi dengan Supabase.
- Hindari menempatkan query database, aturan bisnis, dan manipulasi UI dalam satu file JavaScript.
- Gunakan `type="module"` untuk file JavaScript halaman.
- Halaman yang tidak memiliki sesi valid harus diarahkan ke `login.html`.
- Halaman yang tidak memiliki izin harus menampilkan pesan akses ditolak dan tidak menjalankan operasi data.

### 6.3 Pola halaman

Setiap halaman modul setidaknya memiliki:
1. Metadata halaman dan judul.
2. Mount point header dan sidebar.
3. Breadcrumb atau penanda lokasi halaman.
4. Area konten utama.
5. Komponen pencarian/filter bila diperlukan.
6. Tabel atau formulir sesuai fungsi modul.
7. Area notifikasi dan konfirmasi tindakan.
8. JavaScript halaman yang mengimpor service terkait.
9. Penanganan loading, data kosong, error, dan akses ditolak.

## 7. Arsitektur Backend Supabase

### 7.1 Layanan Supabase

| Layanan | Penggunaan |
|---|---|
| Supabase Database | Penyimpanan seluruh data akademik dan transaksi aplikasi |
| Supabase Auth | Login email, logout, pemulihan/reset password, dan pengelolaan sesi |
| Supabase Storage | Logo, dokumen pendukung, file impor, dan dokumen hasil ekspor bila disimpan |
| Row Level Security | Pembatasan akses data berdasarkan role dan cakupan kewenangan |
| PostgreSQL Functions/RPC | Operasi atomik dan aturan bisnis yang perlu dijalankan di database |
| Supabase Edge Functions | Proses server-side yang membutuhkan secret, integrasi eksternal, atau validasi khusus |

### 7.2 Koneksi frontend

Frontend menggunakan `@supabase/supabase-js` melalui satu client terpusat di `assets/js/config/supabase-client.js`.

Konfigurasi publik frontend menggunakan:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY` atau publishable key yang disediakan proyek Supabase.

Kunci `service_role` atau secret key tidak boleh dimasukkan ke HTML, JavaScript browser, repository publik, atau variabel frontend yang dikirim ke browser. Operasi yang membutuhkan hak istimewa harus dijalankan melalui Edge Function atau mekanisme server-side yang aman.

### 7.3 Prinsip keamanan database

1. RLS diaktifkan pada seluruh tabel yang dapat diakses melalui API.
2. Setiap policy diuji untuk operasi `SELECT`, `INSERT`, `UPDATE`, dan `DELETE` sesuai kebutuhan.
3. Hak akses tidak hanya didasarkan pada role, tetapi juga relasi pengguna dengan profil guru, penugasan, kelas binaan, dan kewenangan sekolah.
4. Data sensitif seperti catatan BK atau dokumen terbatas harus dipisahkan dan memiliki policy khusus apabila kelak masuk cakupan sistem.
5. Jangan mengandalkan penyembunyian tombol atau menu frontend sebagai kontrol keamanan.
6. Validasi penting dan transisi status dijalankan kembali di database atau Edge Function.
7. Storage bucket dibuat private secara default untuk dokumen yang mengandung data siswa.
8. Akses file menggunakan policy Storage dan signed URL dengan masa berlaku sesuai kebutuhan.
9. Setiap operasi administratif penting menyimpan pelaku, waktu, objek yang diubah, dan alasan bila diperlukan.
10. Uji akses lintas siswa, kelas, penugasan, dan role sebelum rilis.

### 7.4 Transaksi dan proses penting

Operasi yang harus konsisten sebagai satu transaksi, seperti persetujuan akhir, pembuatan snapshot rapor, finalisasi, dan pembukaan ulang, tidak boleh dilakukan sebagai rangkaian query browser yang terpisah tanpa perlindungan.

Gunakan PostgreSQL function/RPC yang tervalidasi untuk operasi database atomik. Edge Functions digunakan jika proses membutuhkan secret atau layanan eksternal. Fungsi harus memverifikasi identitas dan kewenangan pemanggil, bukan mempercayai parameter role dari browser.

### 7.5 Migrasi database

- Semua perubahan struktur database disimpan sebagai file SQL migration di repository Git.
- Penamaan tabel dan kolom menggunakan `snake_case`.
- Primary key menggunakan UUID dengan default `gen_random_uuid()` kecuali ada alasan teknis yang terdokumentasi.
- Waktu menggunakan `timestamptz`; tanggal akademik menggunakan `date` bila sesuai.
- Penyimpanan waktu menggunakan UTC dan tampilan aplikasi menggunakan zona waktu `Asia/Jakarta`.
- Gunakan foreign key, unique constraint, check constraint, dan index yang relevan.
- Hindari menyimpan data turunan yang dapat dihitung kecuali diperlukan untuk snapshot atau performa dan memiliki strategi konsistensi.
- Setiap tabel yang terekspos melalui Supabase API harus memiliki RLS dan policy yang diuji.
- Perubahan schema dilakukan melalui migration, bukan perubahan manual yang tidak tercatat di repository.
- Sediakan seed data untuk data referensi non-produksi dan data awal yang memang diperlukan.

### 7.6 Backup dan pemulihan

Backup harus mengikuti kemampuan dan konfigurasi paket Supabase yang digunakan. Selain fitur backup yang tersedia pada proyek, siapkan prosedur ekspor/backup terjadwal yang sesuai kebutuhan operasional sekolah. Backup harus mencakup database dan file Storage yang diperlukan. Lakukan uji restore berkala dan dokumentasikan target pemulihan serta penanggung jawabnya.

## 8. Modul dan Kebutuhan Fungsional

### 01 Dashboard

- Menampilkan statistik siswa, kelas, guru, dan progres pengolahan rapor.
- Menampilkan tugas yang menunggu tindakan pengguna.
- Menampilkan progres berdasarkan semester dan kelas sesuai hak akses.
- Menyediakan tautan menuju halaman modul terkait.

### 02 Pengaturan Akademik

- Mengelola tahun pelajaran dan semester.
- Mengelola kurikulum, fase, tingkat, program dan konsentrasi keahlian.
- Mengelola kelas dan periode akademik aktif.
- Mencegah lebih dari satu periode aktif yang bertentangan.

### 03 Identitas Sekolah

- Mengelola NPSN, nama, alamat, logo, kontak, kepala sekolah, dan pengaturan dokumen.
- Menyimpan konfigurasi tanda tangan dan tanggal penerbitan.
- Mengatur file logo melalui Supabase Storage sesuai policy.

### 04 Data Master

- Mengelola siswa, guru, orang tua/wali, mata pelajaran, kelas, dan penugasan.
- Menyediakan impor/ekspor Excel dengan validasi dan laporan kesalahan.
- Menjaga histori keanggotaan kelas per tahun pelajaran.
- Memastikan impor massal tidak membuat data duplikat tanpa penanganan yang jelas.

### 05 Tujuan Pembelajaran

- Mengelola TP berdasarkan mata pelajaran dan fase.
- Mengatur kode, deskripsi, urutan, semester dan status aktif.
- Menyediakan relasi TP dengan aktivitas/komponen penilaian jika skema menggunakannya.

### 06 Input Nilai

- Menampilkan daftar siswa berdasarkan penugasan guru.
- Mendukung komponen penilaian dinamis, input individual dan massal.
- Menghitung nilai menggunakan formula yang dikonfigurasi dan tervalidasi.
- Membedakan nilai belum diisi, tidak berlaku, tidak mengikuti, dan sudah dinilai.
- Menyimpan draf, mengajukan, mengembalikan untuk revisi, dan mencatat histori.
- Tidak menganggap nilai kosong sebagai nol.
- Memastikan policy database membatasi guru pada penugasan yang sah.

### 07 Leger

- Merekap nilai per siswa, kelas, mapel, dan semester.
- Menampilkan rata-rata, predikat, status kelengkapan, dan ketuntasan bila skema menerapkannya.
- Menyediakan ekspor PDF/Excel.
- Peringkat bersifat opsional dan mengikuti konfigurasi sekolah.

### 08 Kehadiran

- Mencatat rekap sakit, izin, dan tanpa keterangan.
- Mendukung input manual dan impor.
- Menyediakan rekap per siswa, kelas, dan semester.
- Mencatat sumber dan pengguna penginput.

### 09 Ekstrakurikuler

- Mengelola kegiatan, pembina, peserta, predikat, dan deskripsi.
- Mendukung keikutsertaan siswa dalam beberapa kegiatan.

### 10 Kokurikuler

- Mengelola kegiatan, kelas/peserta, periode, penanggung jawab, dan hasil.
- Menghubungkan kegiatan dengan dimensi/indikator profil lulusan.
- Mendukung penilaian massal dan deskripsi capaian.

### 11 Dimensi Profil Lulusan

- Mengelola delapan dimensi yang digunakan sekolah dan indikatornya.
- Nama, kode, deskripsi, dan indikator dapat dikonfigurasi.
- Tidak mengunci sistem pada label dimensi yang mungkin berubah mengikuti kebijakan.

### 12 Catatan Wali Kelas

- Menampilkan ringkasan akademik dan non-akademik siswa binaan.
- Mendukung catatan manual.
- Saran otomatis, jika diaktifkan, harus dapat diedit dan tidak disimpan tanpa pemeriksaan wali kelas.

### 13 Cetak Rapor

- Menampilkan pratinjau sebelum ekspor.
- Menggabungkan nilai, deskripsi, kehadiran, ekstrakurikuler, kokurikuler, PKL bila berlaku, dan catatan wali kelas.
- Mencetak hanya data yang telah mencapai status final.
- Menghasilkan PDF per siswa maupun per kelas.
- Snapshot final menjadi sumber dokumen yang dicetak agar hasil tidak berubah ketika data master berubah.

### 14 Cetak Sampul

- Menggunakan identitas sekolah dan siswa.
- Menyediakan template yang dapat dikonfigurasi.

### 15 Cetak Sertifikat

- Mengelola template dan penerima.
- Mendukung penghargaan yang ditetapkan sekolah.
- Tidak otomatis menganggap peringkat sebagai dasar sertifikat.

### 16 Daftar Penerima Rapor

- Menyediakan daftar siswa, nama penerima, hubungan dengan siswa, dan tanda tangan penerimaan.
- Mendukung cetak PDF.

### 17 PKL

- Mengelola mitra industri, lokasi, periode, penempatan, pembimbing sekolah dan industri.
- Mengelola jurnal kegiatan.
- Mengelola penilaian dari pembimbing sekolah/industri sesuai konfigurasi.
- Menghasilkan rekap dan dokumen PKL.
- Membatasi akses data penempatan kepada pihak yang berwenang.

### 18 Kompetensi Kejuruan

- Mengelola kompetensi, elemen, kriteria dan instrumen penilaian.
- Mendukung penilaian praktik, proyek, produk, dan portofolio.
- Menghasilkan rekap kompetensi siswa.
- Struktur dapat disesuaikan dengan konsentrasi keahlian.

### 19 Kenaikan Kelas

- Mengumpulkan data nilai, kehadiran, dan kriteria sekolah.
- Menghasilkan rekomendasi sistem.
- Keputusan akhir dilakukan melalui persetujuan manual.
- Menyimpan hasil dan alasan keputusan.

### 20 Kelulusan

- Memeriksa persyaratan kelulusan yang dikonfigurasi.
- Menampilkan rekomendasi.
- Menyimpan keputusan kelulusan dan dasar/riwayat persetujuan.
- Menghasilkan dokumen sesuai kewenangan sekolah.

### 21 Manajemen Pengguna

- Membuat, mengaktifkan, menonaktifkan dan mengelola akun.
- Menghubungkan akun Supabase Auth dengan profil guru atau pengguna internal.
- Menyediakan alur undangan/pembuatan akun, reset password, dan pengelolaan sesi.
- Operasi administratif Auth yang memerlukan secret dilakukan melalui Edge Function atau proses server-side aman.
- Menyediakan mekanisme penonaktifan akses aplikasi tanpa menghapus histori akademik pengguna.

### 22 Hak Akses

- Mengelola role dan permission.
- Menerapkan policy RLS per modul dan cakupan data.
- Memeriksa akses pada database atau Edge Function untuk setiap operasi sensitif.
- Menyediakan pengujian policy untuk setiap role.
- Perubahan role tidak boleh hanya dilakukan dengan mengubah nilai di browser.

### 23 Persetujuan dan Finalisasi

- Menjalankan tahapan Guru → Wali Kelas → Kepala Sekolah.
- Mendukung persetujuan, pengembalian, penolakan dan komentar.
- Menyimpan histori setiap tindakan.
- Mengunci rapor final.
- Pembukaan kembali memerlukan kewenangan khusus, alasan, dan audit.
- Proses persetujuan dan finalisasi dijalankan melalui fungsi database/RPC yang memastikan transisi status valid.

### 24 Audit dan Backup

- Mencatat perubahan nilai, data akademik, persetujuan, finalisasi dan tindakan override.
- Menyediakan backup terjadwal/manual dan prosedur restore.
- Menyimpan metadata backup dan status proses.
- Backup harus diuji pemulihannya secara berkala.
- Audit log tidak boleh dapat diubah oleh role pengguna biasa.
- Informasi rahasia seperti password, token, dan secret tidak boleh dicatat ke audit log.

## 9. Workflow Rapor

1. Guru melengkapi nilai dan mengajukan penilaian.
2. Sistem memeriksa kelengkapan dan status penugasan.
3. Wali kelas memeriksa seluruh komponen rapor kelas binaan.
4. Wali kelas melengkapi catatan dan meneruskan ke kepala sekolah.
5. Kepala sekolah menyetujui atau mengembalikan rapor dengan alasan.
6. Setelah disetujui, sistem membuat snapshot rapor dan mengunci data melalui operasi database yang konsisten.
7. Dokumen final dapat dicetak.
8. Pembukaan ulang hanya melalui proses khusus yang tercatat.

Status minimum yang disarankan:

`draft`, `submitted`, `returned_to_teacher`, `homeroom_review`, `returned_to_homeroom`, `submitted_to_principal`, `approved`, `finalized`, `reopened`.

Setiap perubahan status harus memvalidasi status sebelumnya, role pemanggil, cakupan kelas/penugasan, dan kelengkapan data. Histori status menyimpan pelaku, waktu, komentar, dan alasan.

## 10. Aturan Bisnis Penilaian

- Skema penilaian dapat berbeda per penugasan/mata pelajaran.
- Komponen penilaian disimpan sebagai baris, bukan kolom TP1, TP2, dan seterusnya.
- Bobot komponen yang menggunakan pembobotan harus tervalidasi sesuai konfigurasi (misalnya total 100%).
- Formula disimpan dalam format terkontrol/tervalidasi; jangan mengeksekusi kode bebas dari pengguna.
- Nilai kosong berbeda dari nilai nol.
- Predikat dan rentang nilai dapat dikonfigurasi.
- Deskripsi capaian dapat disusun dari data penilaian dan diedit guru.
- Nilai final terkunci; koreksi menggunakan proses pembukaan kembali.
- Histori nilai menyimpan nilai sebelum/sesudah, alasan, pelaku, dan waktu.
- Operasi hitung ulang nilai harus menghasilkan hasil yang konsisten untuk data dan konfigurasi yang sama.

## 11. Persyaratan Data dan Database

### 11.1 Entitas data utama

Rancangan database rinci akan dijabarkan pada dokumen Database Design terpisah. Kelompok entitas minimum meliputi:

- Identitas dan akses: `profiles`, `roles`, `permissions`, `user_roles`, `role_permissions`.
- Sekolah dan akademik: `school_settings`, `academic_years`, `semesters`, `curricula`, `study_programs`, `classes`, `class_memberships`.
- Data master: `students`, `teachers`, `guardians`, `subjects`, `teacher_assignments`.
- Pembelajaran dan nilai: `learning_objectives`, `assessment_schemes`, `assessment_components`, `student_assessments`, `grade_submissions`, `grade_histories`.
- Kegiatan: `attendance_records`, `extracurricular_activities`, `extracurricular_memberships`, `co_curricular_activities`, `co_curricular_results`, `graduate_dimensions`.
- Rapor: `report_cards`, `report_snapshots`, `report_approvals`, `homeroom_notes`.
- PKL dan kompetensi: `industry_partners`, `internship_placements`, `internship_journals`, `internship_assessments`, `vocational_competencies`, `competency_assessments`.
- Administrasi: `promotion_decisions`, `graduation_decisions`, `certificates`, `report_receipts`.
- Audit dan operasional: `audit_logs`, `backup_logs`, `document_metadata`.

Nama di atas merupakan kandidat awal, bukan daftar migration final. Relasi, constraint, normalisasi, indeks, dan policy harus ditetapkan pada dokumen desain database sebelum implementasi.

### 11.2 Ketentuan umum

- Gunakan UUID sebagai primary key.
- Gunakan foreign key untuk relasi antarentitas.
- Gunakan unique constraint untuk identitas yang harus unik dalam cakupan yang tepat.
- Gunakan check constraint untuk nilai/status yang memiliki batasan.
- Gunakan indeks untuk kolom relasi, filter, pencarian, dan pengurutan yang sering digunakan.
- Tambahkan `created_at` dan `updated_at` pada tabel yang memerlukan histori perubahan.
- Gunakan `created_by` dan `updated_by` bila relevan.
- Simpan data historis kelas dan penugasan berdasarkan periode akademik.
- Hindari penghapusan permanen data akademik yang sudah menjadi bagian dari dokumen final. Gunakan status arsip/nonaktif sesuai kebutuhan.

## 12. Kebutuhan Nonfungsional

### 12.1 Performa dan pengalaman pengguna

- Responsif untuk desktop, tablet dan ponsel.
- Halaman modul dimuat secara terpisah sesuai kebutuhan, bukan memuat seluruh modul sekaligus.
- Gunakan pagination untuk tabel besar.
- Terapkan pencarian dan filter di sisi database untuk data berskala besar.
- Tampilkan status loading, kosong, berhasil, dan error dengan jelas.
- Hindari query berulang yang tidak diperlukan.
- Gunakan indeks dan evaluasi query untuk halaman dengan data besar.

### 12.2 Keamanan

- Validasi input di frontend untuk pengalaman pengguna dan di database/Edge Function untuk keamanan.
- Otorisasi database berbasis RLS dan relasi kepemilikan data.
- Password dikelola oleh Supabase Auth, bukan disimpan pada tabel profil aplikasi.
- Secret key tidak pernah dikirim ke browser.
- Operasi sensitif menggunakan fungsi database atau Edge Function dengan pemeriksaan otorisasi.
- File upload dibatasi tipe, ukuran, dan aksesnya.
- Dokumen final memiliki versi/snapshot.
- Audit log mencatat tindakan sensitif.
- Uji keamanan RLS dan Storage sebelum deployment produksi.

### 12.3 Keandalan dan pemeliharaan

- Perubahan database menggunakan SQL migrations yang tersimpan di Git.
- Kode frontend dipisahkan menjadi komponen, service, utilitas, dan modul halaman.
- Setiap halaman MPA dapat dibuka langsung dan di-refresh tanpa kehilangan akses ke halaman.
- Penanganan error Supabase dibuat konsisten.
- Sediakan lingkungan pengembangan dan produksi yang terpisah.
- Pengujian unit, integrasi, workflow, dan authorization dilakukan sebelum rilis.
- Backup dan restore harus diuji.

## 13. Kriteria Penerimaan

- Empat role dapat masuk dan hanya melihat fungsi/data yang diizinkan.
- Guru tidak dapat mengubah nilai di luar penugasannya.
- Wali kelas tidak dapat memvalidasi kelas yang bukan binaannya.
- Kepala sekolah dapat menyetujui atau mengembalikan rapor.
- Skema nilai berbeda dapat diterapkan pada mata pelajaran berbeda.
- Nilai kosong tidak otomatis menjadi nol.
- Leger konsisten dengan nilai yang disimpan.
- Data PKL dan kompetensi terhubung dengan siswa dan periode.
- Rapor final tersimpan sebagai snapshot.
- Perubahan setelah finalisasi memerlukan pembukaan khusus.
- PDF dan ekspor data mengikuti hak akses.
- Audit log mencatat tindakan sensitif.
- Seluruh tabel API yang relevan telah mengaktifkan RLS dan memiliki policy yang diuji.
- Tidak ada service role key atau secret di source frontend.
- Setiap modul utama mempunyai halaman HTML tersendiri.
- Navigasi antarhalaman menggunakan perpindahan halaman normal dan tidak bergantung pada SPA router.
- Komponen bersama digunakan ulang tanpa menggandakan implementasi.
- Halaman yang dibuka langsung atau di-refresh tetap berjalan sesuai konfigurasi hosting.
- Tidak ada akses lintas kelas/penugasan yang tidak sah.

## 14. Asumsi yang Masih Perlu Dikonfirmasi Sebelum Implementasi

1. Apakah kehadiran berupa rekap manual/impor atau terintegrasi dari sistem presensi lain.
2. Apakah pembimbing industri memperoleh akun atau penilaian dimasukkan oleh guru.
3. Apakah akun orang tua/siswa akan dibuat pada versi lanjutan.
4. Formula dan format rapor resmi yang dipakai sekolah.
5. Kebijakan penamaan/status dimensi profil lulusan dan kategori penilaiannya.
6. Kebijakan peringkat, ketuntasan, kenaikan kelas, dan kelulusan.
7. Format dokumen dan pihak penandatangan.
8. Paket Supabase dan kebutuhan kapasitas database, autentikasi, serta Storage.
9. Apakah dokumen PDF hanya diunduh saat diperlukan atau juga disimpan ke Storage.
10. Kebijakan retensi data, backup, dan pemulihan data sekolah.

## 15. Definition of Done

Suatu modul dinyatakan selesai apabila:

1. Struktur database dan SQL migration tersedia di repository.
2. RLS dan policy yang relevan telah dibuat serta diuji.
3. Validasi dan aturan bisnis tersedia di lokasi yang aman.
4. Service JavaScript untuk akses data telah tersedia.
5. Halaman HTML modul dibuat secara terpisah dan responsif.
6. Komponen UI bersama digunakan sesuai standar proyek.
7. Loading, empty state, error, dan success state telah ditangani.
8. Audit tersedia untuk tindakan yang relevan.
9. Automated tests untuk skenario positif dan negatif tersedia.
10. Dokumentasi teknis dan pengguna telah diperbarui.
11. Tidak ada secret atau service role key pada frontend.
12. Tidak ada akses lintas kelas/penugasan yang tidak sah.
13. Navigasi halaman bekerja sebagai MPA dan setiap halaman dapat dibuka langsung.

## 16. Panduan Implementasi untuk AI Coding Agent

AI Coding Agent yang mengerjakan proyek wajib mengikuti keputusan berikut:

- Gunakan Supabase sebagai backend dan PostgreSQL sebagai database utama.
- Gunakan Supabase Auth untuk autentikasi berbasis email.
- Gunakan HTML modular, CSS modular, dan JavaScript ES Modules.
- Gunakan Bootstrap 5 sebagai dasar komponen UI, dengan CSS proyek untuk penyesuaian.
- Buat file HTML terpisah untuk setiap halaman modul.
- Jangan mengubah proyek menjadi SPA.
- Jangan menggunakan React, Vue, Angular, Inertia, atau router SPA.
- Jangan menaruh seluruh aplikasi dalam satu file HTML atau satu file JavaScript.
- Pisahkan kode berdasarkan `pages`, `components`, `services`, `core`, `utils`, dan `config`.
- Semua akses database dari browser harus menggunakan Supabase client dengan RLS aktif.
- Jangan pernah menaruh `service_role` key atau secret pada frontend.
- Operasi yang memerlukan hak istimewa harus menggunakan Edge Function atau fungsi database yang aman.
- Semua perubahan struktur database harus berupa SQL migration yang disimpan di Git.
- Jangan membuat tabel API tanpa RLS dan policy yang sesuai.
- Pertahankan seluruh 24 modul dan alur persetujuan yang ditetapkan dalam PRD.
- Jangan menghapus atau mengubah aturan bisnis tanpa persetujuan.
- Implementasikan secara bertahap. Selesaikan fondasi autentikasi, profil, role, RLS, layout MPA, dan audit sebelum membangun seluruh modul.
- Setiap modul harus menyertakan pengujian hak akses, termasuk skenario pengguna yang tidak berhak.

## 17. Definition of Architecture

Arsitektur tingkat tinggi:

```text
User Browser
    |
    | HTTPS: normal page navigation
    v
Vercel Static Hosting
    |
    | HTML pages + CSS + JavaScript ES Modules
    v
Supabase JavaScript Client
    |
    | Authenticated requests using user session
    v
Supabase Platform
    |
    +-- Supabase Auth
    |
    +-- PostgreSQL Database
    |      +-- Row Level Security
    |      +-- Constraints and Indexes
    |      +-- SQL Functions / RPC
    |      +-- Audit Records
    |
    +-- Supabase Storage
    |      +-- Private documents
    |      +-- School assets
    |
    +-- Edge Functions
           +-- Privileged operations
           +-- External integrations (future)
```

Arsitektur tersebut menegaskan bahwa Vercel menyajikan halaman statis, sedangkan Supabase menangani autentikasi, data, storage, dan fungsi backend yang diperlukan. Navigasi halaman tetap menggunakan pola MPA.
