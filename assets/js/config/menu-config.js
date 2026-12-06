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
