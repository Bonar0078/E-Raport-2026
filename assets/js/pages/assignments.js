import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert, clearAlert } from "../components/alerts.js";
import { escapeHtml } from "../utils/dom.js";
import { listAssignments, createAssignment, updateAssignment, deleteAssignment } from "../services/assignments-service.js";
import { listAcademicYears, listSemesters } from "../services/academic-service.js";
import { listTeachers } from "../services/teachers-service.js";
import { listClasses } from "../services/classes-service.js";
import { listSubjects } from "../services/subjects-service.js";

const alerts = document.getElementById("page-alerts");
const formPanel = document.getElementById("form-panel");
const form = document.getElementById("data-form");
const tbody = document.getElementById("table-body");
const subtitle = document.getElementById("table-subtitle");
let semesters = [];

function fillSelect(id, items, labelFn, placeholder = "- pilih -") {
  const el = document.getElementById(id);
  el.innerHTML = `<option value="">${placeholder}</option>` + items.map((i) => `<option value="${i.id}">${escapeHtml(labelFn(i))}</option>`).join("");
}

function syncSemesters(academicYearId, selectedId = "") {
  const filtered = semesters.filter((s) => s.academic_year_id === academicYearId);
  fillSelect("semester_id", filtered, (s) => s.name, "- pilih semester -");
  if (selectedId) document.getElementById("semester_id").value = selectedId;
}

function openForm(record = null) {
  form.reset();
  document.getElementById("record-id").value = record?.id || "";
  document.getElementById("form-title").textContent = record ? "Edit Penugasan" : "Tambah Penugasan";
  document.getElementById("teacher_id").value = record?.teacher_id || "";
  document.getElementById("class_id").value = record?.class_id || "";
  document.getElementById("subject_id").value = record?.subject_id || "";
  document.getElementById("academic_year_id").value = record?.academic_year_id || "";
  syncSemesters(record?.academic_year_id || document.getElementById("academic_year_id").value, record?.semester_id || "");
  document.getElementById("assignment_status").value = record?.assignment_status || "active";
  formPanel.classList.remove("d-none");
}
function closeForm() { form.reset(); document.getElementById("record-id").value = ""; formPanel.classList.add("d-none"); }

function renderRows(rows) {
  if (!rows.length) { tbody.innerHTML = `<tr><td colspan="7" class="text-muted">Belum ada penugasan.</td></tr>`; return; }
  tbody.innerHTML = rows.map((r) => `
    <tr>
      <td>${escapeHtml(r.teachers?.full_name || "-")}</td>
      <td>${escapeHtml(r.classes?.name || "-")}</td>
      <td>${escapeHtml(r.subjects?.name || "-")}</td>
      <td>${escapeHtml(r.academic_years?.name || "-")}</td>
      <td>${escapeHtml(r.semesters?.name || "-")}</td>
      <td><span class="badge ${r.assignment_status === "active" ? "text-bg-success" : "text-bg-secondary"}">${r.assignment_status === "active" ? "Aktif" : "Nonaktif"}</span></td>
      <td class="text-end">
        <button class="btn btn-sm btn-ghost me-1" data-action="edit" data-id="${r.id}">Edit</button>
        <button class="btn btn-sm btn-ghost text-danger" data-action="delete" data-id="${r.id}">Hapus</button>
      </td>
    </tr>`).join("");
}

async function refresh() { const rows = await listAssignments(); renderRows(rows); subtitle.textContent = `${rows.length} penugasan.`; return rows; }

async function init() {
  const auth = await requireAuth({ allowedRoles: ["super_admin"] });
  if (!auth) return;
  renderSidebar(document.getElementById("app-sidebar"), { profile: auth.profile, activePage: "assignments" });
  renderHeader(document.getElementById("app-header"), { profile: auth.profile, title: "Penugasan Guru" });

  const [teachers, classes, subjects, years, sems] = await Promise.all([listTeachers(), listClasses(), listSubjects(), listAcademicYears(), listSemesters()]);
  semesters = sems;
  fillSelect("teacher_id", teachers, (t) => t.full_name, "- pilih guru -");
  fillSelect("class_id", classes, (c) => c.name, "- pilih kelas -");
  fillSelect("subject_id", subjects, (s) => s.name, "- pilih mapel -");
  fillSelect("academic_year_id", years, (y) => y.name, "- pilih tahun ajaran -");
  syncSemesters("");

  let rows = await refresh();
  document.getElementById("academic_year_id").addEventListener("change", (e) => syncSemesters(e.target.value));
  document.getElementById("btn-add").addEventListener("click", () => { clearAlert(alerts); openForm(); });
  document.getElementById("btn-cancel").addEventListener("click", closeForm);
  form.addEventListener("submit", async (e) => {
    e.preventDefault(); clearAlert(alerts);
    const id = document.getElementById("record-id").value;
    const payload = {
      teacher_id: document.getElementById("teacher_id").value,
      class_id: document.getElementById("class_id").value,
      subject_id: document.getElementById("subject_id").value,
      academic_year_id: document.getElementById("academic_year_id").value,
      semester_id: document.getElementById("semester_id").value,
      assignment_status: document.getElementById("assignment_status").value,
    };
    if (Object.values(payload).some((v) => !v)) { showAlert(alerts, "Semua field wajib diisi.", "warning"); return; }
    const btn = document.getElementById("btn-save"); btn.disabled = true;
    try {
      if (id) await updateAssignment(id, payload); else await createAssignment(payload);
      showAlert(alerts, id ? "Penugasan diperbarui." : "Penugasan ditambahkan.", "success"); closeForm(); rows = await refresh();
    } catch (err) { console.error(err); showAlert(alerts, err.message || "Gagal menyimpan penugasan.", "error"); }
    finally { btn.disabled = false; }
  });
  tbody.addEventListener("click", async (e) => {
    const btn = e.target.closest("[data-action]"); if (!btn) return;
    const record = rows.find((r) => r.id === btn.dataset.id);
    if (btn.dataset.action === "edit") { clearAlert(alerts); openForm(record); return; }
    if (btn.dataset.action === "delete") {
      if (!confirm("Hapus penugasan ini?")) return;
      try { await deleteAssignment(record.id); showAlert(alerts, "Penugasan dihapus.", "success"); rows = await refresh(); }
      catch (err) { console.error(err); showAlert(alerts, "Gagal menghapus. Penugasan mungkin sudah dipakai.", "error"); }
    }
  });
}
init().catch((err) => { console.error(err); showAlert(alerts, "Gagal memuat penugasan.", "error"); });
