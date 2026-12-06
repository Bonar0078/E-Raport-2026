import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert, clearAlert } from "../components/alerts.js";
import { escapeHtml } from "../utils/dom.js";
import { listClasses, createClass, updateClass, deleteClass } from "../services/classes-service.js";
import { listAcademicYears, listEducationLevels, listStudyPrograms } from "../services/academic-service.js";
import { listTeachers } from "../services/teachers-service.js";

const alerts = document.getElementById("page-alerts");
const formPanel = document.getElementById("form-panel");
const form = document.getElementById("data-form");
const tbody = document.getElementById("table-body");
const subtitle = document.getElementById("table-subtitle");

function fillSelect(id, items, labelKey = "name", placeholder = "- pilih -") {
  const el = document.getElementById(id);
  el.innerHTML = `<option value="">${placeholder}</option>` + items.map((i) => `<option value="${i.id}">${escapeHtml(i[labelKey])}</option>`).join("");
}

function openForm(record = null) {
  form.reset();
  document.getElementById("record-id").value = record?.id || "";
  document.getElementById("form-title").textContent = record ? "Edit Kelas" : "Tambah Kelas";
  document.getElementById("name").value = record?.name || "";
  document.getElementById("academic_year_id").value = record?.academic_year_id || "";
  document.getElementById("grade_level_id").value = record?.grade_level_id || "";
  document.getElementById("study_program_id").value = record?.study_program_id || "";
  document.getElementById("homeroom_teacher_id").value = record?.homeroom_teacher_id || "";
  document.getElementById("is_active").value = String(record?.is_active ?? true);
  formPanel.classList.remove("d-none");
}
function closeForm() { form.reset(); document.getElementById("record-id").value = ""; formPanel.classList.add("d-none"); }

function renderRows(rows) {
  if (!rows.length) { tbody.innerHTML = `<tr><td colspan="7" class="text-muted">Belum ada data kelas.</td></tr>`; return; }
  tbody.innerHTML = rows.map((r) => `
    <tr>
      <td>${escapeHtml(r.name)}</td>
      <td>${escapeHtml(r.education_levels?.name || "-")}</td>
      <td>${escapeHtml(r.study_programs?.name || "-")}</td>
      <td>${escapeHtml(r.academic_years?.name || "-")}</td>
      <td>${escapeHtml(r.teachers?.full_name || "-")}</td>
      <td><span class="badge ${r.is_active ? "text-bg-success" : "text-bg-secondary"}">${r.is_active ? "Aktif" : "Nonaktif"}</span></td>
      <td class="text-end">
        <button class="btn btn-sm btn-ghost me-1" data-action="edit" data-id="${r.id}">Edit</button>
        <button class="btn btn-sm btn-ghost text-danger" data-action="delete" data-id="${r.id}">Hapus</button>
      </td>
    </tr>`).join("");
}

async function refresh() { const rows = await listClasses(); renderRows(rows); subtitle.textContent = `${rows.length} kelas.`; return rows; }

async function init() {
  const auth = await requireAuth({ allowedRoles: ["super_admin"] });
  if (!auth) return;
  renderSidebar(document.getElementById("app-sidebar"), { profile: auth.profile, activePage: "classes" });
  renderHeader(document.getElementById("app-header"), { profile: auth.profile, title: "Kelas" });

  const [years, levels, programs, teachers] = await Promise.all([listAcademicYears(), listEducationLevels(), listStudyPrograms(), listTeachers()]);
  fillSelect("academic_year_id", years, "name", "- pilih tahun ajaran -");
  fillSelect("grade_level_id", levels, "name", "- pilih tingkat -");
  fillSelect("study_program_id", programs, "name", "- (opsional) -");
  fillSelect("homeroom_teacher_id", teachers, "full_name", "- (opsional) -");

  let rows = await refresh();
  document.getElementById("btn-add").addEventListener("click", () => { clearAlert(alerts); openForm(); });
  document.getElementById("btn-cancel").addEventListener("click", closeForm);
  form.addEventListener("submit", async (e) => {
    e.preventDefault(); clearAlert(alerts);
    const id = document.getElementById("record-id").value;
    const payload = {
      name: document.getElementById("name").value.trim(),
      academic_year_id: document.getElementById("academic_year_id").value,
      grade_level_id: document.getElementById("grade_level_id").value,
      study_program_id: document.getElementById("study_program_id").value || null,
      homeroom_teacher_id: document.getElementById("homeroom_teacher_id").value || null,
      is_active: document.getElementById("is_active").value === "true",
    };
    if (!payload.name || !payload.academic_year_id || !payload.grade_level_id) { showAlert(alerts, "Nama, tahun ajaran, dan tingkat wajib diisi.", "warning"); return; }
    const btn = document.getElementById("btn-save"); btn.disabled = true;
    try {
      if (id) await updateClass(id, payload); else await createClass(payload);
      showAlert(alerts, id ? "Kelas diperbarui." : "Kelas ditambahkan.", "success"); closeForm(); rows = await refresh();
    } catch (err) { console.error(err); showAlert(alerts, err.message || "Gagal menyimpan kelas.", "error"); }
    finally { btn.disabled = false; }
  });
  tbody.addEventListener("click", async (e) => {
    const btn = e.target.closest("[data-action]"); if (!btn) return;
    const record = rows.find((r) => r.id === btn.dataset.id);
    if (btn.dataset.action === "edit") { clearAlert(alerts); openForm(record); return; }
    if (btn.dataset.action === "delete") {
      if (!confirm(`Hapus kelas "${record?.name || ""}"?`)) return;
      try { await deleteClass(record.id); showAlert(alerts, "Kelas dihapus.", "success"); rows = await refresh(); }
      catch (err) { console.error(err); showAlert(alerts, "Gagal menghapus. Kelas mungkin sudah dipakai.", "error"); }
    }
  });
}
init().catch((err) => { console.error(err); showAlert(alerts, "Gagal memuat data kelas.", "error"); });
