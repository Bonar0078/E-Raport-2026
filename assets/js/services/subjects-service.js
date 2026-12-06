import { supabase } from "../config/supabase-client.js";

const TABLE = "subjects";
const SELECT = "id, code, name, is_active";

export async function listSubjects() {
  const { data, error } = await supabase.from(TABLE).select(SELECT).order("name", { ascending: true }).limit(200);
  if (error) throw error;
  return data || [];
}

export async function createSubject(payload) {
  const { data, error } = await supabase.from(TABLE).insert(payload).select(SELECT).single();
  if (error) throw error;
  return data;
}

export async function updateSubject(id, payload) {
  const { data, error } = await supabase.from(TABLE).update(payload).eq("id", id).select(SELECT).single();
  if (error) throw error;
  return data;
}

export async function deleteSubject(id) {
  const { error } = await supabase.from(TABLE).delete().eq("id", id);
  if (error) throw error;
}