import { state } from "../state.js";
import { capitalize, dateLabel, escapeHTML } from "../utils.js";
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
  const pending = state.photos.filter((p) => p.status === "pending").length;
  const approved = state.photos.filter((p) => p.status === "approved").length;
  const rejected = state.photos.filter((p) => p.status === "rejected").length;
  const list = state.photos.filter((p) => state.photoTab === "all" || p.status === state.photoTab);

  const sourceNote = state.errors.photos
    ? '<p class="data-note data-note-error">Could not load photo submissions: ' + escapeHTML(state.errors.photos) + "</p>"
    : state.mode === "live"
      ? '<p class="data-note">Live submissions from Supabase Storage (private bucket signed URLs, 1-hour expiry).</p>'
      : '<p class="data-note">Demo mode photos stored in this browser.</p>';

  const cards = list
    .map((p) => {
      const pill = p.status === "pending" ? "photo-pending" : p.status === "approved" ? "photo-approved" : "photo-rejected";
      let buttons = "";
      if (p.status === "pending") {
        buttons =
          '<div class="photo-actions">' +
          '<button class="secondary-button" type="button" data-action="reject-photo" data-id="' + escapeHTML(p.id) + '">Reject</button>' +
          '<button class="primary-button" type="button" data-action="approve-photo" data-id="' + escapeHTML(p.id) + '">Approve</button>' +
          "</div>";
      } else if (p.status === "approved") {
        buttons =
          '<div class="photo-actions">' +
          '<button class="secondary-button" type="button" data-action="reject-photo" data-id="' + escapeHTML(p.id) + '">Move to rejected</button>' +
          "</div>";
      } else {
        buttons =
          '<div class="photo-actions">' +
          '<button class="primary-button" type="button" data-action="approve-photo" data-id="' + escapeHTML(p.id) + '">Approve</button>' +
          "</div>";
      }

      return (
        '<article class="photo-card">' +
        renderPhotoMedia(p) +
        '<div class="photo-card-content">' +
        '<div class="photo-card-heading"><strong>' + escapeHTML(p.activity) + '</strong><span class="photo-status ' + pill + '">' + escapeHTML(capitalize(p.status)) + "</span></div>" +
        (p.caption ? '<p class="photo-caption">' + escapeHTML(p.caption) + "</p>" : "") +
        "<p>Uploaded by " + escapeHTML(p.user) + "</p>" +
        "<small>" + escapeHTML(p.date ? dateLabel(p.date, { day: "numeric", month: "short", year: "numeric" }) : "Recent") + "</small>" +
        buttons +
        "</div></article>"
      );
    })
    .join("");

  return (
    pageHeading("Photo review", "Moderate community activity photos before they appear in the public feed.") +
    sourceNote +
    '<div class="ledger-strip ledger-strip-3">' +
    '<div class="ledger-cell' + (pending > 0 ? " ledger-cell-accent" : "") + '"><div class="stat-top">Waiting for review</div><div class="stat-value">' + pending + '</div></div>' +
    '<div class="ledger-cell"><div class="stat-top">Approved</div><div class="stat-value">' + approved + '</div></div>' +
    '<div class="ledger-cell"><div class="stat-top">Rejected</div><div class="stat-value">' + rejected + '</div></div>' +
    "</div>" +
    '<div class="filter-tabs">' +
    '<button type="button" data-photo-filter="pending" class="' + (state.photoTab === "pending" ? "selected" : "") + '">Pending <span>' + pending + "</span></button>" +
    '<button type="button" data-photo-filter="approved" class="' + (state.photoTab === "approved" ? "selected" : "") + '">Approved</button>' +
    '<button type="button" data-photo-filter="rejected" class="' + (state.photoTab === "rejected" ? "selected" : "") + '">Rejected</button>' +
    '<button type="button" data-photo-filter="all" class="' + (state.photoTab === "all" ? "selected" : "") + '">All photos</button>' +
    "</div>" +
    '<section class="photo-grid">' +
    (cards || '<div class="panel empty-panel">' + (state.errors.photos ? "Photo submissions could not be loaded." : "No photos in this section.") + "</div>") +
    "</section>"
  );
}
