import { supabase } from "../config/supabase-client.js";

export async function listMyAssignments() {
  const { data, error } = await supabase
    .from("teacher_assignments")
    .select("id, teacher_id, class_id, subject_id, academic_year_id, semester_id, assignment_status, subjects(name), classes(name), academic_years(name), semesters(name)")
    .eq("assignment_status", "active")
    .order("created_at", { ascending: false });
  if (error) throw error;
  return data || [];
}

export async function listClassStudents(classId, academicYearId) {
  const { data, error } = await supabase
    .from("class_memberships")
    .select("student_id, students(id, student_number, full_name)")
    .eq("class_id", classId)
    .eq("academic_year_id", academicYearId)
    .eq("membership_status", "active")
    .order("students(full_name)", { ascending: true });
  if (error) throw error;
  return (data || []).map((row) => row.students).filter(Boolean);
}

export async function getOrCreateDefaultScheme(assignmentId, subjectName) {
  const { data: existing, error: findError } = await supabase
    .from("assessment_schemes")
    .select("id, name")
    .eq("teacher_assignment_id", assignmentId)
    .order("created_at", { ascending: true })
    .limit(1);
  if (findError) throw findError;
  if (existing && existing.length > 0) return existing[0];

  const { data: created, error: createError } = await supabase
    .from("assessment_schemes")
    .insert({
      teacher_assignment_id: assignmentId,
      name: `Penilaian ${subjectName || "Mapel"}`,
      calculation_method: "weighted",
      is_active: true,
    })
    .select("id, name")
    .single();
  if (createError) throw createError;

  const components = [
    { assessment_scheme_id: created.id, name: "Tugas/Formatif", component_type: "score", weight: 30, maximum_score: 100, sequence: 1, is_required: true },
    { assessment_scheme_id: created.id, name: "Sumatif Tengah", component_type: "score", weight: 30, maximum_score: 100, sequence: 2, is_required: true },
    { assessment_scheme_id: created.id, name: "Sumatif Akhir", component_type: "score", weight: 40, maximum_score: 100, sequence: 3, is_required: true },
  ];
  const { error: compError } = await supabase.from("assessment_components").insert(components);
  if (compError) throw compError;
  return created;
}

export async function listComponents(schemeId) {
  const { data, error } = await supabase
    .from("assessment_components")
    .select("id, name, maximum_score, weight, sequence")
    .eq("assessment_scheme_id", schemeId)
    .order("sequence", { ascending: true });
  if (error) throw error;
  return data || [];
}

export async function listAssessments(componentIds, studentIds) {
  if (!componentIds.length || !studentIds.length) return [];
  const { data, error } = await supabase
    .from("student_assessments")
    .select("id, assessment_component_id, student_id, score, assessment_status")
    .in("assessment_component_id", componentIds)
    .in("student_id", studentIds);
  if (error) throw error;
  return data || [];
}

export async function upsertAssessments(rows) {
  if (!rows.length) return [];
  const { data, error } = await supabase
    .from("student_assessments")
    .upsert(rows, { onConflict: "assessment_component_id,student_id" })
    .select("id, assessment_component_id, student_id, score, assessment_status");
  if (error) throw error;
  return data || [];
}

export async function getSubmission(assignmentId, semesterId) {
  const { data, error } = await supabase
    .from("grade_submissions")
    .select("id, status, submitted_at, review_comment")
    .eq("teacher_assignment_id", assignmentId)
    .eq("semester_id", semesterId)
    .maybeSingle();
  if (error) throw error;
  return data;
}

export async function upsertSubmission(payload) {
  const { data, error } = await supabase
    .from("grade_submissions")
    .upsert(payload, { onConflict: "teacher_assignment_id,semester_id" })
    .select("id, status, submitted_at, review_comment")
    .single();
  if (error) throw error;
  return data;
}
