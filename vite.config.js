import { defineConfig } from "vite";
import { resolve } from "node:path";

export default defineConfig({
  appType: "mpa",
  build: {
    rollupOptions: {
      input: {
        index: resolve(import.meta.dirname, "index.html"),
        login: resolve(import.meta.dirname, "login.html"),
        dashboard: resolve(import.meta.dirname, "dashboard.html"),
        notFound: resolve(import.meta.dirname, "404.html"),
        "master-siswa": resolve(import.meta.dirname, "pages/master/siswa.html"),
        "master-guru": resolve(import.meta.dirname, "pages/master/guru.html"),
        "master-mapel": resolve(import.meta.dirname, "pages/master/mapel.html"),
        "master-kelas": resolve(import.meta.dirname, "pages/master/kelas.html"),
        "master-penugasan": resolve(import.meta.dirname, "pages/master/penugasan.html"),
        "penilaian-input-nilai": resolve(import.meta.dirname, "pages/penilaian/input-nilai.html"),
      },
    },
  },
});
