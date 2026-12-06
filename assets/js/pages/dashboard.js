import { requireAuth } from "../core/auth-guard.js";
import { renderSidebar } from "../components/sidebar.js";
import { renderHeader } from "../components/header.js";
import { showAlert } from "../components/alerts.js";
import { MENU_ITEMS, ROLE_LABELS } from "../config/menu-config.js";
import { supabase } from "../config/supabase-client.js";

const alerts = document.getElementById("page-alerts");

function initials(name) {
  return (name || "U").split(/\s+/).filter(Boolean).slice(0, 2).map((p) => p[0].toUpperCase()).join("");
}

function renderQuickActions(roles) {
  const container = document.getElementById("quick-actions");
  const items = MENU_ITEMS.flatMap((s) => s.items).filter((item) => item.page !== "dashboard" && item.roles.some((r) => roles.includes(r)));
  if (items.length === 0) {
    container.innerHTML = `<p class="text-muted mb-0">Belum ada modul yang tersedia untuk peran ini.</p>`;
    return;
  }
  container.innerHTML = items.map((item) => `
    <a class="quick-action" href="${item.href}">
      <div class="quick-action-icon"><i class="bi ${item.icon}"></i></div>
      <div>
        <div class="quick-action-title">${item.label}</div>
        <div class="quick-action-desc">Buka modul ${item.label.toLowerCase()}.</div>
      </div>
    </a>
  `).join("");
}

async function loadStats(profile) {
  const canAdmin = profile.roles.includes("super_admin") || profile.roles.includes("principal");
  if (!canAdmin) {
    document.getElementById("stat-students").textContent = "—";
    document.getElementById("stat-teachers").textContent = "—";
    document.getElementById("stat-classes").textContent = "—";
    document.getElementById("stat-reports").textContent = "—";
    return;
  }
  try {
    const [students, teachers, classes, reports] = await Promise.all([
      supabase.from("students").select("id", { count: "exact", head: true }).eq("is_active", true),
      supabase.from("teachers").select("id", { count: "exact", head: true }).eq("is_active", true),
      supabase.from("classes").select("id", { count: "exact", head: true }).eq("is_active", true),
      supabase.from("report_cards").select("id", { count: "exact", head: true }),
    ]);
    document.getElementById("stat-students").textContent = students.count ?? "0";
    document.getElementById("stat-teachers").textContent = teachers.count ?? "0";
    document.getElementById("stat-classes").textContent = classes.count ?? "0";
    document.getElementById("stat-reports").textContent = reports.count ?? "0";
  } catch (err) {
    console.error("dashboard stats error", err);
  }
}

async function init() {
  const auth = await requireAuth();
  if (!auth) return;
  const { profile } = auth;

  renderSidebar(document.getElementById("app-sidebar"), { profile, activePage: "dashboard" });
  renderHeader(document.getElementById("app-header"), { profile, title: "Dashboard" });

  document.getElementById("dashboard-subtitle").textContent = `Selamat datang, ${profile.full_name || "Pengguna"}.`;
  document.getElementById("meta-name").textContent = profile.full_name || "—";
  document.getElementById("meta-email").textContent = profile.email || "—";
  document.getElementById("meta-role").textContent = (profile.roles || []).map((r) => ROLE_LABELS[r] || r).join(", ") || "—";

  renderQuickActions(profile.roles || []);
  await loadStats(profile);
}

init().catch((err) => {
  console.error(err);
  showAlert(alerts, "Gagal memuat dashboard. Muat ulang halaman.", "error");
});
