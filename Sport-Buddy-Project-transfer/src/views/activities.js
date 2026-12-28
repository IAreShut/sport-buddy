import { state } from "../state.js";
import { SPORT_ICON_CLASSES, getSportDefaults } from "../demo-data.js";
import { dateLabel, effectiveActivityStatus, escapeHTML, statusClass, timeLabel } from "../utils.js";
import { pageHeading } from "./helpers.js";

export function activityRowHTML(a, compact) {
  const icon = getSportDefaults(a.sport).icon;
  const iconCls = SPORT_ICON_CLASSES[a.sport] || "";
  const approvalButtons =
    a.status === "Pending"
      ? '<button class="table-action" type="button" data-action="approve-activity" data-id="' + escapeHTML(a.id) + '">Approve</button>' +
        '<button class="table-action danger-action" type="button" data-action="reject-activity" data-id="' + escapeHTML(a.id) + '">Reject</button>'
      : "";
  const actions = compact
    ? '<div class="row-actions">' +
      approvalButtons +
      '<button class="row-menu" type="button" data-action="edit-activity" data-id="' + escapeHTML(a.id) + '" aria-label="Edit ' + escapeHTML(a.name) + '"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="5" cy="12" r="1.6" fill="currentColor" stroke="none"/><circle cx="12" cy="12" r="1.6" fill="currentColor" stroke="none"/><circle cx="19" cy="12" r="1.6" fill="currentColor" stroke="none"/></svg></button>' +
      "</div>"
    : '<div class="row-actions">' +
      approvalButtons +
      '<button class="table-action" type="button" data-action="edit-activity" data-id="' + escapeHTML(a.id) + '">Edit</button>' +
      '<button class="table-action danger-action" type="button" data-action="delete-activity" data-id="' + escapeHTML(a.id) + '">Remove</button>' +
      "</div>";
  const displayStatus = effectiveActivityStatus(a);
  return (
    '<tr><td><div class="activity-name">' +
    '<span class="activity-emoji ' + iconCls + '">' + escapeHTML(icon) + "</span>" +
    '<span class="activity-copy"><strong>' + escapeHTML(a.name) + "</strong><small>" + escapeHTML(a.sport) + "</small></span></div></td>" +
    '<td><span class="date-copy"><strong>' + escapeHTML(dateLabel(a.date)) + "</strong><small>" + escapeHTML(timeLabel(a.time)) + "</small></span></td>" +
    '<td><span class="location-copy"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 1 1 16 0Z"/><circle cx="12" cy="10" r="2.5"/></svg>' + escapeHTML(a.location) + "</span></td>" +
    '<td><span class="players-copy">' + Number(a.players || 0) + " <span>/ " + Number(a.maxPlayers || 0) + " max</span></span></td>" +
    '<td><span class="status ' + statusClass(displayStatus) + '">' + escapeHTML(displayStatus) + "</span></td>" +
    "<td>" + actions + "</td></tr>"
  );
}

export function renderActivitiesPage() {
  const opts = ["All sports"].concat(Array.from(new Set(state.categories.map((s) => s.name))));
  const pendingCount = state.activities.filter((a) => a.status === "Pending").length;
  const sourceNote = state.errors.activities
    ? '<p class="data-note data-note-error">Could not load activities: ' + escapeHTML(state.errors.activities) + "</p>"
    : state.errors.signups
      ? '<p class="data-note data-note-error">Activities loaded, but sign-up counts failed: ' + escapeHTML(state.errors.signups) + "</p>"
      : state.mode === "live"
        ? '<p class="data-note">Live activities from Supabase. Approve or reject member-hosted games before players can join.</p>'
        : '<p class="data-note">Demo mode data saved locally in this browser. Approve or reject Pending hosted games here.</p>';

  return (
    pageHeading("Activities", "Approve hosted games and manage community sports activities.", "Create activity", "create-activity") +
    sourceNote +
    '<div class="mini-stat-row">' +
    '<div class="mini-stat"><span>Pending approval</span><strong>' + pendingCount + "</strong></div>" +
    '<div class="mini-stat"><span>Open games</span><strong>' + state.activities.filter((a) => a.status === "Open").length + "</strong></div>" +
    '<div class="mini-stat"><span>Rejected</span><strong>' + state.activities.filter((a) => a.status === "Rejected").length + "</strong></div>" +
    "</div>" +
    '<section class="panel full-panel"><div class="screen-toolbar">' +
    '<label class="search-box"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg><input id="screen-activity-search" type="search" placeholder="Search name or location..." aria-label="Search activities"></label>' +
    '<div class="toolbar-filters">' +
    '<select id="sport-filter" class="select-filter" aria-label="Filter by sport">' +
    opts.map((s) => '<option value="' + (s === "All sports" ? "All" : escapeHTML(s)) + '">' + escapeHTML(s) + "</option>").join("") +
    "</select>" +
    '<select id="status-filter" class="select-filter" aria-label="Filter by status">' +
    '<option value="All">All statuses</option><option>Pending</option><option>Open</option><option>Full</option><option>Rejected</option><option>Draft</option><option>Ended</option><option>Cancelled</option><option>Completed</option>' +
    "</select></div></div>" +
    '<div class="table-scroll"><table class="activity-table management-table">' +
    "<thead><tr><th>ACTIVITY</th><th>DATE &amp; TIME</th><th>LOCATION</th><th>PLAYERS</th><th>STATUS</th><th>ACTIONS</th></tr></thead>" +
    '<tbody id="management-activity-rows"></tbody></table>' +
    '<div class="empty-state" id="activity-empty" hidden>No activities yet.</div></div>' +
    '<div class="table-footer"><span><strong id="management-count">0</strong> activities</span><span>' +
    (state.mode === "live" ? "Stored in Supabase" : "Stored in browser demo") +
    "</span></div></section>"
  );
}

export function updateActivityPage() {
  const field = document.querySelector("#screen-activity-search");
  if (!field) return;
  const q = field.value.trim().toLowerCase();
  const sport = document.querySelector("#sport-filter").value;
  const status = document.querySelector("#status-filter").value;
  const list = state.activities
    .filter(
      (a) =>
        (a.name + " " + a.sport + " " + a.location).toLowerCase().includes(q) &&
        (sport === "All" || a.sport === sport) &&
        (status === "All" || effectiveActivityStatus(a) === status || a.status === status),
    )
    .sort((a, b) => {
      const aPending = a.status === "Pending" ? 0 : 1;
      const bPending = b.status === "Pending" ? 0 : 1;
      if (aPending !== bPending) return aPending - bPending;
      return (a.date + a.time).localeCompare(b.date + b.time);
    });

  document.querySelector("#management-activity-rows").innerHTML = list.map((a) => activityRowHTML(a, false)).join("");
  document.querySelector("#management-count").textContent = list.length;
  const emptyEl = document.querySelector("#activity-empty");
  emptyEl.hidden = list.length > 0;
  emptyEl.textContent = state.errors.activities
    ? "Activities could not be loaded. Check the message above."
    : state.activities.length
      ? "No activities match these filters."
      : "No activities yet. Use Create activity to add the first one.";
  document.querySelector(".management-table").hidden = list.length === 0;
}
