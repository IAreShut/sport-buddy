import { state } from "../state.js";
import { dateLabel, escapeHTML } from "../utils.js";
import { pageHeading } from "./helpers.js";

function renderPhotoMedia(p) {
  if (p.signedUrl) {
    return (
      '<div class="photo-art photo-art-image ' + p.tone + '">' +
      '<img src="' + escapeHTML(p.signedUrl) + '" alt="' + escapeHTML(p.caption || p.activity) + '" loading="lazy" />' +
      "<small>" + escapeHTML(p.sport) + "</small></div>"
    );
  }
  return (
    '<div class="photo-art ' + p.tone + '">' +
    "<span>" + (p.icon ? escapeHTML(p.icon) : '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="2"/><circle cx="8.5" cy="10" r="1.5"/><path d="m21 16-5-5-6 6-2-2-5 5"/></svg>') + "</span>" +
    "<small>" + escapeHTML(p.sport) + "</small></div>"
  );
}

export function renderPhotosPage() {
  const list = state.photos.filter((p) => p.status === "approved" || !p.status);
  const sourceNote = state.errors.photos
    ? '<p class="data-note data-note-error">Could not load photo feed: ' + escapeHTML(state.errors.photos) + "</p>"
    : state.mode === "live"
      ? '<p class="data-note">Live community photos published directly from the app. Remove inappropriate photos if needed.</p>'
      : '<p class="data-note">Demo mode photos published locally in this browser.</p>';

  const cards = list
    .map(
      (p) =>
        '<article class="photo-card">' +
        renderPhotoMedia(p) +
        '<div class="photo-card-content">' +
        '<div class="photo-card-heading"><strong>' + escapeHTML(p.activity) + '</strong><span class="photo-status photo-approved">Published</span></div>' +
        (p.caption ? '<p class="photo-caption">' + escapeHTML(p.caption) + "</p>" : "") +
        "<p>Uploaded by " + escapeHTML(p.user) + "</p>" +
        "<small>" + escapeHTML(p.date ? dateLabel(p.date, { day: "numeric", month: "short", year: "numeric" }) : "Recent") + "</small>" +
        '<div class="photo-actions">' +
        '<button class="secondary-button danger-action" type="button" data-action="delete-photo" data-id="' + escapeHTML(p.id) + '">Remove photo</button>' +
        "</div></div></article>",
    )
    .join("");

  return (
    pageHeading("Photo feed", "Community photos publish directly. Remove inappropriate photos if needed.") +
    sourceNote +
    '<div class="mini-stat-row">' +
    '<div class="mini-stat"><span>Published photos</span><strong>' + list.length + "</strong></div>" +
    "</div>" +
    '<section class="photo-grid">' +
    (cards || '<div class="panel empty-panel">' + (state.errors.photos ? "Photo feed could not be loaded." : "No published photos yet.") + "</div>") +
    "</section>"
  );
}
