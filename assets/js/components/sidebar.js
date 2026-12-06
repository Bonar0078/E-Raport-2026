import { MENU_ITEMS, ROLE_LABELS } from "../config/menu-config.js";
import { logout } from "../core/auth-guard.js";

function initials(name) {
  return (name || "U")
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((p) => p[0].toUpperCase())
    .join("");
}

function visibleMenu(roles) {
  return MENU_ITEMS.map((section) => ({
    ...section,
    items: section.items.filter((item) => item.roles.some((r) => roles.includes(r))),
  })).filter((section) => section.items.length > 0);
}

export function renderSidebar(container, { profile, activePage }) {
  if (!container) return;
  const roles = profile.roles || [];
  const sections = visibleMenu(roles);
  const roleLabel = ROLE_LABELS[roles[0]] || "Pengguna";

  container.innerHTML = `
    <div class="sidebar-brand">
      <div class="sidebar-brand-mark">ER</div>
      <div>
        <div class="sidebar-brand-name">E-Rapor SMK</div>
        <div class="sidebar-brand-sub">Manajemen nilai & rapor</div>
      </div>
    </div>
    <nav class="sidebar-nav" aria-label="Menu utama">
      ${sections.map((section) => `
        <div class="sidebar-section">${section.section}</div>
        ${section.items.map((item) => `
          <a class="sidebar-link ${item.page === activePage ? "is-active" : ""}" href="${item.href}">
            <i class="bi ${item.icon}"></i>
            <span>${item.label}</span>
          </a>
        `).join("")}
      `).join("")}
    </nav>
    <div class="sidebar-footer">
      <div class="sidebar-user">
        <div class="sidebar-avatar">${initials(profile.full_name)}</div>
        <div>
          <div class="sidebar-user-name">${profile.full_name || "Pengguna"}</div>
          <div class="sidebar-user-role">${roleLabel}</div>
        </div>
      </div>
      <button type="button" class="btn btn-ghost w-100" id="sidebar-logout">
        <i class="bi bi-box-arrow-right me-2"></i>Keluar
      </button>
    </div>
  `;

  container.querySelector("#sidebar-logout")?.addEventListener("click", () => logout());
}
