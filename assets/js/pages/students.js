import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert, clearAlert } from "../components/alerts.js";
import { escapeHtml } from "../utils/dom.js";
import { listStudents, createStudent, updateStudent, deleteStudent } from "../services/students-service.js";

const alerts = document.getElementById("page-alerts");
const formPanel = document.getElementById("form-panel");
const form = document.getElementById("data-form");
const tbody = document.getElementById("table-body");
const subtitle = document.getElementById("table-subtitle");

function openForm(record = null) {
  form.reset();
  document.getElementById("record-id").value = record?.id || "";
  document.getElementById("form-title").textContent = record ? "Edit Siswa" : "Tambah Siswa";
  document.getElementById("student_number").value = record?.student_number || "";
  document.getElementById("nisn").value = record?.nisn || "";
  document.getElementById("full_name").value = record?.full_name || "";
  document.getElementById("gender").value = record?.gender || "";
  document.getElementById("is_active").value = String(record?.is_active ?? true);
  formPanel.classList.remove("d-none");
}
function closeForm() { form.reset(); document.getElementById("record-id").value = ""; formPanel.classList.add("d-none"); }

function renderRows(rows) {
  if (!rows.length) { tbody.innerHTML = `<tr><td colspan="6" class="text-muted">Belum ada data siswa.</td></tr>`; return; }
  tbody.innerHTML = rows.map((r) => `
    <tr>
      <td>${escapeHtml(r.student_number || "-")}</td>
      <td>${escapeHtml(r.nisn || "-")}</td>
      <td>${escapeHtml(r.full_name)}</td>
      <td>${r.gender === "male" ? "L" : r.gender === "female" ? "P" : "-"}</td>
      <td><span class="badge ${r.is_active ? "text-bg-success" : "text-bg-secondary"}">${r.is_active ? "Aktif" : "Nonaktif"}</span></td>
      <td class="text-end">
        <button class="btn btn-sm btn-ghost me-1" data-action="edit" data-id="${r.id}">Edit</button>
        <button class="btn btn-sm btn-ghost text-danger" data-action="delete" data-id="${r.id}">Hapus</button>
      </td>
    </tr>`).join("");
}

async function refresh() { const rows = await listStudents(); renderRows(rows); subtitle.textContent = `${rows.length} siswa.`; return rows; }

async function init() {
  const auth = await requireAuth({ allowedRoles: ["super_admin"] });
  if (!auth) return;
  renderSidebar(document.getElementById("app-sidebar"), { profile: auth.profile, activePage: "students" });
  renderHeader(document.getElementById("app-header"), { profile: auth.profile, title: "Data Siswa" });
  let rows = await refresh();
  document.getElementById("btn-add").addEventListener("click", () => { clearAlert(alerts); openForm(); });
  document.getElementById("btn-cancel").addEventListener("click", closeForm);
  form.addEventListener("submit", async (e) => {
    e.preventDefault(); clearAlert(alerts);
    const id = document.getElementById("record-id").value;
    const payload = {
      student_number: document.getElementById("student_number").value.trim() || null,
      nisn: document.getElementById("nisn").value.trim() || null,
      full_name: document.getElementById("full_name").value.trim(),
      gender: document.getElementById("gender").value || null,
      is_active: document.getElementById("is_active").value === "true",
    };
    if (!payload.full_name) { showAlert(alerts, "Nama lengkap wajib diisi.", "warning"); return; }
    const btn = document.getElementById("btn-save"); btn.disabled = true;
    try {
      if (id) await updateStudent(id, payload); else await createStudent(payload);
      showAlert(alerts, id ? "Data siswa diperbarui." : "Siswa ditambahkan.", "success"); closeForm(); rows = await refresh();
    } catch (err) { console.error(err); showAlert(alerts, err.message || "Gagal menyimpan data siswa.", "error"); }
    finally { btn.disabled = false; }
  });
  tbody.addEventListener("click", async (e) => {
    const btn = e.target.closest("[data-action]"); if (!btn) return;
    const record = rows.find((r) => r.id === btn.dataset.id);
    if (btn.dataset.action === "edit") { clearAlert(alerts); openForm(record); return; }
    if (btn.dataset.action === "delete") {
      if (!confirm(`Hapus siswa "${record?.full_name || ""}"?`)) return;
      try { await deleteStudent(record.id); showAlert(alerts, "Siswa dihapus.", "success"); rows = await refresh(); }
      catch (err) { console.error(err); showAlert(alerts, "Gagal menghapus. Siswa mungkin sudah dipakai di data lain.", "error"); }
    }
  });
}
init().catch((err) => { console.error(err); showAlert(alerts, "Gagal memuat data siswa.", "error"); });
