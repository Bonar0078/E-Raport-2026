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
        "penilaian-input-nilai": resolve(import.meta.dirname, "pages/penilaian/input-nilai.html"),
      },
    },
  },
});
