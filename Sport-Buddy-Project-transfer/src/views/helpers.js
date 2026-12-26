import { escapeHTML } from "../utils.js";

export function pageHeading(title, subtitle, button, action) {
  return (
    '<section class="view-heading"><div>' +
    "<h1>" + escapeHTML(title) + "</h1>" +
    '<p class="welcome-copy">' + escapeHTML(subtitle) + "</p></div>" +
    (button
      ? '<button class="primary-button" data-action="' + escapeHTML(action) + '" type="button"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg> ' + escapeHTML(button) + "</button>"
      : "") +
    "</section>"
  );
}
