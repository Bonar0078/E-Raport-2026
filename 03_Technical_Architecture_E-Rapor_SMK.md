# Technical Architecture E-Rapor SMK
## Supabase + HTML Modular Multi-Page Application

**Versi:** 1.0  
**Acuan:** PRD E-Rapor SMK v2.0 dan Database Design v1.0  
**Frontend:** HTML5, CSS3, JavaScript ES Modules  
**UI:** Bootstrap 5  
**Backend platform:** Supabase  
**Hosting:** Vercel  
**Arsitektur:** Modular Multi-Page Application (MPA), bukan SPA

---

## 1. Tujuan

Dokumen ini menetapkan cara mengimplementasikan E-Rapor SMK dengan frontend HTML modular dan Supabase sebagai backend. Setiap halaman aplikasi merupakan dokumen HTML tersendiri dan navigasi menggunakan perpindahan halaman browser normal.

## 2. Keputusan Arsitektur yang Tidak Boleh Diubah Tanpa Persetujuan

1. Gunakan Supabase PostgreSQL sebagai database utama.
2. Gunakan Supabase Auth untuk autentikasi email.
3. Gunakan HTML, CSS, dan JavaScript ES Modules.
4. Gunakan Bootstrap 5 sebagai dasar UI.
5. Gunakan MPA. Jangan membangun SPA.
6. Setiap halaman modul memiliki file HTML tersendiri.
7. Jangan menggunakan React, Vue, Angular, Inertia, Next.js, atau client-side SPA router.
8. Gunakan Vercel untuk hosting frontend statis.
9. Simpan migration SQL dan source code di GitHub.
10. Semua tabel API wajib dilindungi RLS.
11. Jangan pernah menempatkan `service_role` key atau secret pada browser.
12. Operasi sensitif harus divalidasi di PostgreSQL function/RPC atau Edge Function.

## 3. Diagram Arsitektur

```text
Browser pengguna
  |
  | HTTPS: klik tautan / submit form / reload halaman
  v
Vercel Static Hosting
  |
  +-- login.html
  +-- dashboard.html
  +-- pages/master/siswa.html
  +-- pages/penilaian/input-nilai.html
  +-- pages/rapor/persetujuan.html
  +-- assets/css/*
  +-- assets/js/*
  |
  | Supabase JS Client + sesi pengguna
  v
Supabase
  |
  +-- Auth
  +-- PostgreSQL + RLS + SQL Functions/RPC
  +-- Storage
  +-- Edge Functions
```

Vercel hanya menyajikan file frontend statis. Supabase menangani identitas, akses database, file, dan fungsi backend.

## 4. Struktur Direktori

```text
e-rapor-smk/
├── index.html
├── login.html
├── dashboard.html
├── 404.html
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

### 4.1 Aturan file halaman

Contoh pasangan file:
- `pages/master/siswa.html`
- `assets/js/pages/students.js`
- `assets/css/pages/students.css`

Setiap halaman hanya memuat script dan stylesheet yang dibutuhkan. Jangan membuat satu file JavaScript raksasa untuk seluruh aplikasi.

## 5. Pola HTML MPA

Contoh kerangka halaman:

```html
<!doctype html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Data Siswa | E-Rapor SMK</title>
  <link rel="stylesheet" href="/assets/vendor/bootstrap/bootstrap.min.css">
  <link rel="stylesheet" href="/assets/css/app.css">
  <link rel="stylesheet" href="/assets/css/pages/students.css">
</head>
<body data-page="students">
  <div id="app-header"></div>
  <div class="app-layout">
    <aside id="app-sidebar"></aside>
    <main id="page-content">
      <nav aria-label="breadcrumb"></nav>
      <section id="page-alerts" aria-live="polite"></section>
      <section id="students-page"></section>
    </main>
  </div>
  <script type="module" src="/assets/js/pages/students.js"></script>
</body>
</html>
```

Gunakan path absolut dari root (`/assets/...`) agar halaman di folder bertingkat tidak salah memuat aset.

### 5.1 Navigasi

Gunakan tautan normal:

```html
<a href="/pages/master/siswa.html">Data Siswa</a>
<a href="/pages/penilaian/input-nilai.html">Input Nilai</a>
```

Jangan mencegat seluruh klik tautan untuk mengganti konten tanpa reload. Jangan menggunakan history API sebagai router SPA.

### 5.2 Komponen bersama

Komponen seperti sidebar dan header dapat dirender ke mount point:

```js
// assets/js/components/sidebar.js
export function renderSidebar(container, menuItems) {
  if (!container) return;

  container.innerHTML = menuItems.map((item) => `
    <a class="nav-link" href="${item.href}">
      ${item.label}
    </a>
  `).join("");
}
```

Data label dan URL menu harus berasal dari konfigurasi internal yang dikendalikan aplikasi, bukan HTML mentah dari pengguna. Untuk konten dinamis pengguna, gunakan `textContent` atau mekanisme escaping yang aman.

Komponen bersama tidak boleh mengganti `document.body` atau seluruh dokumen. Setiap halaman tetap menjadi dokumen HTML tersendiri.

## 6. Bootstrap dan CSS Modular

- Bootstrap 5 digunakan untuk grid, form, modal, dropdown, tabel, dan utilitas UI.
- Simpan CSS proyek pada `assets/css/`.
- Gunakan `base/variables.css` untuk token warna, spacing, radius, dan typography.
- Gunakan `layout/` untuk sidebar, header, dan app shell.
- Gunakan `components/` untuk tombol, tabel, form, badge, alert, dan card.
- Gunakan `pages/` untuk styling khusus halaman.
- Hindari inline CSS berulang.
- Hindari menimpa seluruh gaya Bootstrap secara global tanpa alasan.
- Pastikan tampilan responsif dan dapat diakses melalui keyboard.

## 7. Supabase Client dan Konfigurasi

### 7.1 Instalasi

Gunakan npm untuk mengelola dependency:

```bash
npm install @supabase/supabase-js
```

Jika frontend menggunakan import package melalui bundler, pilih satu build tool ringan yang konsisten dan dokumentasikan. Alternatifnya, gunakan ESM CDN yang resmi dan dipatok versinya. Jangan mencampur beberapa cara pemuatan library pada satu proyek.

Untuk proyek dengan npm dan bundling, Vite dapat digunakan hanya sebagai development/build tool, bukan sebagai SPA framework. Output tetap berupa banyak file HTML MPA. Konfigurasi multi-page harus memastikan seluruh HTML entry point ikut dibangun.

### 7.2 Variabel lingkungan

Contoh `.env.example`:

```env
VITE_SUPABASE_URL=
VITE_SUPABASE_ANON_KEY=
```

Gunakan publishable/anon key yang memang dirancang untuk browser. Nilai ini bukan pengganti RLS. Jangan pernah menambahkan `SUPABASE_SERVICE_ROLE_KEY` ke variabel frontend.

### 7.3 Client terpusat

```js
// assets/js/config/supabase-client.js
import { createClient } from "@supabase/supabase-js";

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseKey) {
  throw new Error("Konfigurasi Supabase belum lengkap.");
}

export const supabase = createClient(supabaseUrl, supabaseKey, {
  auth: {
    persistSession: true,
    autoRefreshToken: true,
    detectSessionInUrl: true
  }
});
```

Jika build tool berbeda, cara membaca environment variable perlu disesuaikan. Jangan menulis nilai URL dan key produksi berulang di banyak file.

## 8. Autentikasi dan Guard Halaman

### 8.1 Login

Alur:
1. Pengguna membuka `login.html`.
2. Form mengirim email dan password ke Supabase Auth.
3. Jika berhasil, aplikasi memeriksa profil dan status aktif.
4. Aplikasi memuat role dari sumber data yang dilindungi.
5. Pengguna diarahkan ke `dashboard.html`.
6. Jika profil tidak aktif atau tidak memiliki akses aplikasi, tampilkan pesan dan jalankan prosedur penanganan sesi sesuai kebijakan.

### 8.2 Auth guard

```js
// assets/js/core/auth-guard.js
import { supabase } from "../config/supabase-client.js";

export async function requireSession() {
  const { data, error } = await supabase.auth.getSession();

  if (error || !data.session) {
    window.location.replace("/login.html");
    return null;
  }

  return data.session;
}
```

Guard di browser hanya membantu navigasi dan pengalaman pengguna. RLS tetap menjadi kontrol keamanan sebenarnya.

### 8.3 Logout

Gunakan `supabase.auth.signOut()`, tangani error, lalu arahkan ke halaman login. Jangan menghapus data akademik saat logout.

### 8.4 Reset password

Gunakan alur reset password Supabase Auth dan redirect URL yang telah didaftarkan pada konfigurasi proyek. Uji alur pada domain development dan production.

## 9. Pola Service Layer

Halaman tidak boleh memuat query database yang tersebar. Gunakan service berdasarkan domain.

Contoh:

```js
// assets/js/services/student-service.js
import { supabase } from "../config/supabase-client.js";

export async function getStudents({ page = 1, pageSize = 20, search = "" } = {}) {
  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  let query = supabase
    .from("students")
    .select("id, student_number, nisn, full_name, is_active", { count: "exact" })
    .order("full_name")
    .range(from, to);

  if (search.trim()) {
    query = query.ilike("full_name", `%${search.trim()}%`);
  }

  const { data, error, count } = await query;
  if (error) throw error;

  return { data, count };
}
```

Service tidak boleh menganggap filter browser sebagai otorisasi. RLS harus tetap membatasi hasil.

## 10. Pola Inisialisasi Halaman

```js
// assets/js/pages/students.js
import { requireSession } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { getStudents } from "../services/student-service.js";

async function initStudentsPage() {
  const session = await requireSession();
  if (!session) return;

  renderSidebar(document.querySelector("#app-sidebar"), getAllowedMenuItems());

  try {
    const result = await getStudents({ page: 1, pageSize: 20 });
    renderStudentTable(result.data);
  } catch (error) {
    showPageError("Data siswa gagal dimuat.");
    console.error("students page error", error);
  }
}

initStudentsPage();
```

Fungsi `getAllowedMenuItems`, `renderStudentTable`, dan `showPageError` ditempatkan pada modul masing-masing. Kode contoh ini adalah pola, bukan file implementasi lengkap.

## 11. Penanganan Error dan Loading

Setiap halaman harus memiliki:
- Loading state.
- Empty state.
- Success notification.
- Error notification yang tidak membocorkan detail internal.
- Access denied state.
- Validasi input.
- Konfirmasi sebelum tindakan destruktif atau final.

Detail error teknis dicatat secara aman untuk debugging. Jangan tampilkan query, token, secret, atau informasi internal kepada pengguna.

## 12. Operasi Sensitif

Gunakan PostgreSQL function/RPC atau Edge Function untuk:
- Pengajuan nilai yang memerlukan pemeriksaan kelengkapan.
- Review dan perubahan status rapor.
- Finalisasi rapor dan pembuatan snapshot.
- Pembukaan kembali rapor.
- Pemberian atau pencabutan role istimewa.
- Operasi yang membutuhkan secret atau akses administratif.

Fungsi wajib memeriksa identitas pemanggil, role, relasi data, status saat ini, dan parameter. Jangan mempercayai `user_id` atau role yang dikirim browser.

## 13. Supabase Storage

- Dokumen siswa, PKL, rapor, dan sertifikat menggunakan bucket private.
- Upload divalidasi dari sisi aplikasi dan policy Storage.
- Simpan object path, bukan URL publik permanen, pada database.
- Gunakan signed URL dengan masa berlaku terbatas.
- Batasi ukuran dan MIME type.
- Hindari nama file yang mengandung data pribadi berlebihan.

## 14. Deployment Vercel

### 14.1 Build

Jika menggunakan Vite sebagai bundler, atur build multi-page dengan seluruh file HTML sebagai entry point. Pastikan hasil build mempertahankan struktur direktori halaman.

### 14.2 Routing

- File HTML harus dapat dibuka langsung melalui URL.
- Refresh pada `/pages/master/siswa.html` harus mengembalikan file halaman tersebut.
- Jangan menggunakan fallback semua path ke `index.html`.
- Siapkan `404.html` untuk path yang tidak ditemukan.
- Gunakan rewrite hanya untuk kebutuhan URL yang memang diputuskan dan tidak mengubah MPA menjadi SPA.

### 14.3 Environment

Atur environment variable untuk development, preview, dan production secara terpisah. Domain Vercel yang digunakan untuk Auth redirect harus didaftarkan pada Supabase Auth URL configuration.

### 14.4 Checklist rilis

- Build berhasil.
- Semua HTML entry tersedia.
- Semua aset CSS/JS termuat.
- URL halaman dalam folder dapat dibuka langsung.
- Refresh halaman tidak menghasilkan 404.
- Login, logout, dan reset password diuji.
- RLS diuji dengan akun berbeda.
- File Storage privat tidak dapat diakses tanpa izin.
- Tidak ada secret di bundle browser.
- Error log dan prosedur rollback tersedia.

## 15. Testing

Jenis pengujian:
1. Unit test untuk utilitas, validator, dan fungsi perhitungan.
2. Integration test untuk service Supabase.
3. Database test untuk constraint dan fungsi SQL.
4. RLS test untuk seluruh role.
5. Workflow test untuk pengajuan, review, finalisasi, dan reopen.
6. Browser test untuk navigasi MPA, form, modal, dan responsivitas.
7. Deployment smoke test pada URL preview Vercel.

Skenario wajib:
- Guru tidak dapat mengakses penugasan guru lain.
- Wali kelas tidak dapat membuka kelas yang bukan binaannya.
- Nilai kosong tetap berbeda dari nol.
- Rapor final tidak berubah ketika data master berubah.
- Pengguna tanpa sesi diarahkan ke login.
- Pengguna tanpa permission tidak dapat melakukan operasi melalui API langsung.

## 16. Urutan Implementasi Teknis

1. Repository, struktur direktori, dan build multi-page.
2. Konfigurasi environment dan Supabase client.
3. Migration fondasi, profil, role, permission.
4. RLS dan test akses.
5. Login, logout, reset password, auth guard.
6. Layout MPA: header, sidebar, breadcrumb, notifikasi.
7. Pengaturan akademik dan data master.
8. Penugasan guru dan tujuan pembelajaran.
9. Skema penilaian dan input nilai.
10. Kehadiran, kegiatan, PKL, dan kompetensi.
11. Rapor, review, snapshot, dan finalisasi.
12. Dokumen PDF, sertifikat, penerimaan rapor.
13. Audit, backup, hardening, dan deployment produksi.

## 17. Definition of Done Teknis

- Setiap halaman modul memiliki file HTML sendiri.
- Tidak ada SPA router.
- Komponen dan service dipisahkan.
- Semua halaman terlindungi oleh auth guard sesuai kebutuhan.
- RLS dan policy Storage telah diuji.
- Secret tidak terdapat pada source frontend.
- Operasi sensitif dijalankan melalui jalur backend aman.
- Semua HTML dapat dibuka langsung dan di-refresh.
- Build Vercel menghasilkan multi-page output.
- Automated test dan dokumentasi deployment tersedia.
