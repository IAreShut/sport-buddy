import { state } from "../state.js";
import { dateLabel, dateOffset, downloadCSV, effectiveActivityStatus, escapeHTML, isUpcomingActivity, timeLabel, toastMessage } from "../utils.js";

function summarizeReports() {
  const counts = state.categories
    .map((s) => ({
      ...s,
      count: state.activities.filter((a) => a.sport === s.name).length,
      players: state.activities
        .filter((a) => a.sport === s.name)
        .reduce((sum, a) => sum + Number(a.players || 0), 0),
    }))
    .filter((s) => s.count > 0)
    .sort((a, b) => b.count - a.count);

  const places = Object.entries(
    state.activities.reduce((acc, a) => {
      acc[a.location] = (acc[a.location] || 0) + 1;
      return acc;
    }, {}),
  ).sort((a, b) => b[1] - a[1]);

  return { counts, places };
}

export function renderReportsPage() {
  const { counts, places } = summarizeReports();
  const max = Math.max(1, ...counts.map((s) => s.count));
  const totalPlayers = state.totalSignups;
  const bars = counts
    .map(
      (s) =>
        '<div class="report-bar-row"><span>' + escapeHTML(s.name) + '</span><div class="report-track"><i style="--bar-width:' +
        Math.round((s.count / max) * 100) +
        '%"></i></div><strong>' + s.count + "</strong></div>",
    )
    .join("");
  const ranks = places
    .slice(0, 5)
    .map(
      (p) =>
        '<div class="location-rank"><span>' +
        escapeHTML(p[0]) + "</span><strong>" + p[1] + " " + (p[1] === 1 ? "activity" : "activities") + "</strong></div>",
    )
    .join("");

  const isLive = state.mode === "live";
  const sourceLabel = isLive ? "live Supabase data" : "browser demo data";
  const recordLabel = isLive ? "Live records" : "Demo records";

  return (
    '<section class="view-heading"><div>' +
    '<h1>Reports</h1><p class="welcome-copy">Explore summaries from ' + sourceLabel + '.</p></div>' +
    '<div class="heading-actions">' +
    '<button class="secondary-button" data-action="export-csv" type="button">Export CSV</button>' +
    '<button class="primary-button" data-action="generate-report" type="button">Generate report</button>' +
    "</div></section>" +
    '<div class="ledger-strip">' +
    '<article class="ledger-cell"><div class="stat-top">Activities</div><div class="stat-value">' + state.activities.length + '</div><div class="stat-foot"><span>' + recordLabel + "</span></div></article>" +
    '<article class="ledger-cell"><div class="stat-top">Players joined</div><div class="stat-value">' + totalPlayers.toLocaleString("en-MY") + '</div><div class="stat-foot"><span>Active sign-ups</span></div></article>' +
    '<article class="ledger-cell"><div class="stat-top">Active members</div><div class="stat-value">' + state.users.filter((u) => !u.isSuspended).length + '</div><div class="stat-foot"><span>Not suspended</span></div></article>' +
    '<article class="ledger-cell"><div class="stat-top">Avg. players / activity</div><div class="stat-value">' + (state.activities.length ? (totalPlayers / state.activities.length).toFixed(1) : "0") + '</div><div class="stat-foot"><span>Average sign-ups</span></div></article>' +
    "</div>" +
    '<div class="report-grid">' +
    '<section class="panel report-panel"><div class="panel-heading"><div><h2>Activities by sport</h2><p class="panel-subtitle">Count of activities by category</p></div></div>' +
    '<div class="report-bars">' + (bars || '<p class="muted-note">No activity data to display.</p>') + "</div></section>" +
    '<section class="panel report-panel"><div class="panel-heading"><div><h2>Popular locations</h2><p class="panel-subtitle">Where activities are happening</p></div></div>' +
    '<div class="location-ranks">' + (ranks || '<p class="muted-note">No locations to display.</p>') + "</div></section>" +
    "</div>" +
    '<p class="report-disclaimer">' + (isLive ? "Live activity, profile, photo, and sign-up data loaded from Supabase." : "Demo mode data saved locally in this browser.") + "</p>"
  );
}

export function exportActivitiesCSV() {
  const sorted = state.activities.slice().sort((a, b) => (a.date + a.time).localeCompare(b.date + b.time));
  const headers = ["Activity Name", "Sport", "Date", "Time", "Location", "Joined Players", "Max Capacity", "Status"];
  const rows = sorted.map((item) => [
    item.name,
    item.sport,
    item.date,
    item.time,
    item.location,
    Number(item.players || 0),
    Number(item.maxPlayers || 0),
    effectiveActivityStatus(item),
  ]);
  const stamp = dateOffset(0);
  downloadCSV("sport-buddy-activities-" + stamp + ".csv", headers, rows);
  toastMessage("Exported " + rows.length + " activities to CSV.");
}

export function generateActivityReport() {
  const isLive = state.mode === "live";
  const today = dateOffset(0);
  const totalPlayers = state.totalSignups;
  const upcomingCount = state.activities.filter((item) => isUpcomingActivity(item)).length;
  const completedCount = state.activities.length - upcomingCount;
  const { counts: bySport, places: byLocation } = summarizeReports();
  const maxSportCount = Math.max(1, ...bySport.map((item) => item.count));

  const sportRows = bySport
    .map((item) => {
      const percent = state.activities.length ? Math.round((item.count / state.activities.length) * 100) : 0;
      const width = Math.round((item.count / maxSportCount) * 100);
      return (
        "<tr><td>" + escapeHTML(item.icon) + " " + escapeHTML(item.name) + "</td><td>" + item.count +
        "</td><td>" + item.players + "</td><td>" + percent + '%</td><td><div class="bar-track"><i style="width:' + width + '%"></i></div></td></tr>'
      );
    })
    .join("");
  const locationRows = byLocation
    .slice(0, 8)
    .map((item, index) => "<tr><td>" + (index + 1) + "</td><td>" + escapeHTML(item[0]) + "</td><td>" + item[1] + "</td></tr>")
    .join("");
  const activityRows = state.activities
    .slice()
    .sort((a, b) => (a.date + a.time).localeCompare(b.date + b.time))
    .map(
      (item) =>
        "<tr><td>" + escapeHTML(item.name) + "</td><td>" + escapeHTML(item.sport) + "</td><td>" +
        escapeHTML(dateLabel(item.date, { day: "numeric", month: "short", year: "numeric" })) + "</td><td>" +
        escapeHTML(timeLabel(item.time)) + "</td><td>" + escapeHTML(item.location) + "</td><td>" +
        Number(item.players || 0) + " / " + Number(item.maxPlayers || 0) + "</td><td>" + escapeHTML(effectiveActivityStatus(item)) + "</td></tr>",
    )
    .join("");

  const generatedAt = new Intl.DateTimeFormat("en-MY", { dateStyle: "long", timeStyle: "short" }).format(new Date());
  const html =
    '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Sport Buddy Activity Report</title><style>' +
    'body{margin:0;background:#fff8fb;color:#302a50;font:14px/1.5 Arial,sans-serif}.report{max-width:1100px;margin:32px auto;padding:0 28px 45px}.top{display:flex;justify-content:space-between;align-items:flex-start;border-bottom:2px solid #f1dbe8;padding-bottom:18px}.brand{color:#d94b8c;font-weight:800;font-size:13px;letter-spacing:1.5px}.top h1{margin:8px 0 4px;font-size:32px;letter-spacing:-1px}.meta{color:#77758e;font-size:11px}.print{border:0;border-radius:8px;background:#f36ca7;color:white;padding:10px 14px;font-weight:bold;cursor:pointer}.notice{margin:18px 0;padding:10px 13px;border-radius:8px;background:#edf8ff;color:#52647b;font-size:11px}.metrics{display:grid;grid-template-columns:repeat(4,1fr);gap:12px;margin:20px 0}.metric{padding:14px;border:1px solid #f1e7ee;border-radius:11px;background:#fff}.metric span{display:block;color:#77758e;font-size:10px}.metric strong{display:block;margin:4px 0;font-size:24px}.metric small{color:#9994a4;font-size:9px}section{margin-top:24px}h2{font-size:17px;margin:0 0 9px}p.sub{margin:-3px 0 12px;color:#77758e;font-size:10px}table{width:100%;border-collapse:collapse;background:white;font-size:10px}th,td{text-align:left;padding:8px 9px;border-bottom:1px solid #f1eaf0}th{background:#fff0f6;color:#77758e;font-size:8px;letter-spacing:.6px}td{color:#514d67}.bar-track{height:7px;min-width:80px;border-radius:99px;background:#f3eef3;overflow:hidden}.bar-track i{display:block;height:100%;border-radius:99px;background:#f36ca7}.foot{margin-top:24px;padding-top:10px;border-top:1px solid #f1e7ee;color:#9994a4;font-size:9px}.no-data{padding:14px;color:#77758e;font-size:11px}@media(max-width:700px){.report{padding:0 14px}.metrics{grid-template-columns:repeat(2,1fr)}.top{gap:10px}.top h1{font-size:25px}.print{font-size:10px}}@media print{@page{size:A4 landscape;margin:12mm}body{background:#fff;font-size:10px}.report{max-width:none;margin:0;padding:0}.print{display:none}.notice{background:#f4f8fb}.metrics{gap:8px}.metric{padding:9px}.metric strong{font-size:18px}section{break-inside:avoid}table{font-size:8px}th,td{padding:5px 6px}.activity-register{break-before:page}.foot{position:static}}' +
    '</style></head><body><main class="report"><header class="top"><div><div class="brand">SPORT BUDDY · ADMIN REPORT</div><h1>Sports Activity Report</h1><div class="meta">Generated ' + escapeHTML(generatedAt) + " · Reporting date " + escapeHTML(dateLabel(today, { day: "numeric", month: "long", year: "numeric" })) + '</div></div><button class="print" onclick="window.print()">Print / Save as PDF</button></header>' +
    '<div class="notice">' + (isLive ? "Generated from live Supabase activities, profiles, photos, and sign-ups." : "Generated from local browser demo records.") + "</div>" +
    '<div class="metrics"><div class="metric"><span>Total activities</span><strong>' + state.activities.length + "</strong><small>" + (isLive ? "Live Supabase records" : "Demo records") + '</small></div><div class="metric"><span>Players joined</span><strong>' + totalPlayers.toLocaleString("en-MY") + '</strong><small>Active sign-ups</small></div><div class="metric"><span>Upcoming</span><strong>' + upcomingCount + '</strong><small>From reporting date onward</small></div><div class="metric"><span>Average players</span><strong>' + (state.activities.length ? (totalPlayers / state.activities.length).toFixed(1) : "0") + "</strong><small>Per activity</small></div></div>" +
    '<section><h2>Activity summary by sport</h2><p class="sub">Activity count, player participation, and share of the current dataset.</p><table><thead><tr><th>SPORT</th><th>ACTIVITIES</th><th>PLAYERS JOINED</th><th>SHARE</th><th>VISUAL</th></tr></thead><tbody>' + (sportRows || '<tr><td class="no-data" colspan="5">No activity records found.</td></tr>') + "</tbody></table></section>" +
    '<section><h2>Most active locations</h2><p class="sub">Locations ranked by number of activities.</p><table><thead><tr><th>RANK</th><th>LOCATION</th><th>ACTIVITIES</th></tr></thead><tbody>' + (locationRows || '<tr><td class="no-data" colspan="3">No location records found.</td></tr>') + "</tbody></table></section>" +
    '<section class="activity-register"><h2>Activity register</h2><p class="sub">' + state.activities.length + " records · " + completedCount + " before reporting date and " + upcomingCount + ' upcoming.</p><table><thead><tr><th>ACTIVITY</th><th>SPORT</th><th>DATE</th><th>TIME</th><th>LOCATION</th><th>PLAYERS</th><th>STATUS</th></tr></thead><tbody>' + (activityRows || '<tr><td class="no-data" colspan="7">No activity records found.</td></tr>') + "</tbody></table></section>" +
    '<footer class="foot">Sport Buddy · Automatically generated admin report · ' + (isLive ? "Data loaded from Supabase." : "Demo data is for prototype preview only.") + '</footer></main><script>window.addEventListener("load",function(){setTimeout(function(){window.print()},350)});</script></body></html>';

  const reportWindow = window.open("", "_blank");
  if (!reportWindow) {
    const url = URL.createObjectURL(new Blob([html], { type: "text/html;charset=utf-8" }));
    const link = document.createElement("a");
    link.href = url;
    link.download = "sport-buddy-activity-report.html";
    link.click();
    setTimeout(() => URL.revokeObjectURL(url), 60000);
    toastMessage("Popup blocked. Downloaded a printable HTML report instead.");
    return;
  }
  reportWindow.document.open();
  reportWindow.document.write(html);
  reportWindow.document.close();
  toastMessage("Your activity report is ready to print or save as PDF.");
}
