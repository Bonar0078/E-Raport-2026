import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert, clearAlert } from "../components/alerts.js";
import { escapeHtml } from "../utils/dom.js";
import {
  listMyAssignments, listClassStudents, getOrCreateDefaultScheme, listComponents,
  listAssessments, upsertAssessments, getSubmission, upsertSubmission
} from "../services/grading-service.js";

const alerts = document.getElementById("page-alerts");
const assignmentSelect = document.getElementById("assignment-select");
const panel = document.getElementById("grading-panel");
const head = document.getElementById("scores-head");
const body = document.getElementById("scores-body");
const saveStatus = document.getElementById("save-status");
const submissionBadge = document.getElementById("submission-badge");

let assignments = [];
let current = null; // { assignment, scheme, components, students, assessmentMap }
let currentUserId = null;

function badge(status) {
  const map = { draft: ["secondary", "Draft"], submitted: ["primary", "Diajukan"], returned: ["warning", "Dikembalikan"], approved: ["success", "Disetujui"] };
  const m = map[status] || ["secondary", status || "Draft"];
  return `<span class="badge text-bg-${m[0]}">${m[1]}</span>`;
}

function getKey(studentId, componentId) { return `${studentId}::${componentId}`; }

function renderTable() {
  const { components, students, assessmentMap } = current;
  head.innerHTML = `<tr><th style="min-width:220px">Siswa</th>${components.map((c) => `<th style="min-width:140px">${escapeHtml(c.name)}<div class="text-muted" style="font-size:.74rem;font-weight:500">Maks ${c.maximum_score}</div></th>`).join("")}</tr>`;
  if (!students.length) {
    body.innerHTML = `<tr><td colspan="${components.length + 1}" class="text-muted">Belum ada siswa aktif di kelas ini.</td></tr>`;
    return;
  }
  body.innerHTML = students.map((s) => {
    const cells = components.map((c) => {
      const key = getKey(s.id, c.id);
      const rec = assessmentMap.get(key);
      const val = rec?.score ?? "";
      return `<td><input class="form-control form-control-sm score-input" type="number" min="0" max="${c.maximum_score}" step="0.01" data-student-id="${s.id}" data-component-id="${c.id}" data-max="${c.maximum_score}" value="${val === null ? "" : val}" placeholder="-"></td>`;
    }).join("");
    return `<tr><td><div style="font-weight:600">${escapeHtml(s.full_name)}</div><div class="text-muted" style="font-size:.78rem">${escapeHtml(s.student_number || "-")}</div></td>${cells}</tr>`;
  }).join("");
}

function collectRows() {
  const inputs = [...document.querySelectorAll(".score-input")];
  const rows = [];
  for (const input of inputs) {
    const raw = input.value.trim();
    const studentId = input.dataset.studentId;
    const componentId = input.dataset.componentId;
    const max = Number(input.dataset.max);
    const key = getKey(studentId, componentId);
    const existing = current.assessmentMap.get(key);
    if (raw === "") {
      // keep null score as not_assessed only if no prior record; skip creating empty rows unless existing exists
      if (existing) rows.push({ assessment_component_id: componentId, student_id: studentId, score: null, assessment_status: "not_assessed", assessed_by: currentUserId, assessed_at: new Date().toISOString() });
      continue;
    }
    const score = Number(raw);
    if (Number.isNaN(score) || score < 0 || score > max) {
      input.classList.add("is-invalid");
      throw new Error(`Nilai harus antara 0 sampai ${max}.`);
    }
    input.classList.remove("is-invalid");
    rows.push({ assessment_component_id: componentId, student_id: studentId, score, assessment_status: "assessed", assessed_by: currentUserId, assessed_at: new Date().toISOString() });
  }
  return rows;
}

async function loadAssignment(assignmentId) {
  clearAlert(alerts); saveStatus.textContent = "";
  const assignment = assignments.find((a) => a.id === assignmentId);
  if (!assignment) { showAlert(alerts, "Pilih penugasan terlebih dahulu.", "warning"); return; }

  panel.classList.remove("d-none");
  body.innerHTML = `<tr><td class="text-muted">Memuat data...</td></tr>`;
  const scheme = await getOrCreateDefaultScheme(assignment.id, assignment.subjects?.name);
  const [components, students, submission] = await Promise.all([
    listComponents(scheme.id),
    listClassStudents(assignment.class_id, assignment.academic_year_id),
    getSubmission(assignment.id, assignment.semester_id),
  ]);
  const assessments = await listAssessments(components.map((c) => c.id), students.map((s) => s.id));
  const assessmentMap = new Map(assessments.map((a) => [getKey(a.student_id, a.assessment_component_id), a]));

  current = { assignment, scheme, components, students, assessmentMap };
  document.getElementById("grading-title").textContent = `Nilai - ${assignment.subjects?.name || "Mapel"}`;
  document.getElementById("grading-subtitle").textContent = `${assignment.classes?.name || "-"} • ${assignment.semesters?.name || "-"} • ${assignment.academic_years?.name || "-"}`;
  submissionBadge.innerHTML = badge(submission?.status || "draft");
  renderTable();
  if (submission?.review_comment) {
    showAlert(alerts, `Catatan review: ${submission.review_comment}`, "warning");
  }
}

async function save(submit = false) {
  if (!current) return;
  clearAlert(alerts); saveStatus.textContent = "Menyimpan...";
  const rows = collectRows();
  await upsertAssessments(rows);
  const payload = {
    teacher_assignment_id: current.assignment.id,
    semester_id: current.assignment.semester_id,
    status: submit ? "submitted" : "draft",
    submitted_by: currentUserId,
    submitted_at: submit ? new Date().toISOString() : null,
  };
  const sub = await upsertSubmission(payload);
  submissionBadge.innerHTML = badge(sub.status);
  saveStatus.textContent = submit ? "Tersimpan dan diajukan." : "Draft tersimpan.";
  showAlert(alerts, submit ? "Nilai berhasil diajukan." : "Draft nilai tersimpan.", "success");
}

async function init() {
  const auth = await requireAuth({ allowedRoles: ["teacher", "homeroom_teacher"] });
  if (!auth) return;
  currentUserId = auth.session.user.id;
  renderSidebar(document.getElementById("app-sidebar"), { profile: auth.profile, activePage: "input-nilai" });
  renderHeader(document.getElementById("app-header"), { profile: auth.profile, title: "Input Nilai" });

  assignments = await listMyAssignments();
  if (!assignments.length) {
    assignmentSelect.innerHTML = `<option value="">Tidak ada penugasan aktif</option>`;
    showAlert(alerts, "Belum ada penugasan aktif untuk akun ini. Minta admin menambahkan penugasan.", "warning");
    return;
  }
  assignmentSelect.innerHTML = `<option value="">- pilih penugasan -</option>` + assignments.map((a) => {
    const label = `${a.subjects?.name || "-"} — ${a.classes?.name || "-"} — ${a.semesters?.name || "-"} (${a.academic_years?.name || "-"})`;
    return `<option value="${a.id}">${escapeHtml(label)}</option>`;
  }).join("");

  document.getElementById("btn-load").addEventListener("click", () => loadAssignment(assignmentSelect.value).catch((err) => {
    console.error(err); showAlert(alerts, err.message || "Gagal memuat data penilaian.", "error");
  }));
  document.getElementById("btn-save").addEventListener("click", async (e) => {
    e.currentTarget.disabled = true;
    try { await save(false); } catch (err) { console.error(err); showAlert(alerts, err.message || "Gagal menyimpan nilai.", "error"); saveStatus.textContent = ""; }
    finally { e.currentTarget.disabled = false; }
  });
  document.getElementById("btn-submit").addEventListener("click", async (e) => {
    if (!confirm("Ajukan nilai untuk penugasan ini?")) return;
    e.currentTarget.disabled = true;
    try { await save(true); } catch (err) { console.error(err); showAlert(alerts, err.message || "Gagal mengajukan nilai.", "error"); saveStatus.textContent = ""; }
    finally { e.currentTarget.disabled = false; }
  });
}

init().catch((err) => { console.error(err); showAlert(alerts, "Gagal memuat halaman input nilai.", "error"); });

