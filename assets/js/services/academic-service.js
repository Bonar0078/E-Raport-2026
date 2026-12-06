import { supabase } from "../config/supabase-client.js";

export async function listAcademicYears() {
  const { data, error } = await supabase
    .from("academic_years")
    .select("id, name, is_active")
    .order("start_date", { ascending: false });
  if (error) throw error;
  return data || [];
}

export async function listSemesters(academicYearId = null) {
  let query = supabase
    .from("semesters")
    .select("id, name, semester_number, academic_year_id, is_active")
    .order("semester_number", { ascending: true });
  if (academicYearId) query = query.eq("academic_year_id", academicYearId);
  const { data, error } = await query;
  if (error) throw error;
  return data || [];
}

export async function listEducationLevels() {
  const { data, error } = await supabase
    .from("education_levels")
    .select("id, code, name")
    .order("sequence", { ascending: true });
  if (error) throw error;
  return data || [];
}

export async function listStudyPrograms() {
  const { data, error } = await supabase
    .from("study_programs")
    .select("id, code, name")
    .order("name", { ascending: true });
  if (error) throw error;
  return data || [];
}