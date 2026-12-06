import { supabase } from "../config/supabase-client.js";
import { saveProfile, clearStoredProfile } from "./session-store.js";

function normalizeRoles(roleRows) {
  return (roleRows || [])
    .map((row) => row.roles?.code)
    .filter(Boolean);
}

export async function getSession() {
  const { data, error } = await supabase.auth.getSession();
  if (error) return null;
  return data.session || null;
}

export async function getCurrentProfile(session) {
  const userId = session.user.id;
  const { data: profile, error: profileError } = await supabase
    .from("profiles")
    .select("id, email, full_name, is_active")
    .eq("id", userId)
    .maybeSingle();

  if (profileError) throw profileError;
  if (!profile) throw new Error("Profil pengguna tidak ditemukan.");
  if (profile.is_active !== true) throw new Error("Akun Anda tidak aktif. Hubungi admin sekolah.");

  const { data: roleRows, error: roleError } = await supabase
    .from("user_roles")
    .select("roles(code, name)")
    .eq("user_id", userId);

  if (roleError) throw roleError;
  const roles = normalizeRoles(roleRows);
  if (roles.length === 0) throw new Error("Akun belum memiliki peran. Hubungi admin sekolah.");

  const result = { ...profile, roles };
  saveProfile(result);
  return result;
}

export async function requireAuth({ allowedRoles = null } = {}) {
  const session = await getSession();
  if (!session) {
    window.location.replace("/login.html");
    return null;
  }

  try {
    const profile = await getCurrentProfile(session);
    if (allowedRoles && !profile.roles.some((r) => allowedRoles.includes(r))) {
      window.location.replace("/dashboard.html");
      return null;
    }
    return { session, profile };
  } catch (error) {
    clearStoredProfile();
    await supabase.auth.signOut();
    const message = encodeURIComponent(error?.message || "Sesi tidak valid.");
    window.location.replace(`/login.html?error=${message}`);
    return null;
  }
}

export async function redirectIfAuthenticated() {
  const session = await getSession();
  if (!session) return false;
  try {
    await getCurrentProfile(session);
    window.location.replace("/dashboard.html");
    return true;
  } catch {
    clearStoredProfile();
    await supabase.auth.signOut();
    return false;
  }
}

export async function logout() {
  clearStoredProfile();
  await supabase.auth.signOut();
  window.location.replace("/login.html");
}
