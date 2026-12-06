import { supabase } from "../config/supabase-client.js";
import { redirectIfAuthenticated } from "../core/auth-guard.js";
import { showAlert, clearAlert } from "../components/alerts.js";

const form = document.getElementById("login-form");
const submitBtn = document.getElementById("login-submit");
const alerts = document.getElementById("page-alerts");

function setLoading(loading) {
  submitBtn.disabled = loading;
  submitBtn.querySelector(".btn-label").textContent = loading ? "Memproses..." : "Masuk";
}

function showErrorFromQuery() {
  const params = new URLSearchParams(window.location.search);
  const msg = params.get("error");
  if (msg) showAlert(alerts, msg, "error");
}

async function init() {
  showErrorFromQuery();
  await redirectIfAuthenticated();
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  clearAlert(alerts);

  const email = form.email.value.trim();
  const password = form.password.value;

  if (!email || !password) {
    showAlert(alerts, "Email dan kata sandi wajib diisi.", "warning");
    return;
  }

  setLoading(true);
  const { error } = await supabase.auth.signInWithPassword({ email, password });
  setLoading(false);

  if (error) {
    const message = error.message?.toLowerCase().includes("invalid login")
      ? "Email atau kata sandi salah."
      : "Gagal masuk. Periksa koneksi lalu coba lagi.";
    showAlert(alerts, message, "error");
    return;
  }

  window.location.replace("/dashboard.html");
});

init();
