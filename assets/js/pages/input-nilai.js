import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert } from "../components/alerts.js";
import { supabase } from "../config/supabase-client.js";

const alerts = document.getElementById("page-alerts");
function esc(v){ return String(v ?? "").replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;").replaceAll('"',"&quot;").replaceAll("'","&#39;"); }

async function loadAssignments() {
  const { data, error } = await supabase
    .from("teacher_assignments")
    .select("id, subjects(name), classes(name), academic_years(name), semesters(name)")
    .limit(50);
  if (error) throw error;
  const empty = document.getElementById("assignments-empty");
  const table = document.getElementById("assignments-table");
  const body = document.getElementById("assignments-body");
  if (!data || data.length === 0) {
    empty.textContent = "Belum ada penugasan untuk akun ini.";
    return;
  }
  empty.classList.add("d-none");
  table.classList.remove("d-none");
  body.innerHTML = data.map((a) => `
    <tr>
      <td>${esc(a.subjects?.name || "-")}</td>
      <td>${esc(a.classes?.name || "-")}</td>
      <td>${esc(a.academic_years?.name || "-")}</td>
      <td>${esc(a.semesters?.name || "-")}</td>
    </tr>`).join("");
}

async function init() {
  const auth = await requireAuth({ allowedRoles: ["teacher", "homeroom_teacher"] });
  if (!auth) return;
  const { profile } = auth;
  renderSidebar(document.getElementById("app-sidebar"), { profile, activePage: "input-nilai" });
  renderHeader(document.getElementById("app-header"), { profile, title: "Input Nilai" });
  await loadAssignments();
}

init().catch((err) => { console.error(err); showAlert(alerts, "Gagal memuat penugasan.", "error"); });
