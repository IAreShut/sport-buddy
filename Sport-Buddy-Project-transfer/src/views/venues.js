import { state } from "../state.js";
import { getSportDefaults } from "../demo-data.js";
import { escapeHTML } from "../utils.js";
import { pageHeading } from "./helpers.js";

export function renderVenuesPage() {
  const sportOpts = ["All sports"].concat(Array.from(new Set(state.categories.map((s) => s.name))));
  const total = state.venues.length;
  const pinned = state.venues.filter((v) => v.latitude != null && v.longitude != null && v.active).length;
  const missing = state.venues.filter((v) => (v.latitude == null || v.longitude == null) && v.active).length;

  const sourceNote = state.errors.venues
    ? '<p class="data-note data-note-error">Could not load venues: ' + escapeHTML(state.errors.venues) + "</p>"
    : state.mode === "live"
      ? '<p class="data-note">Live courts synced with Supabase. Add exact coordinates so courts appear on the mobile Map tab.</p>'
      : '<p class="data-note">Demo mode venues stored locally in this browser.</p>';

  return (
    pageHeading("Venues", "Manage courts, parks, and map coordinates shared with the mobile app.", "Add venue", "create-venue") +
    sourceNote +
    '<div class="ledger-strip ledger-strip-3">' +
    '<div class="ledger-cell"><div class="stat-top">Total venues</div><div class="stat-value">' + total + '</div></div>' +
    '<div class="ledger-cell"><div class="stat-top">Pinned on map</div><div class="stat-value">' + pinned + '</div></div>' +
    '<div class="ledger-cell' + (missing > 0 ? " ledger-cell-accent" : "") + '"><div class="stat-top">Missing coords</div><div class="stat-value">' + missing + '</div></div>' +
    "</div>" +
    '<section class="panel full-panel"><div class="screen-toolbar">' +
    '<label class="search-box"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg><input id="venue-search" type="search" placeholder="Search venue or area..." aria-label="Search venues"></label>' +
    '<div class="toolbar-filters">' +
    '<select id="venue-sport-filter" class="select-filter" aria-label="Filter venues by sport">' +
    sportOpts.map((s) => '<option value="' + (s === "All sports" ? "All" : escapeHTML(s)) + '">' + escapeHTML(s) + "</option>").join("") +
    "</select>" +
    '<select id="venue-status-filter" class="select-filter" aria-label="Filter venues by status">' +
    '<option value="All">All venues</option><option value="Pinned">Pinned</option><option value="Missing">Missing coords</option><option value="Archived">Archived</option>' +
    "</select></div></div>" +
    '<div class="table-scroll"><table class="activity-table management-table venue-table">' +
    "<thead><tr><th>Venue</th><th>Sport</th><th>Region</th><th>Coordinates</th><th>Status</th><th>Actions</th></tr></thead>" +
    '<tbody id="venue-rows"></tbody></table>' +
    '<div class="empty-state" id="venue-empty" hidden>No venues match your filters.</div></div>' +
    '<div class="table-footer"><span><strong id="venue-count">0</strong> venues</span><span>' +
    (state.mode === "live" ? "Stored in Supabase public.venues" : "Stored in browser demo") +
    "</span></div></section>"
  );
}

export function updateVenuesPage() {
  const field = document.querySelector("#venue-search");
  if (!field) return;
  const q = field.value.trim().toLowerCase();
  const sport = document.querySelector("#venue-sport-filter").value;
  const filter = document.querySelector("#venue-status-filter").value;

  const list = state.venues
    .filter((v) => {
      const matchesQ = (v.name + " " + v.area + " " + v.sport + " " + v.region).toLowerCase().includes(q);
      const matchesSport = sport === "All" || v.sport === sport;
      const hasCoords = v.latitude != null && v.longitude != null;
      const matchesFilter =
        filter === "All" ||
        (filter === "Pinned" && v.active && hasCoords) ||
        (filter === "Missing" && v.active && !hasCoords) ||
        (filter === "Archived" && !v.active);
      return matchesQ && matchesSport && matchesFilter;
    })
    .sort((a, b) => (a.sport + a.name).localeCompare(b.sport + b.name));

  document.querySelector("#venue-rows").innerHTML = list
    .map((v) => {
      const icon = getSportDefaults(v.sport).icon;
      const hasCoords = v.latitude != null && v.longitude != null;
      const coordsHTML = hasCoords
        ? '<span class="players-copy">' + Number(v.latitude).toFixed(4) + ", " + Number(v.longitude).toFixed(4) + "</span>"
        : '<span class="status status-almost">Missing</span>';
      return (
        "<tr><td><div class=\"activity-name\">" +
        '<span class="activity-emoji">' + escapeHTML(icon) + "</span>" +
        '<span class="activity-copy"><strong>' + escapeHTML(v.name) + "</strong><small>" + escapeHTML(v.area || "No area listed") + "</small></span></div></td>" +
        "<td>" + escapeHTML(v.sport) + "</td>" +
        "<td>" + escapeHTML(v.region || "Klang Valley") + "</td>" +
        "<td>" + coordsHTML + "</td>" +
        '<td><span class="status ' + (v.active ? "status-open" : "status-neutral") + '">' + (v.active ? "Active" : "Archived") + "</span></td>" +
        '<td><div class="row-actions">' +
        '<button class="table-action" type="button" data-action="edit-venue" data-id="' + escapeHTML(v.id) + '">Edit</button>' +
        '<button class="table-action' + (v.active ? " danger-action" : "") + '" type="button" data-action="toggle-venue" data-id="' + escapeHTML(v.id) + '">' + (v.active ? "Archive" : "Restore") + "</button>" +
        "</div></td></tr>"
      );
    })
    .join("");

  document.querySelector("#venue-count").textContent = list.length;
  const emptyEl = document.querySelector("#venue-empty");
  emptyEl.hidden = list.length > 0;
  emptyEl.textContent = state.errors.venues
    ? "Venues could not be loaded. Run supabase/venues_seed.sql in Supabase SQL Editor."
    : "No venues match these filters.";
  document.querySelector(".venue-table").hidden = list.length === 0;
}
