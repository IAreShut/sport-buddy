import { state } from "../state.js";
import { escapeHTML } from "../utils.js";
import { pageHeading } from "./helpers.js";

export function renderSportsPage() {
  const cards = state.categories
    .map((s) => {
      const count = state.activities.filter((a) => a.sport === s.name).length;
      const countLabel = count + (count === 1 ? " activity" : " activities");
      return (
        '<article class="category-card ' + (s.active ? "" : "category-inactive") + '">' +
        '<div class="category-card-top">' +
        '<span class="category-icon">' + escapeHTML(s.icon) + "</span>" +
        '<span class="category-state ' + (s.active ? "state-active" : "state-inactive") + '">' + (s.active ? "Active" : "Archived") + "</span></div>" +
        "<h2>" + escapeHTML(s.name) + "</h2>" +
        "<p>" + escapeHTML(s.description || s.group) + "</p>" +
        '<div class="category-meta"><span>' + escapeHTML(s.group) + "</span><strong>" + escapeHTML(countLabel) + "</strong></div>" +
        '<div class="category-actions">' +
        '<button class="secondary-button" type="button" data-action="edit-sport" data-id="' + escapeHTML(s.id) + '">Edit</button>' +
        '<button class="secondary-button" type="button" data-action="toggle-sport" data-id="' + escapeHTML(s.id) + '">' + (s.active ? "Archive" : "Restore") + "</button>" +
        "</div></article>"
      );
    })
    .join("");

  const sourceNote = state.errors.categories
    ? '<p class="data-note data-note-error">Could not load sports categories: ' + escapeHTML(state.errors.categories) + "</p>"
    : state.mode === "live"
      ? '<p class="data-note">Live sports categories synced with Supabase and the Flutter mobile app.</p>'
      : '<p class="data-note">Demo mode categories stored in this browser.</p>';

  return (
    pageHeading("Sports categories", "Manage sports available across the mobile app and admin panel.", "Add category", "create-sport") +
    sourceNote +
    '<div class="ledger-strip ledger-strip-3">' +
    '<div class="ledger-cell"><div class="stat-top">Total categories</div><div class="stat-value">' + state.categories.length + '</div></div>' +
    '<div class="ledger-cell"><div class="stat-top">Active</div><div class="stat-value">' + state.categories.filter((s) => s.active).length + '</div></div>' +
    '<div class="ledger-cell"><div class="stat-top">Data source</div><div class="stat-value">' + (state.mode === "live" ? "Live" : "Demo") + '</div></div>' +
    "</div>" +
    '<section class="category-grid">' +
    (cards || '<article class="panel empty-panel">No sports categories found.</article>') +
    "</section>"
  );
}
