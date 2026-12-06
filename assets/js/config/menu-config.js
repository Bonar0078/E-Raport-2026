export const MENU_ITEMS = [
  {
    section: "Utama",
    items: [
      { label: "Dashboard", href: "/dashboard.html", icon: "bi-grid-1x2", page: "dashboard", roles: ["super_admin", "teacher", "homeroom_teacher", "principal"] },
    ],
  },
  {
    section: "Master Data",
    items: [
      { label: "Data Siswa", href: "/pages/master/siswa.html", icon: "bi-people", page: "students", roles: ["super_admin"] },
      { label: "Data Guru", href: "/pages/master/guru.html", icon: "bi-person-badge", page: "teachers", roles: ["super_admin"] },
      { label: "Mata Pelajaran", href: "/pages/master/mapel.html", icon: "bi-book", page: "subjects", roles: ["super_admin"] },
      { label: "Kelas", href: "/pages/master/kelas.html", icon: "bi-building", page: "classes", roles: ["super_admin"] },
      { label: "Penugasan Guru", href: "/pages/master/penugasan.html", icon: "bi-person-check", page: "assignments", roles: ["super_admin"] },
    ],
  },
  {
    section: "Penilaian",
    items: [
      { label: "Input Nilai", href: "/pages/penilaian/input-nilai.html", icon: "bi-pencil-square", page: "input-nilai", roles: ["teacher", "homeroom_teacher"] },
    ],
  },
];

export const ROLE_LABELS = {
  super_admin: "Admin Sekolah",
  teacher: "Guru",
  homeroom_teacher: "Wali Kelas",
  principal: "Kepala Sekolah",
};
