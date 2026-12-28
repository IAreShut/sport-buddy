import { state } from "../state.js";
import { dateLabel, escapeHTML, getInitials } from "../utils.js";
import { pageHeading } from "./helpers.js";

export function renderUsersPage() {
  const sourceNote = state.errors.users
    ? '<p class="data-note data-note-error">Could not load users: ' + escapeHTML(state.errors.users) + "</p>"
    : state.mode === "live"
      ? '<p class="data-note">Live member profiles from Supabase. Suspend or restore access anytime.</p>'
      : '<p class="data-note">Demo mode accounts stored in this browser.</p>';

  return (
    pageHeading("Users", "Review community member accounts and manage suspension status.") +
    sourceNote +
    '<div class="ledger-strip ledger-strip-3">' +
    '<div class="ledger-cell"><div class="stat-top">Total accounts</div><div class="stat-value">' + state.users.length + '</div></div>' +
    '<div class="ledger-cell"><div class="stat-top">Active</div><div class="stat-value">' + state.users.filter((u) => !u.isSuspended).length + '</div></div>' +
    '<div class="ledger-cell"><div class="stat-top">Suspended</div><div class="stat-value">' + state.users.filter((u) => u.isSuspended).length + '</div></div>' +
    "</div>" +
    '<section class="panel full-panel"><div class="screen-toolbar">' +
    '<label class="search-box"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg><input id="user-search" type="search" placeholder="Search name, email, or location..." aria-label="Search users"></label>' +
    '<div class="toolbar-filters"><select id="user-status-filter" class="select-filter" aria-label="Filter users by status">' +
    '<option value="All">All statuses</option><option value="Active">Active</option><option value="Suspended">Suspended</option>' +
    "</select></div></div>" +
    '<div class="table-scroll"><table class="activity-table management-table user-table">' +
    "<thead><tr><th>PLAYER</th><th>SKILL LEVEL</th><th>LOCATION</th><th>ROLE</th><th>UPDATED</th><th>STATUS</th><th>ACTIONS</th></tr></thead>" +
    '<tbody id="user-rows"></tbody></table>' +
    '<div class="empty-state" id="user-empty" hidden>No users match your search.</div></div>' +
    '<div class="table-footer"><span><strong id="user-count">0</strong> accounts</span><span>' +
    (state.mode === "live" ? "Managed via Supabase profiles" : "Demo browser data") +
    "</span></div></section>"
  );
}

export function updateUsersPage() {
  const field = document.querySelector("#user-search");
  if (!field) return;
  const q = field.value.trim().toLowerCase();
  const statusFilter = document.querySelector("#user-status-filter")?.value || "All";
  const list = state.users.filter((u) => {
    const matchesQuery = (u.name + " " + u.email + " " + u.location + " " + u.skillLevel).toLowerCase().includes(q);
    const matchesStatus = statusFilter === "All" || u.status === statusFilter;
    return matchesQuery && matchesStatus;
  });

  document.querySelector("#user-rows").innerHTML = list
    .map((u) => {
      const isSelf = state.currentAdminUserId && u.id === state.currentAdminUserId;
      const actionButton = isSelf
        ? '<span class="data-note">Current admin</span>'
        : '<button class="table-action ' + (u.isSuspended ? "" : "danger-action") + '" type="button" data-action="toggle-user" data-id="' + escapeHTML(u.id) + '">' +
          (u.isSuspended ? "Restore" : "Suspend") +
          "</button>";
      return (
        '<tr><td><div class="player-cell"><span class="avatar player-avatar">' + escapeHTML(getInitials(u.name)) + "</span>" +
        '<span class="activity-copy"><strong>' + escapeHTML(u.name) + "</strong><small>" + escapeHTML(u.email || "No email") + "</small></span></div></td>" +
        "<td>" + escapeHTML(u.skillLevel) + "</td>" +
        "<td>" + escapeHTML(u.location) + "</td>" +
        '<td><span class="role-pill">' + escapeHTML(u.role) + "</span></td>" +
        "<td>" + escapeHTML(u.updatedAt ? dateLabel(u.updatedAt, { day: "numeric", month: "short", year: "numeric" }) : "N/A") + "</td>" +
        '<td><span class="status ' + (u.isSuspended ? "status-full" : "status-open") + '">' + escapeHTML(u.status) + "</span></td>" +
        "<td>" + actionButton + "</td></tr>"
      );
    })
    .join("");

  document.querySelector("#user-count").textContent = list.length;
  const emptyEl = document.querySelector("#user-empty");
  emptyEl.hidden = list.length > 0;
  emptyEl.textContent = state.errors.users
    ? "Could not load users: " + state.errors.users
    : "No users match your search.";
  document.querySelector(".user-table").hidden = list.length === 0;
}
