import { supabase } from "../config/supabase-client.js";

const TABLE = "students";
const SELECT = "id, student_number, nisn, full_name, gender, is_active";

export async function listStudents() {
  const { data, error } = await supabase
    .from(TABLE)
    .select(SELECT)
    .order("full_name", { ascending: true })
    .limit(200);
  if (error) throw error;
  return data || [];
}

export async function createStudent(payload) {
  const { data, error } = await supabase.from(TABLE).insert(payload).select(SELECT).single();
  if (error) throw error;
  return data;
}

export async function updateStudent(id, payload) {
  const { data, error } = await supabase.from(TABLE).update(payload).eq("id", id).select(SELECT).single();
  if (error) throw error;
  return data;
}

export async function deleteStudent(id) {
  const { error } = await supabase.from(TABLE).delete().eq("id", id);
  if (error) throw error;
}