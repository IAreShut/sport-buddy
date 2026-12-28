import { state } from "../state.js";
import { getSportDefaults } from "../demo-data.js";
import { effectiveActivityStatus, escapeHTML, isUpcomingActivity } from "../utils.js";
import { activityRowHTML } from "./activities.js";

function upcomingActivities() {
  return state.activities
    .filter((a) => isUpcomingActivity(a))
    .sort((a, b) => (a.date + a.time).localeCompare(b.date + b.time));
}

function popularSportsHTML() {
  const active = state.categories.filter((s) => s.active);
  const list = active
    .map((s) => ({
      ...s,
      count: state.activities.filter((a) => a.sport === s.name).length,
    }))
    .sort((a, b) => b.count - a.count)
    .slice(0, 3);
  if (!list.length) {
    return '<p class="muted-note">No active sports categories found.</p>';
  }
  const max = Math.max(1, ...list.map((s) => s.count));
  const colors = ["#fd66c3", "#10c0de", "#8f6fd4"];
  return list
    .map((s, i) => {
      const pct = s.count ? Math.max(12, Math.round((s.count / max) * 100)) : 4;
      const label = s.count === 1 ? "1 activity" : s.count + " activities";
      return (
        '<div class="sport-row">' +
        '<span class="sport-emoji">' + escapeHTML(s.icon || getSportDefaults(s.name).icon) + "</span>" +
        '<div class="sport-info"><div><strong>' + escapeHTML(s.name) + "</strong><span>" + escapeHTML(label) + "</span></div>" +
        '<div class="progress-track"><i style="--progress:' + pct + "%;--progress-color:" + colors[i] + '"></i></div></div>' +
        '<span class="sport-rank">#' + (i + 1) + "</span></div>"
      );
    })
    .join("");
}

function renderWeekdayBars() {
  const barsContainer = document.querySelector(".chart-bars");
  if (!barsContainer) return;
  const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  const totals = [0, 0, 0, 0, 0, 0, 0];
  state.activities.forEach((a) => {
    if (!a.date) return;
    const d = new Date(a.date + "T12:00:00");
    if (Number.isNaN(d.valueOf())) return;
    const idx = (d.getDay() + 6) % 7;
    totals[idx] += Number(a.players || 0);
  });
  const max = Math.max(1, ...totals);
  const peakIdx = totals.indexOf(Math.max(...totals));
  barsContainer.innerHTML = days
    .map((label, i) => {
      const pct = totals[i] > 0 ? Math.max(14, Math.round((totals[i] / max) * 94)) : 4;
      const cls = i === peakIdx && totals[i] > 0 ? "bar bar-highlight" : "bar";
      return (
        '<div class="chart-column" title="' + escapeHTML(label + ": " + totals[i] + " players") + '">' +
        '<span class="' + cls + '" style="--bar:' + pct + '%"></span><small>' + label + "</small></div>"
      );
    })
    .join("");
}

function setStatFoot(id, badge, note) {
  const el = document.querySelector(id);
  if (!el) return;
  const foot = el.closest(".stat-card")?.querySelector(".stat-foot");
  if (foot) {
    foot.innerHTML = '<span class="trend-up">' + escapeHTML(badge) + "</span><span>" + escapeHTML(note) + "</span>";
  }
}

export function updateDashboard() {
  const rowsEl = document.querySelector("#activity-rows");
  const searchEl = document.querySelector("#activity-search");
  if (!rowsEl || !searchEl) return;

  const isLive = state.mode === "live";
  const allUpcoming = upcomingActivities();
  const upcomingRows = allUpcoming.slice(0, 6);
  const q = searchEl.value.trim().toLowerCase();
  const visible = upcomingRows.filter(
    (a) =>
      (a.name + " " + a.sport + " " + a.location).toLowerCase().includes(q) &&
      (state.dashboardStatus === "All" || effectiveActivityStatus(a) === state.dashboardStatus),
  );

  rowsEl.innerHTML = visible.map((a) => activityRowHTML(a, true)).join("");
  document.querySelector("#activity-count").textContent = allUpcoming.length;
  document.querySelector("#showing-count").textContent = visible.length;
  document.querySelector("#total-in-table").textContent = upcomingRows.length;
  document.querySelector("#total-activities").textContent = state.activities.length;
  document.querySelector("#active-players").textContent = state.users.filter((u) => !u.isSuspended).length;
  document.querySelector("#player-signups").textContent = state.totalSignups;

  const pendingActivities = state.activities.filter((a) => a.status === "Pending").length;
  const pendingCard = document.querySelector("#photos-count")?.closest(".ledger-cell");
  if (pendingCard) pendingCard.classList.toggle("ledger-cell-accent", pendingActivities > 0);
  document.querySelector("#photos-count").textContent = String(pendingActivities).padStart(2, "0");
  document.querySelector("#nav-activity-count").textContent = state.activities.length;
  document.querySelector("#nav-photo-dot").hidden = true;
  const notificationDot = document.querySelector("#notification-dot");
  if (notificationDot) notificationDot.hidden = pendingActivities === 0;
  document.querySelector("#chart-total").textContent = state.totalSignups.toLocaleString("en-MY");
  document.querySelector("#popular-sports").innerHTML = popularSportsHTML();
  renderWeekdayBars();

  const emptyEl = document.querySelector("#empty-state");
  emptyEl.hidden = visible.length > 0;
  emptyEl.textContent = state.errors.activities
    ? "Could not load activities: " + state.errors.activities
    : allUpcoming.length
      ? "No upcoming activities match your filter."
      : "No upcoming activities scheduled yet.";
  rowsEl.closest("table").hidden = visible.length === 0;

  setStatFoot("#total-activities", isLive ? "Live" : "Demo", isLive ? "Supabase activities" : "local preview");
  setStatFoot("#active-players", isLive ? (state.errors.users ? "Error" : "Live") : "Demo", isLive ? "active profiles" : "sample accounts");
  setStatFoot("#player-signups", isLive ? (state.errors.signups ? "Error" : "Live") : "Demo", isLive ? "joined sign-ups" : "sample sign-ups");
  setStatFoot("#photos-count", isLive ? (state.errors.activities ? "Error" : "Live") : "Demo", pendingActivities ? "needs approval" : "all caught up");

  const legendEl = document.querySelector(".chart-legend span:last-child");
  if (legendEl) legendEl.textContent = isLive ? "Live Supabase sign-ups by day" : "Demo mode data";
  const badgeEl = document.querySelector(".chart-summary .trend-up");
  if (badgeEl) badgeEl.textContent = isLive ? "Live" : "Demo";
}
