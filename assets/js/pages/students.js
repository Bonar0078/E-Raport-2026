import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert } from "../components/alerts.js";
import { supabase } from "../config/supabase-client.js";

const alerts = document.getElementById("page-alerts");

function escapeHtml(value) {
  return String(value ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

async function loadStudents() {
  const tbody = document.getElementById("students-table-body");
  const { data, error } = await supabase
    .from("students")
    .select("student_number, full_name, nisn, is_active")
    .order("full_name", { ascending: true })
    .limit(50);

  if (error) throw error;
  if (!data || data.length === 0) {
    tbody.innerHTML = `<tr><td colspan="4" class="text-muted">Belum ada data siswa.</td></tr>`;
    return;
  }
  tbody.innerHTML = data.map((s) => `
    <tr>
      <td>${escapeHtml(s.student_number)}</td>
      <td>${escapeHtml(s.full_name)}</td>
      <td>${escapeHtml(s.nisn || "-")}</td>
      <td>${s.is_active ? "Aktif" : "Nonaktif"}</td>
    </tr>
  `).join("");
}

async function init() {
  const auth = await requireAuth({ allowedRoles: ["super_admin"] });
  if (!auth) return;
  const { profile } = auth;
  renderSidebar(document.getElementById("app-sidebar"), { profile, activePage: "students" });
  renderHeader(document.getElementById("app-header"), { profile, title: "Data Siswa" });
  await loadStudents();
}

init().catch((err) => {
  console.error(err);
  showAlert(alerts, "Gagal memuat data siswa.", "error");
});
