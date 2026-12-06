import { supabase } from "../config/supabase-client.js";

const TABLE = "classes";
const SELECT = "id, name, grade_level_id, study_program_id, academic_year_id, homeroom_teacher_id, is_active, education_levels(id,name), study_programs(id,name), academic_years(id,name), teachers(id,full_name)";

export async function listClasses() {
  const { data, error } = await supabase
    .from(TABLE)
    .select(SELECT)
    .order("name", { ascending: true })
    .limit(200);
  if (error) throw error;
  return data || [];
}

export async function createClass(payload) {
  const { data, error } = await supabase.from(TABLE).insert(payload).select("id").single();
  if (error) throw error;
  return data;
}

export async function updateClass(id, payload) {
  const { data, error } = await supabase.from(TABLE).update(payload).eq("id", id).select("id").single();
  if (error) throw error;
  return data;
}

export async function deleteClass(id) {
  const { error } = await supabase.from(TABLE).delete().eq("id", id);
  if (error) throw error;
}