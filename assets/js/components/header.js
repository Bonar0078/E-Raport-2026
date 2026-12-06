import { ROLE_LABELS } from "../config/menu-config.js";

function initials(name) {
  return (name || "U")
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((p) => p[0].toUpperCase())
    .join("");
}

export function renderHeader(container, { profile, title }) {
  if (!container) return;
  const role = ROLE_LABELS[profile.roles?.[0]] || "Pengguna";
  container.innerHTML = `
    <div class="header-inner">
      <div class="header-left">
        <button type="button" class="icon-btn menu-toggle" id="menu-toggle" aria-label="Buka menu" aria-controls="app-sidebar" aria-expanded="false">
          <i class="bi bi-list"></i>
        </button>
        <div class="header-page-title">${title}</div>
      </div>
      <div class="header-right">
        <div class="header-context">Peran: <strong>${role}</strong></div>
        <div class="header-user">
          <div class="header-avatar">${initials(profile.full_name)}</div>
          <div class="header-user-meta">
            <div style="font-size:.82rem;font-weight:700;color:var(--ink);line-height:1.2;">${profile.full_name || "Pengguna"}</div>
            <div style="font-size:.72rem;color:var(--ink-muted);">${profile.email || ""}</div>
          </div>
        </div>
      </div>
    </div>
  `;

  const toggle = container.querySelector("#menu-toggle");
  const sidebar = document.getElementById("app-sidebar");
  const backdrop = document.getElementById("sidebar-backdrop");
  const close = () => {
    sidebar?.classList.remove("is-open");
    backdrop?.setAttribute("hidden", "");
    toggle?.setAttribute("aria-expanded", "false");
  };
  const open = () => {
    sidebar?.classList.add("is-open");
    backdrop?.removeAttribute("hidden");
    toggle?.setAttribute("aria-expanded", "true");
  };
  toggle?.addEventListener("click", () => {
    if (sidebar?.classList.contains("is-open")) close(); else open();
  });
  backdrop?.addEventListener("click", close);
}
