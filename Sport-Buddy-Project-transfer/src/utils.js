export function dateOffset(days) {
  const date = new Date();
  date.setHours(12, 0, 0, 0);
  date.setDate(date.getDate() + days);
  return date.toISOString().slice(0, 10);
}

export function escapeHTML(value) {
  return String(value == null ? "" : value).replace(/[&<>"']/g, (c) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#39;",
  }[c]));
}

export function readStorage(key, fallback) {
  try {
    const raw = localStorage.getItem(key);
    return raw ? JSON.parse(raw) : fallback;
  } catch {
    return fallback;
  }
}

export function saveStorage(key, value) {
  try {
    localStorage.setItem(key, JSON.stringify(value));
    return true;
  } catch {
    return false;
  }
}

export function slugify(value) {
  return String(value || "")
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "");
}

export function localStartFields(value) {
  if (!value) return { date: "", time: "" };
  const start = new Date(value);
  if (Number.isNaN(start.valueOf())) return { date: "", time: "" };
  const pad = (part) => String(part).padStart(2, "0");
  return {
    date: start.getFullYear() + "-" + pad(start.getMonth() + 1) + "-" + pad(start.getDate()),
    time: pad(start.getHours()) + ":" + pad(start.getMinutes()),
  };
}

export function dateLabel(value, opts) {
  if (!value) return "N/A";
  const normalized = value.length > 10 ? value : value + "T12:00:00";
  const date = new Date(normalized);
  if (Number.isNaN(date.valueOf())) return "N/A";
  return new Intl.DateTimeFormat(
    "en-MY",
    opts || { weekday: "short", day: "numeric", month: "short" },
  ).format(date);
}

export function timeLabel(value) {
  if (!value) return "N/A";
  const [h, m] = value.split(":").map(Number);
  if (Number.isNaN(h) || Number.isNaN(m)) return "N/A";
  const date = new Date();
  date.setHours(h, m, 0, 0);
  return new Intl.DateTimeFormat("en-MY", { hour: "numeric", minute: "2-digit" }).format(date);
}

export function statusClass(value) {
  if (value === "Full") return "status-full";
  if (value === "Almost full" || value === "Pending") return "status-almost";
  if (value === "Draft") return "status-neutral";
  if (value === "Cancelled" || value === "Rejected") return "status-cancelled";
  if (value === "Completed" || value === "Ended") return "status-completed";
  return "status-open";
}

export function activityStartDate(activity) {
  if (activity?.startsAt) {
    const parsed = new Date(activity.startsAt);
    if (!Number.isNaN(parsed.valueOf())) return parsed;
  }
  if (activity?.date) {
    const parsed = new Date(activity.date + "T" + (activity.time || "00:00"));
    if (!Number.isNaN(parsed.valueOf())) return parsed;
  }
  return null;
}

export function isPastActivity(activity) {
  const start = activityStartDate(activity);
  return Boolean(start && start.getTime() <= Date.now());
}

export function isUpcomingActivity(activity) {
  const status = String(activity?.status || "");
  return (status === "Open" || status === "Full") && !isPastActivity(activity);
}

export function effectiveActivityStatus(activity) {
  const status = String(activity?.status || "Open");
  if ((status === "Open" || status === "Full") && isPastActivity(activity)) {
    return "Ended";
  }
  return status;
}

export function capitalize(value) {
  const text = String(value || "").trim().toLowerCase();
  return text ? text[0].toUpperCase() + text.slice(1) : "";
}

export function getInitials(name) {
  return String(name || "")
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0].toUpperCase())
    .join("") || "SB";
}

export function csvCell(value) {
  let text = String(value == null ? "" : value);
  if (/^[=+\-@\t\r]/.test(text)) {
    text = "'" + text;
  }
  return '"' + text.replace(/"/g, '""') + '"';
}

export function downloadCSV(filename, headers, rows) {
  const lines = [headers.map(csvCell).join(",")];
  rows.forEach((row) => lines.push(row.map(csvCell).join(",")));
  const blob = new Blob(["\uFEFF" + lines.join("\r\n")], { type: "text/csv;charset=utf-8;" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  link.download = filename;
  link.click();
  setTimeout(() => URL.revokeObjectURL(url), 60000);
}

let toastTimer;
export function toastMessage(message) {
  const toast = document.querySelector("#toast");
  if (!toast) return;
  toast.textContent = message;
  toast.classList.add("show");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove("show"), 3000);
}
