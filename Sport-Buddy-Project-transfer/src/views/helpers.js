import { escapeHTML } from "../utils.js";

export function pageHeading(title, subtitle, button, action) {
  return (
    '<section class="view-heading"><div>' +
    '<p class="eyebrow"><span class="eyebrow-star">✦</span> SPORT BUDDY ADMIN</p>' +
    "<h1>" + escapeHTML(title) + "</h1>" +
    '<p class="welcome-copy">' + escapeHTML(subtitle) + "</p></div>" +
    (button
      ? '<button class="primary-button" data-action="' + escapeHTML(action) + '" type="button"><span>＋</span> ' + escapeHTML(button) + "</button>"
      : "") +
    "</section>"
  );
}
