import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert, clearAlert } from "../components/alerts.js";
import { escapeHtml } from "../utils/dom.js";
import { listTeachers, createTeacher, updateTeacher, deleteTeacher } from "../services/teachers-service.js";

const alerts = document.getElementById("page-alerts");
const formPanel = document.getElementById("form-panel");
const form = document.getElementById("data-form");
const tbody = document.getElementById("table-body");
const subtitle = document.getElementById("table-subtitle");

function openForm(record = null) {
  form.reset();
  document.getElementById("record-id").value = record?.id || "";
  document.getElementById("form-title").textContent = record ? "Edit Guru" : "Tambah Guru";
  document.getElementById("employee_number").value = record?.employee_number || "";
  document.getElementById("full_name").value = record?.full_name || "";
  document.getElementById("email").value = record?.email || "";
  document.getElementById("phone").value = record?.phone || "";
  document.getElementById("is_active").value = String(record?.is_active ?? true);
  formPanel.classList.remove("d-none");
  formPanel.scrollIntoView({ behavior: "smooth", block: "start" });
}
function closeForm() { form.reset(); document.getElementById("record-id").value = ""; formPanel.classList.add("d-none"); }

function renderRows(rows) {
  if (!rows.length) { tbody.innerHTML = `<tr><td colspan="5" class="text-muted">Belum ada data guru.</td></tr>`; return; }
  tbody.innerHTML = rows.map((r) => `
    <tr>
      <td>${escapeHtml(r.employee_number || "-")}</td>
      <td>${escapeHtml(r.full_name)}</td>
      <td>${escapeHtml(r.email || "-")}</td>
      <td><span class="badge ${r.is_active ? "text-bg-success" : "text-bg-secondary"}">${r.is_active ? "Aktif" : "Nonaktif"}</span></td>
      <td class="text-end">
        <button class="btn btn-sm btn-ghost me-1" data-action="edit" data-id="${r.id}">Edit</button>
        <button class="btn btn-sm btn-ghost text-danger" data-action="delete" data-id="${r.id}">Hapus</button>
      </td>
    </tr>`).join("");
}

async function refresh() {
  const rows = await listTeachers();
  renderRows(rows);
  subtitle.textContent = `${rows.length} guru terdaftar.`;
  return rows;
}

async function init() {
  const auth = await requireAuth({ allowedRoles: ["super_admin"] });
  if (!auth) return;
  const { profile } = auth;
  renderSidebar(document.getElementById("app-sidebar"), { profile, activePage: "teachers" });
  renderHeader(document.getElementById("app-header"), { profile, title: "Data Guru" });

  let rows = await refresh();

  document.getElementById("btn-add").addEventListener("click", () => { clearAlert(alerts); openForm(); });
  document.getElementById("btn-cancel").addEventListener("click", closeForm);

  form.addEventListener("submit", async (e) => {
    e.preventDefault(); clearAlert(alerts);
    const id = document.getElementById("record-id").value;
    const payload = {
      employee_number: document.getElementById("employee_number").value.trim() || null,
      full_name: document.getElementById("full_name").value.trim(),
      email: document.getElementById("email").value.trim() || null,
      phone: document.getElementById("phone").value.trim() || null,
      is_active: document.getElementById("is_active").value === "true",
    };
    if (!payload.full_name) { showAlert(alerts, "Nama lengkap wajib diisi.", "warning"); return; }
    const btn = document.getElementById("btn-save"); btn.disabled = true;
    try {
      if (id) await updateTeacher(id, payload); else await createTeacher(payload);
      showAlert(alerts, id ? "Data guru diperbarui." : "Guru ditambahkan.", "success");
      closeForm(); rows = await refresh();
    } catch (err) { console.error(err); showAlert(alerts, err.message || "Gagal menyimpan data guru.", "error"); }
    finally { btn.disabled = false; }
  });

  tbody.addEventListener("click", async (e) => {
    const btn = e.target.closest("[data-action]"); if (!btn) return;
    const id = btn.dataset.id; const record = rows.find((r) => r.id === id);
    if (btn.dataset.action === "edit") { clearAlert(alerts); openForm(record); return; }
    if (btn.dataset.action === "delete") {
      if (!confirm(`Hapus guru "${record?.full_name || ""}"?`)) return;
      clearAlert(alerts);
      try { await deleteTeacher(id); showAlert(alerts, "Guru dihapus.", "success"); rows = await refresh(); }
      catch (err) { console.error(err); showAlert(alerts, "Gagal menghapus. Pastikan guru tidak dipakai di data lain.", "error"); }
    }
  });
}

init().catch((err) => { console.error(err); showAlert(alerts, "Gagal memuat data guru.", "error"); });
