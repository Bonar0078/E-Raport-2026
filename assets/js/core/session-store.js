const PROFILE_KEY = "erapor.profile";

export function saveProfile(profile) {
  localStorage.setItem(PROFILE_KEY, JSON.stringify(profile));
}

export function getStoredProfile() {
  const raw = localStorage.getItem(PROFILE_KEY);
  if (!raw) return null;
  try {
    return JSON.parse(raw);
  } catch {
    localStorage.removeItem(PROFILE_KEY);
    return null;
  }
}

export function clearStoredProfile() {
  localStorage.removeItem(PROFILE_KEY);
}
