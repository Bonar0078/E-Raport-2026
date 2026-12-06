import { supabase } from "../config/supabase-client.js";

const TABLE = "teacher_assignments";
const SELECT = "id, teacher_id, class_id, subject_id, academic_year_id, semester_id, assignment_status, teachers(id,full_name), classes(id,name), subjects(id,name), academic_years(id,name), semesters(id,name)";

export async function listAssignments() {
  const { data, error } = await supabase
    .from(TABLE)
    .select(SELECT)
    .order("created_at", { ascending: false })
    .limit(300);
  if (error) throw error;
  return data || [];
}

export async function createAssignment(payload) {
  const { data, error } = await supabase.from(TABLE).insert(payload).select("id").single();
  if (error) throw error;
  return data;
}

export async function updateAssignment(id, payload) {
  const { data, error } = await supabase.from(TABLE).update(payload).eq("id", id).select("id").single();
  if (error) throw error;
  return data;
}

export async function deleteAssignment(id) {
  const { error } = await supabase.from(TABLE).delete().eq("id", id);
  if (error) throw error;
}