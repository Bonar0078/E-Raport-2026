import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert, clearAlert } from "../components/alerts.js";
import { escapeHtml } from "../utils/dom.js";
import { listSubjects, createSubject, updateSubject, deleteSubject } from "../services/subjects-service.js";

const alerts = document.getElementById("page-alerts");
const formPanel = document.getElementById("form-panel");
const form = document.getElementById("data-form");
const tbody = document.getElementById("table-body");
const subtitle = document.getElementById("table-subtitle");

function openForm(record = null) {
  form.reset();
  document.getElementById("record-id").value = record?.id || "";
  document.getElementById("form-title").textContent = record ? "Edit Mapel" : "Tambah Mapel";
  document.getElementById("code").value = record?.code || "";
  document.getElementById("name").value = record?.name || "";
  document.getElementById("is_active").value = String(record?.is_active ?? true);
  formPanel.classList.remove("d-none");
}
function closeForm() { form.reset(); document.getElementById("record-id").value = ""; formPanel.classList.add("d-none"); }
function renderRows(rows) {
  if (!rows.length) { tbody.innerHTML = `<tr><td colspan="4" class="text-muted">Belum ada data mata pelajaran.</td></tr>`; return; }
  tbody.innerHTML = rows.map((r) => `
    <tr>
      <td>${escapeHtml(r.code)}</td>
      <td>${escapeHtml(r.name)}</td>
      <td><span class="badge ${r.is_active ? "text-bg-success" : "text-bg-secondary"}">${r.is_active ? "Aktif" : "Nonaktif"}</span></td>
      <td class="text-end">
        <button class="btn btn-sm btn-ghost me-1" data-action="edit" data-id="${r.id}">Edit</button>
        <button class="btn btn-sm btn-ghost text-danger" data-action="delete" data-id="${r.id}">Hapus</button>
      </td>
    </tr>`).join("");
}
async function refresh() { const rows = await listSubjects(); renderRows(rows); subtitle.textContent = `${rows.length} mata pelajaran.`; return rows; }

async function init() {
  const auth = await requireAuth({ allowedRoles: ["super_admin"] });
  if (!auth) return;
  renderSidebar(document.getElementById("app-sidebar"), { profile: auth.profile, activePage: "subjects" });
  renderHeader(document.getElementById("app-header"), { profile: auth.profile, title: "Mata Pelajaran" });
  let rows = await refresh();
  document.getElementById("btn-add").addEventListener("click", () => { clearAlert(alerts); openForm(); });
  document.getElementById("btn-cancel").addEventListener("click", closeForm);
  form.addEventListener("submit", async (e) => {
    e.preventDefault(); clearAlert(alerts);
    const id = document.getElementById("record-id").value;
    const payload = { code: document.getElementById("code").value.trim(), name: document.getElementById("name").value.trim(), is_active: document.getElementById("is_active").value === "true" };
    if (!payload.code || !payload.name) { showAlert(alerts, "Kode dan nama wajib diisi.", "warning"); return; }
    const btn = document.getElementById("btn-save"); btn.disabled = true;
    try {
      if (id) await updateSubject(id, payload); else await createSubject(payload);
      showAlert(alerts, id ? "Mapel diperbarui." : "Mapel ditambahkan.", "success"); closeForm(); rows = await refresh();
    } catch (err) { console.error(err); showAlert(alerts, err.message || "Gagal menyimpan mapel.", "error"); }
    finally { btn.disabled = false; }
  });
  tbody.addEventListener("click", async (e) => {
    const btn = e.target.closest("[data-action]"); if (!btn) return;
    const record = rows.find((r) => r.id === btn.dataset.id);
    if (btn.dataset.action === "edit") { clearAlert(alerts); openForm(record); return; }
    if (btn.dataset.action === "delete") {
      if (!confirm(`Hapus mapel "${record?.name || ""}"?`)) return;
      try { await deleteSubject(record.id); showAlert(alerts, "Mapel dihapus.", "success"); rows = await refresh(); }
      catch (err) { console.error(err); showAlert(alerts, "Gagal menghapus. Mapel mungkin sudah dipakai.", "error"); }
    }
  });
}
init().catch((err) => { console.error(err); showAlert(alerts, "Gagal memuat data mapel.", "error"); });
