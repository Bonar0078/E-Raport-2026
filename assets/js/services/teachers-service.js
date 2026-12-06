import { supabase } from "../config/supabase-client.js";

const TABLE = "teachers";
const SELECT = "id, employee_number, full_name, email, phone, is_active";

export async function listTeachers() {
  const { data, error } = await supabase.from(TABLE).select(SELECT).order("full_name", { ascending: true }).limit(200);
  if (error) throw error;
  return data || [];
}

export async function createTeacher(payload) {
  const { data, error } = await supabase.from(TABLE).insert(payload).select(SELECT).single();
  if (error) throw error;
  return data;
}

export async function updateTeacher(id, payload) {
  const { data, error } = await supabase.from(TABLE).update(payload).eq("id", id).select(SELECT).single();
  if (error) throw error;
  return data;
}

export async function deleteTeacher(id) {
  const { error } = await supabase.from(TABLE).delete().eq("id", id);
  if (error) throw error;
}