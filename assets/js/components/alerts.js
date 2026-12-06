function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

export function showAlert(container, message, type = "info") {
  if (!container) return;
  const typeClass = {
    error: "alert-app-error",
    success: "alert-app-success",
    warning: "alert-app-warning",
    info: "alert-app-info",
  }[type] || "alert-app-info";

  container.innerHTML = `<div class="alert-app ${typeClass}" role="alert">${escapeHtml(message)}</div>`;
}

export function clearAlert(container) {
  if (!container) return;
  container.innerHTML = "";
}
