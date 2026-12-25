import { isSupabaseConfigured, supabase } from "./supabase-client.js";

const STORAGE = {
  activities: "sport-buddy-admin-demo-activities",
  sports: "sport-buddy-admin-demo-sports",
  users: "sport-buddy-admin-demo-users",
  photos: "sport-buddy-admin-demo-photos",
};

const sportsSeed = [
  { id: "pickleball", name: "Pickleball", icon: "🏓", group: "Racquet sports", description: "Casual games and coaching.", active: true },
  { id: "padel", name: "Padel", icon: "🎾", group: "Racquet sports", description: "Social padel matches.", active: true },
  { id: "tennis", name: "Tennis", icon: "🎾", group: "Racquet sports", description: "Singles, doubles, and practice.", active: true },
  { id: "badminton", name: "Badminton", icon: "🏸", group: "Racquet sports", description: "Fast rallies and friendly doubles.", active: true },
  { id: "futsal", name: "Futsal", icon: "⚽", group: "Team sports", description: "Small-sided football games.", active: true },
  { id: "running", name: "Running", icon: "🏃", group: "Fitness", description: "Group runs for every pace.", active: true },
];
const allowedSports = sportsSeed.map(function (sport) { return sport.name; });
const patterns = [
  ["Social doubles game", "Pickleball", "Shah Alam", "20:00"], ["Beginner padel match", "Padel", "Bangi", "17:30"],
  ["Tennis doubles social", "Tennis", "Petaling Jaya", "19:00"], ["Doubles social game", "Badminton", "Seri Kembangan", "20:30"],
  ["5-a-side friendly", "Futsal", "Kajang", "21:00"], ["Tennis practice rally", "Tennis", "Cheras", "18:30"],
  ["Padel after-work match", "Padel", "Putrajaya", "19:15"], ["Intermediate badminton night", "Badminton", "Subang Jaya", "20:45"],
  ["Pickleball community play", "Pickleball", "Kuala Lumpur", "09:00"], ["Friday futsal session", "Futsal", "Shah Alam", "20:00"],
  ["Easy evening group run", "Running", "Putrajaya", "18:15"],
];
const names = ["Aina Rahman", "Daniel Lim", "Sofia Tan", "Amir Hakim", "Priya Nair", "Jason Wong", "Nadia Ismail", "Adam Lee", "Mei Chen", "Farah Aziz", "Irfan Musa", "Chloe Ng", "Haziq Omar", "Sara Yusof", "Ryan Teoh", "Alya Zain", "Faris Noor", "Emily Goh", "Arif Salleh", "Mira Low", "Hakim Rosli", "Jia Wen", "Luqman Idris", "Izzah Karim", "Ethan Chan", "Aqilah Mansor", "Danish Faiz", "Kavitha Raj", "Syafiq Rahim", "Lily Ho"];
const playerSports = ["Pickleball", "Padel", "Tennis", "Badminton", "Futsal", "Running"];
const cities = ["Shah Alam", "Kajang", "Cheras", "Bangi", "Petaling Jaya", "Putrajaya"];
const icons = Object.fromEntries(sportsSeed.map(function (sport) { return [sport.name, sport.icon]; }));
const iconClasses = { Badminton: "emoji-badminton", Futsal: "emoji-futsal", Tennis: "emoji-padel", Padel: "emoji-padel", Pickleball: "emoji-padel", Running: "emoji-running" };

function dateOffset(days) {
  const date = new Date();
  date.setHours(12, 0, 0, 0);
  date.setDate(date.getDate() + days);
  return date.toISOString().slice(0, 10);
}
function read(key, fallback) {
  try { return JSON.parse(localStorage.getItem(key)) || fallback; } catch { return fallback; }
}
function save(key, value) {
  try { localStorage.setItem(key, JSON.stringify(value)); return true; }
  catch { toastMessage("Your browser could not save this demo change."); return false; }
}
function escapeHTML(value) {
  return String(value == null ? "" : value).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; });
}

const activitySeed = Array.from({ length: 30 }, function (_, i) {
  const p = patterns[i % patterns.length];
  return { id: "sample-" + (i + 1), name: i > 9 ? p[0] + " " + (Math.floor(i / 10) + 1) : p[0], sport: p[1], location: p[2], time: p[3], date: dateOffset(i - 5), players: 4 + ((i * 7) % 16), status: i % 7 === 0 ? "Almost full" : i % 13 === 0 ? "Full" : "Open", createdAt: dateOffset(-Math.max(1, i % 20)) };
});
const userSeed = names.map(function (name, i) {
  return { id: "user-" + String(i + 1).padStart(3, "0"), name: name, email: "player" + String(i + 1).padStart(2, "0") + "@example.test", sport: playerSports[i % playerSports.length], location: cities[i % cities.length], role: i % 9 === 0 ? "Organizer" : "Player", status: i % 11 === 0 ? "Suspended" : "Active", joinedAt: dateOffset(-((i * 3) % 80)) };
});
const photoSeed = [
  ["Aina Rahman", "Social doubles game", "Pickleball", "🏓", "photo-pink", -1],
  ["Daniel Lim", "Beginner padel match", "Padel", "🎾", "photo-blue", -1],
  ["Sofia Tan", "Tennis doubles social", "Tennis", "🎾", "photo-lilac", -2],
  ["Amir Hakim", "Doubles social game", "Badminton", "🏸", "photo-yellow", -2],
  ["Priya Nair", "5-a-side friendly", "Futsal", "⚽", "photo-green", -3],
  ["Jason Wong", "Pickleball community play", "Pickleball", "🏓", "photo-pink", -3],
  ["Nadia Ismail", "Padel after-work match", "Padel", "🎾", "photo-blue", -5],
  ["Adam Lee", "Tennis practice rally", "Tennis", "🎾", "photo-lilac", -6],
  ["Mei Chen", "Easy evening group run", "Running", "🏃", "photo-green", -4],
].map(function (p, i) { return { id: "photo-" + (i + 1), user: p[0], activity: p[1], sport: p[2], icon: p[3], tone: p[4], date: dateOffset(p[5]), status: i < 6 ? "Pending" : "Approved" }; });

let activities = read(STORAGE.activities, activitySeed).filter(function (item) { return allowedSports.includes(item.sport); }).map(function (item, i) { return Object.assign({ id: "saved-" + (i + 1), createdAt: dateOffset(-7) }, item); });
if (activities.length < 30) activities = activities.concat(activitySeed.filter(function (sample) { return !activities.some(function (item) { return item.id === sample.id; }); }).slice(0, 30 - activities.length));
if (!activities.some(function (item) { return item.sport === "Running"; })) activities.push({ id: "sample-running-extra", name: "Easy evening group run", sport: "Running", location: "Putrajaya", time: "18:15", date: dateOffset(2), players: 9, status: "Open", createdAt: dateOffset(-2) });
let activitiesFromSupabase = false;
let activitiesLoadError = "";
let currentAdminUserId = null;
const savedCategories = read(STORAGE.sports, sportsSeed);
let categories = sportsSeed.map(function (sport) {
  const saved = savedCategories.find(function (item) { return item.name === sport.name; });
  return saved ? Object.assign({}, sport, saved, { id: sport.id, name: sport.name, active: true }) : sport;
});
let categoriesFromSupabase = false;
let categoriesLoadError = "";
let users = read(STORAGE.users, userSeed).map(function (user, i) {
  return Object.assign({}, user, { sport: allowedSports.includes(user.sport) ? user.sport : playerSports[i % playerSports.length] });
});
if (!users.some(function (user) { return user.sport === "Running"; }) && users.length) users[users.length - 1].sport = "Running";
let photos = read(STORAGE.photos, photoSeed).filter(function (photo) { return allowedSports.includes(photo.sport); });
if (photos.length < photoSeed.length) photos = photos.concat(photoSeed.filter(function (sample) { return !photos.some(function (photo) { return photo.id === sample.id; }); }));
const dashboard = document.querySelector("#dashboard-view");
const loginScreen = document.querySelector("#login-screen");
const adminApp = document.querySelector("#admin-app");
const loginForm = document.querySelector("#login-form");
const loginMessage = document.querySelector("#login-message");
const loginOptions = document.querySelector("#login-options");
const resetPanel = document.querySelector("#reset-password-panel");
const resetForm = document.querySelector("#update-password-form");
const resetMessage = document.querySelector("#reset-message");
const backToLogin = document.querySelector("#back-to-login");
const dynamic = document.querySelector("#dynamic-view");
const rows = document.querySelector("#activity-rows");
const search = document.querySelector("#activity-search");
const activityModal = document.querySelector("#modal-backdrop");
const activityForm = document.querySelector("#activity-form");
const editorModal = document.querySelector("#editor-backdrop");
const editorBody = document.querySelector("#editor-content");
const toast = document.querySelector("#toast");
let view = "dashboard", dashboardStatus = "All", editId = null, photoTab = "Pending", activityQuery = "", activitySport = "All", activityStatus = "All", userQuery = "", toastTimer;

save(STORAGE.activities, activities);
save(STORAGE.users, users);
save(STORAGE.photos, photos);

function showLoginMessage(message) {
  loginMessage.textContent = message;
  loginMessage.hidden = false;
}
function showResetMessage(message, isError) {
  resetMessage.textContent = message;
  resetMessage.hidden = false;
  resetMessage.classList.toggle("login-message-error", Boolean(isError));
}
function showResetForm() {
  loginScreen.hidden = false;
  adminApp.hidden = true;
  loginForm.hidden = true;
  loginOptions.hidden = true;
  resetPanel.hidden = false;
  backToLogin.hidden = false;
  document.querySelector("#login-title").textContent = "Set a new password";
}
function returnToLogin(message) {
  resetPanel.hidden = true;
  loginForm.hidden = false;
  loginOptions.hidden = false;
  backToLogin.hidden = true;
  document.querySelector("#login-title").textContent = "Welcome back";
  resetMessage.hidden = true;
  loginScreen.hidden = false;
  adminApp.hidden = true;
  if (message) showLoginMessage(message);
}
function setAdminName(name) {
  const displayName = name || "Sport Buddy Admin";
  const initials = displayName.split(/\s+/).filter(Boolean).slice(0, 2).map(function (part) { return part[0].toUpperCase(); }).join("") || "SB";
  document.querySelector("#admin-name").textContent = displayName;
  document.querySelector("#sidebar-admin-name").textContent = displayName;
  document.querySelector("#sidebar-avatar").textContent = initials;
  document.querySelector("#top-avatar").textContent = initials;
}
async function showAuthorizedAdmin(session) {
  if (!session || !supabase) {
    loginScreen.hidden = false;
    adminApp.hidden = true;
    return;
  }
  const { data: profile, error } = await supabase
    .from("profiles")
    .select("full_name, role, is_suspended")
    .eq("id", session.user.id)
    .maybeSingle();
  if (error) {
    await supabase.auth.signOut();
    returnToLogin("Could not check admin access. Confirm that the Supabase access policies have been applied.");
    return;
  }
  if (!profile || profile.role !== "admin" || profile.is_suspended) {
    await supabase.auth.signOut();
    returnToLogin("This account is not authorized to use the Sport Buddy admin panel.");
    return;
  }
  currentAdminUserId = session.user.id;
  await loadSportsFromSupabase();
  await loadActivitiesFromSupabase();
  setAdminName(profile.full_name);
  renderView();
  loginScreen.hidden = true;
  adminApp.hidden = false;
  window.scrollTo(0, 0);
}

loginForm.addEventListener("submit", async function (event) {
  event.preventDefault();
  loginMessage.hidden = true;
  if (!isSupabaseConfigured) {
    showLoginMessage("Supabase connection details are not set up yet. Add the project URL and publishable key to .env.local, then restart the app.");
    return;
  }
  const email = String(loginForm.elements.email.value).trim();
  const password = String(loginForm.elements.password.value);
  const submit = loginForm.querySelector('[type="submit"]');
  submit.disabled = true;
  submit.innerHTML = "Signing in…";
  const { data, error } = await supabase.auth.signInWithPassword({ email, password });
  submit.disabled = false;
  submit.innerHTML = 'Sign in <span aria-hidden="true">→</span>';
  if (error) {
    showLoginMessage(error.message === "Invalid login credentials" ? "Email or password is incorrect. If you haven’t set a password yet, request a password recovery email." : error.message);
    return;
  }
  await showAuthorizedAdmin(data.session);
});
document.querySelector("#show-password").addEventListener("change", function (event) {
  document.querySelector("#login-password").type = event.target.checked ? "text" : "password";
});
document.querySelector("#forgot-password").addEventListener("click", function (event) {
  event.preventDefault();
  if (!isSupabaseConfigured) {
    showLoginMessage("Connect Supabase first, then you can request a password recovery email here.");
    return;
  }
  const email = String(loginForm.elements.email.value).trim();
  if (!email) {
    showLoginMessage("Enter your email address first, then choose Forgot password again.");
    loginForm.elements.email.focus();
    return;
  }
  supabase.auth.resetPasswordForEmail(email, {
    redirectTo: window.location.origin + window.location.pathname,
  }).then(function ({ error }) {
    if (error) {
      const rateLimited = /rate limit|over_email_send_rate_limit/i.test(error.message + " " + (error.code || ""));
      showLoginMessage(rateLimited
        ? "Supabase’s built-in email service allows only two Auth emails per hour for this project. Check your inbox and spam folder; if no recovery email arrived, wait an hour after the last request and try once."
        : error.message);
      return;
    }
    showLoginMessage("If this email belongs to an account, Supabase will send a password recovery link.");
  });
});
resetForm.addEventListener("submit", async function (event) {
  event.preventDefault();
  const password = String(resetForm.elements.password.value);
  const confirmPassword = String(resetForm.elements.confirmPassword.value);
  if (password.length < 8) { showResetMessage("Use at least 8 characters for your password.", true); return; }
  if (password !== confirmPassword) { showResetMessage("The passwords do not match. Check both fields and try again.", true); return; }
  if (!supabase) { showResetMessage("Supabase is not configured yet. Add the project URL and publishable key, then reopen the recovery link.", true); return; }
  const submit = resetForm.querySelector('[type="submit"]');
  submit.disabled = true;
  submit.innerHTML = "Saving…";
  const { error } = await supabase.auth.updateUser({ password });
  submit.disabled = false;
  submit.innerHTML = 'Save new password <span aria-hidden="true">→</span>';
  if (error) { showResetMessage(error.message, true); return; }
  await supabase.auth.signOut();
  history.replaceState(null, "", window.location.pathname);
  resetForm.reset();
  returnToLogin("Your password has been updated. Sign in with your new password.");
});
backToLogin.addEventListener("click", function () { returnToLogin(); });
document.querySelector("#sign-out").addEventListener("click", async function () {
  if (supabase) await supabase.auth.signOut();
  returnToLogin("You have signed out.");
});

if (!isSupabaseConfigured) {
  showLoginMessage("Connect Supabase to sign in. The project URL and publishable key belong in your local .env.local file.");
}
if (supabase) {
  supabase.auth.onAuthStateChange(function (event, session) {
    if (event === "PASSWORD_RECOVERY" || new URLSearchParams(window.location.hash.slice(1)).get("type") === "recovery") {
      showResetForm();
      return;
    }
    if (["INITIAL_SESSION", "SIGNED_IN"].includes(event) && session && currentAdminUserId !== session.user.id) {
      setTimeout(function () { showAuthorizedAdmin(session); }, 0);
    }
    if (event === "SIGNED_OUT") {
      currentAdminUserId = null;
      loginScreen.hidden = false;
      adminApp.hidden = true;
    }
  });
  supabase.auth.getSession().then(function ({ data, error }) {
    if (error) showLoginMessage("Could not restore the Supabase session. Please sign in again.");
    else if (data.session && new URLSearchParams(window.location.hash.slice(1)).get("type") !== "recovery") showAuthorizedAdmin(data.session);
  });
}

function toastMessage(message) {
  toast.textContent = message; toast.classList.add("show"); clearTimeout(toastTimer);
  toastTimer = setTimeout(function () { toast.classList.remove("show"); }, 2700);
}
function dateLabel(value, opts) {
  if (!value) return "—";
  const date = new Date(value + "T12:00:00");
  return Number.isNaN(date.valueOf()) ? "—" : new Intl.DateTimeFormat("en-MY", opts || { weekday: "short", day: "numeric", month: "short" }).format(date);
}
function timeLabel(value) {
  if (!value) return "—";
  const parts = value.split(":").map(Number), date = new Date();
  date.setHours(parts[0], parts[1], 0, 0);
  return new Intl.DateTimeFormat("en-MY", { hour: "numeric", minute: "2-digit" }).format(date);
}
function statusClass(value) {
  if (value === "Full") return "status-full";
  if (value === "Almost full") return "status-almost";
  if (value === "Draft") return "status-neutral";
  if (value === "Cancelled") return "status-cancelled";
  if (value === "Completed") return "status-completed";
  return "status-open";
}
function upcoming() {
  return activities.filter(function (a) { return a.date >= dateOffset(0) && a.status !== "Cancelled" && a.status !== "Completed"; }).sort(function (a, b) { return (a.date + a.time).localeCompare(b.date + b.time); });
}
function activityRow(a, compact) {
  const actions = compact
    ? '<button class="row-menu" type="button" data-action="edit-activity" data-id="' + escapeHTML(a.id) + '" aria-label="Edit ' + escapeHTML(a.name) + '">···</button>'
    : '<div class="row-actions"><button class="table-action" type="button" data-action="edit-activity" data-id="' + escapeHTML(a.id) + '">Edit</button><button class="table-action danger-action" type="button" data-action="delete-activity" data-id="' + escapeHTML(a.id) + '">Remove</button></div>';
  return '<tr><td><div class="activity-name"><span class="activity-emoji ' + (iconClasses[a.sport] || "") + '">' + (icons[a.sport] || "✦") + '</span><span class="activity-copy"><strong>' + escapeHTML(a.name) + '</strong><small>' + escapeHTML(a.sport) + '</small></span></div></td><td><span class="date-copy"><strong>' + dateLabel(a.date) + '</strong><small>' + timeLabel(a.time) + '</small></span></td><td><span class="location-copy"><span>⌖</span>' + escapeHTML(a.location) + '</span></td><td><span class="players-copy">' + Number(a.players || 0) + ' <span>/ ' + Number(a.maxPlayers || 0) + ' max</span></span></td><td><span class="status ' + statusClass(a.status) + '">' + escapeHTML(a.status) + '</span></td><td>' + actions + '</td></tr>';
}
function popularSports() {
  const list = categories.filter(function (s) { return s.active; }).map(function (s) { return Object.assign({}, s, { count: activities.filter(function (a) { return a.sport === s.name; }).length }); }).sort(function (a, b) { return b.count - a.count; }).slice(0, 3);
  const max = Math.max(1, ...list.map(function (s) { return s.count; }));
  return list.map(function (s, i) { return '<div class="sport-row"><span class="sport-emoji">' + escapeHTML(s.icon) + '</span><div class="sport-info"><div><strong>' + escapeHTML(s.name) + '</strong><span>' + s.count + ' activities</span></div><div class="progress-track"><i style="--progress:' + Math.max(12, Math.round(s.count / max * 100)) + '%;--progress-color:' + ["#f26ba6", "#63b8e9", "#a38adf"][i] + '"></i></div></div><span class="sport-rank">#' + (i + 1) + '</span></div>'; }).join("");
}
function updateDashboard() {
  const upcomingRows = upcoming().slice(0, 6);
  const q = search.value.trim().toLowerCase();
  const visible = upcomingRows.filter(function (a) { return (a.name + " " + a.sport + " " + a.location).toLowerCase().includes(q) && (dashboardStatus === "All" || a.status === dashboardStatus); });
  rows.innerHTML = visible.map(function (a) { return activityRow(a, true); }).join("");
  document.querySelector("#activity-count").textContent = upcoming().length;
  document.querySelector("#showing-count").textContent = visible.length;
  document.querySelector("#total-in-table").textContent = upcomingRows.length;
  document.querySelector("#total-activities").textContent = activities.length;
  document.querySelector("#active-players").textContent = users.filter(function (u) { return u.status === "Active"; }).length;
  document.querySelector("#photos-count").textContent = String(photos.filter(function (p) { return p.status === "Pending"; }).length).padStart(2, "0");
  document.querySelector("#nav-activity-count").textContent = activities.length;
  document.querySelector("#nav-photo-dot").hidden = !photos.some(function (p) { return p.status === "Pending"; });
  document.querySelector("#chart-total").textContent = activities.reduce(function (n, a) { return n + Number(a.players || 0); }, 0).toLocaleString("en-MY");
  document.querySelector("#popular-sports").innerHTML = popularSports();
  document.querySelector("#empty-state").hidden = visible.length > 0;
  rows.closest("table").hidden = visible.length === 0;
  document.querySelector("#total-activities").closest(".stat-card").querySelector(".stat-foot").innerHTML = activitiesFromSupabase ? '<span class="trend-up">Live</span><span>Supabase activities</span>' : '<span class="trend-up">Demo</span><span>sample activities</span>';
  document.querySelector("#active-players").closest(".stat-card").querySelector(".stat-foot").innerHTML = '<span class="trend-up">Demo</span><span>sample accounts</span>';
  document.querySelector("#player-signups").closest(".stat-card").querySelector(".stat-foot").innerHTML = '<span class="trend-up">Demo</span><span>sample sign-ups</span>';
  document.querySelector(".chart-legend span:last-child").textContent = activitiesFromSupabase ? "Live Supabase data" : "Sample dashboard data";
}
function setDate() {
  const now = new Date();
  document.querySelector("#today-label").textContent = new Intl.DateTimeFormat("en-MY", { day: "numeric", month: "short", year: "numeric" }).format(now);
  document.querySelector("#welcome-date").textContent = new Intl.DateTimeFormat("en-MY", { weekday: "long", day: "numeric", month: "long", year: "numeric" }).format(now).toUpperCase();
  document.querySelector("#greeting").textContent = now.getHours() < 12 ? "Good morning" : now.getHours() < 18 ? "Good afternoon" : "Good evening";
}
function heading(title, subtitle, button, action) {
  return '<section class="view-heading"><div><p class="eyebrow"><span class="eyebrow-star">✦</span> SPORT BUDDY ADMIN</p><h1>' + title + '</h1><p class="welcome-copy">' + subtitle + '</p></div>' + (button ? '<button class="primary-button" data-action="' + action + '" type="button"><span>＋</span> ' + button + '</button>' : "") + '</section>';
}
function renderActivitiesPage() {
  const opts = ['All sports'].concat(Array.from(new Set(categories.map(function (s) { return s.name; }))));
  const sourceNote = activitiesLoadError
    ? '<p class="data-note">' + escapeHTML(activitiesLoadError) + '</p>'
    : activitiesFromSupabase ? '<p class="data-note">Live activities from Supabase. Player totals come from activity sign-ups.</p>' : '<p class="data-note">Loading activities from Supabase…</p>';
  return heading("Activities", "Create and manage community sports activities.", "Create activity", "create-activity") + sourceNote +
    '<section class="panel full-panel"><div class="screen-toolbar"><label class="search-box"><span>⌕</span><input id="screen-activity-search" type="search" placeholder="Search name or location..." aria-label="Search activities"></label><div class="toolbar-filters"><select id="sport-filter" class="select-filter">' +
    opts.map(function (s) { return '<option value="' + (s === "All sports" ? "All" : escapeHTML(s)) + '">' + escapeHTML(s) + '</option>'; }).join("") +
    '</select><select id="status-filter" class="select-filter"><option value="All">All statuses</option><option>Draft</option><option>Open</option><option>Full</option><option>Cancelled</option><option>Completed</option></select></div></div><div class="table-scroll"><table class="activity-table management-table"><thead><tr><th>ACTIVITY</th><th>DATE &amp; TIME</th><th>LOCATION</th><th>PLAYERS</th><th>STATUS</th><th>ACTIONS</th></tr></thead><tbody id="management-activity-rows"></tbody></table><div class="empty-state" id="activity-empty" hidden>No activities yet. Use Create activity to add the first one.</div></div><div class="table-footer"><span><strong id="management-count">0</strong> live activities</span><span>Stored in Supabase</span></div></section>';
}
function updateActivityPage() {
  const field = document.querySelector("#screen-activity-search");
  if (!field) return;
  const q = field.value.trim().toLowerCase(), sport = document.querySelector("#sport-filter").value, status = document.querySelector("#status-filter").value;
  const list = activities.filter(function (a) { return (a.name + " " + a.sport + " " + a.location).toLowerCase().includes(q) && (sport === "All" || a.sport === sport) && (status === "All" || a.status === status); }).sort(function (a, b) { return (a.date + a.time).localeCompare(b.date + b.time); });
  document.querySelector("#management-activity-rows").innerHTML = list.map(function (a) { return activityRow(a, false); }).join("");
  document.querySelector("#management-count").textContent = list.length;
  document.querySelector("#activity-empty").hidden = list.length > 0;
  document.querySelector("#activity-empty").textContent = activitiesLoadError ? "Activities could not be loaded. See the message above." : activities.length ? "No activities match these filters." : "No activities yet. Use Create activity to add the first one.";
  document.querySelector(".management-table").hidden = list.length === 0;
}
function renderSportsPage() {
  const cards = categories.map(function (s) {
    const count = activities.filter(function (a) { return a.sport === s.name; }).length;
    const activityCountLabel = activitiesFromSupabase ? count + (count === 1 ? " activity" : " activities") : count + " sample activities";
    return '<article class="category-card ' + (s.active ? "" : "category-inactive") + '"><div class="category-card-top"><span class="category-icon">' + escapeHTML(s.icon) + '</span><span class="category-state ' + (s.active ? "state-active" : "state-inactive") + '">' + (s.active ? "Active" : "Archived") + '</span></div><h2>' + escapeHTML(s.name) + '</h2><p>' + escapeHTML(s.description || s.group) + '</p><div class="category-meta"><span>' + escapeHTML(s.group) + '</span><strong>' + activityCountLabel + '</strong></div><div class="category-actions"><button class="secondary-button" data-action="toggle-sport" data-id="' + escapeHTML(s.id) + '">' + (s.active ? "Archive" : "Restore") + '</button></div></article>';
  }).join("");
  const sourceNote = categoriesLoadError
    ? '<p class="data-note">Could not load sports from Supabase: ' + escapeHTML(categoriesLoadError) + '</p>'
    : categoriesFromSupabase && activitiesFromSupabase ? '<p class="data-note">Sports categories and activities are loaded from Supabase.</p>'
      : categoriesFromSupabase ? '<p class="data-note">Live sports categories loaded from Supabase. Activity counts are sample data.</p>'
        : '<p class="data-note">Loading sports categories from Supabase…</p>';
  return heading("Sports categories", "Manage the six agreed sports in your community.") + sourceNote +
    '<div class="mini-stat-row"><div class="mini-stat"><span>Categories in Supabase</span><strong>' + categories.length + '</strong></div><div class="mini-stat"><span>Active</span><strong>' + categories.filter(function (s) { return s.active; }).length + '</strong></div><div class="mini-stat"><span>Activity counts</span><strong>' + (activitiesFromSupabase ? "Live" : "Sample") + '</strong></div></div><section class="category-grid">' + (cards || '<article class="panel empty-panel">No live sports categories could be displayed.</article>') + '</section>';
}
function renderUsersPage() {
  return heading("Users", "Review sample member accounts and their community status.") +
    '<section class="panel full-panel"><div class="screen-toolbar"><label class="search-box"><span>⌕</span><input id="user-search" type="search" placeholder="Search name, email, or location..." aria-label="Search users"></label><span class="data-note">Fictional demo accounts</span></div><div class="table-scroll"><table class="activity-table management-table user-table"><thead><tr><th>PLAYER</th><th>SPORT</th><th>LOCATION</th><th>ROLE</th><th>JOINED</th><th>STATUS</th><th>ACTIONS</th></tr></thead><tbody id="user-rows"></tbody></table><div class="empty-state" id="user-empty" hidden>No users match your search.</div></div><div class="table-footer"><span><strong id="user-count">0</strong> demo accounts</span><span>Sign-in will use Supabase Auth later</span></div></section>';
}
function updateUsersPage() {
  const field = document.querySelector("#user-search");
  if (!field) return;
  const q = field.value.trim().toLowerCase();
  const list = users.filter(function (u) { return (u.name + " " + u.email + " " + u.location + " " + u.sport).toLowerCase().includes(q); });
  document.querySelector("#user-rows").innerHTML = list.map(function (u) {
    const initials = u.name.split(" ").map(function (p) { return p[0]; }).slice(0, 2).join("");
    return '<tr><td><div class="player-cell"><span class="avatar player-avatar">' + escapeHTML(initials) + '</span><span class="activity-copy"><strong>' + escapeHTML(u.name) + '</strong><small>' + escapeHTML(u.email) + '</small></span></div></td><td>' + escapeHTML(icons[u.sport] || "✦") + ' ' + escapeHTML(u.sport) + '</td><td>' + escapeHTML(u.location) + '</td><td><span class="role-pill">' + escapeHTML(u.role) + '</span></td><td>' + dateLabel(u.joinedAt, { day: "numeric", month: "short", year: "numeric" }) + '</td><td><span class="status ' + (u.status === "Active" ? "status-open" : "status-full") + '">' + escapeHTML(u.status) + '</span></td><td><button class="table-action ' + (u.status === "Active" ? "danger-action" : "") + '" data-action="toggle-user" data-id="' + escapeHTML(u.id) + '">' + (u.status === "Active" ? "Suspend" : "Restore") + '</button></td></tr>';
  }).join("");
  document.querySelector("#user-count").textContent = list.length;
  document.querySelector("#user-empty").hidden = list.length > 0;
  document.querySelector(".user-table").hidden = list.length === 0;
}
function renderPhotosPage() {
  const pending = photos.filter(function (p) { return p.status === "Pending"; }).length;
  const approved = photos.filter(function (p) { return p.status === "Approved"; }).length;
  const list = photos.filter(function (p) { return photoTab === "All" || p.status === photoTab; });
  const cards = list.map(function (p) {
    const buttons = p.status === "Pending" ? '<div class="photo-actions"><button class="secondary-button" data-action="reject-photo" data-id="' + escapeHTML(p.id) + '">Reject</button><button class="primary-button" data-action="approve-photo" data-id="' + escapeHTML(p.id) + '">Approve</button></div>' : "";
    const pill = p.status === "Pending" ? "photo-pending" : p.status === "Approved" ? "photo-approved" : "photo-rejected";
    return '<article class="photo-card"><div class="photo-art ' + p.tone + '"><span>' + escapeHTML(p.icon) + '</span><small>' + escapeHTML(p.sport) + '</small></div><div class="photo-card-content"><div class="photo-card-heading"><strong>' + escapeHTML(p.activity) + '</strong><span class="photo-status ' + pill + '">' + escapeHTML(p.status) + '</span></div><p>Uploaded by ' + escapeHTML(p.user) + '</p><small>' + dateLabel(p.date, { day: "numeric", month: "short" }) + '</small>' + buttons + '</div></article>';
  }).join("");
  return heading("Photo review", "Review community activity photos before they appear in the app.") +
    '<div class="mini-stat-row"><div class="mini-stat"><span>Waiting for review</span><strong>' + pending + '</strong></div><div class="mini-stat"><span>Approved</span><strong>' + approved + '</strong></div><div class="mini-stat"><span>Sample photos</span><strong>' + photos.length + '</strong></div></div><div class="filter-tabs"><button data-photo-filter="Pending" class="' + (photoTab === "Pending" ? "selected" : "") + '">Pending <span>' + pending + '</span></button><button data-photo-filter="Approved" class="' + (photoTab === "Approved" ? "selected" : "") + '">Approved</button><button data-photo-filter="Rejected" class="' + (photoTab === "Rejected" ? "selected" : "") + '">Rejected</button><button data-photo-filter="All" class="' + (photoTab === "All" ? "selected" : "") + '">All photos</button></div><section class="photo-grid">' + (cards || '<div class="panel empty-panel">No photos in this section.</div>') + '</section>';
}
function renderReportsPage() {
  const counts = categories.map(function (s) { return Object.assign({}, s, { count: activities.filter(function (a) { return a.sport === s.name; }).length }); }).filter(function (s) { return s.count > 0; }).sort(function (a, b) { return b.count - a.count; });
  const max = Math.max(1, ...counts.map(function (s) { return s.count; }));
  const people = activities.reduce(function (n, a) { return n + Number(a.players || 0); }, 0);
  const places = Object.entries(activities.reduce(function (acc, a) { acc[a.location] = (acc[a.location] || 0) + 1; return acc; }, {})).sort(function (a, b) { return b[1] - a[1]; }).slice(0, 5);
  const bars = counts.map(function (s) { return '<div class="report-bar-row"><span>' + escapeHTML(s.name) + '</span><div class="report-track"><i style="--bar-width:' + Math.round(s.count / max * 100) + '%"></i></div><strong>' + s.count + '</strong></div>'; }).join("");
  const ranks = places.map(function (p, i) { return '<div class="location-rank"><span class="rank-number">0' + (i + 1) + '</span><span>' + escapeHTML(p[0]) + '</span><strong>' + p[1] + ' activities</strong></div>'; }).join("");
  const sourceLabel = activitiesFromSupabase ? "live Supabase activity data" : "sample activity data";
  const sampleLabel = activitiesFromSupabase ? "Live records" : "Sample records";
  return heading("Reports", "Explore summaries from the " + sourceLabel + ".", "Generate report", "generate-report") +
    '<div class="reports-stats"><article class="report-stat report-pink"><span>Activities</span><strong>' + activities.length + '</strong><small>' + sampleLabel + '</small></article><article class="report-stat report-blue"><span>Players joined</span><strong>' + people.toLocaleString("en-MY") + '</strong><small>From activity sign-ups</small></article><article class="report-stat report-lilac"><span>Sports represented</span><strong>' + new Set(activities.map(function (a) { return a.sport; })).size + '</strong><small>In activity data</small></article><article class="report-stat report-yellow"><span>Avg. players / activity</span><strong>' + (activities.length ? (people / activities.length).toFixed(1) : "0") + '</strong><small>Average sign-ups</small></article></div><div class="report-grid"><section class="panel report-panel"><div class="panel-heading"><div><h2>Activities by sport</h2><p class="panel-subtitle">Count of activities by category</p></div></div><div class="report-bars">' + (bars || '<p class="muted-note">No activity data to display.</p>') + '</div></section><section class="panel report-panel"><div class="panel-heading"><div><h2>Popular locations</h2><p class="panel-subtitle">Where activities are happening</p></div></div><div class="location-ranks">' + (ranks || '<p class="muted-note">No locations to display.</p>') + '</div></section></div><p class="report-disclaimer">' + (activitiesFromSupabase ? "Activity and sign-up data loaded from Supabase." : "Fictional sample activity data saved in this browser.") + '</p>';
}
function renderView() {
  dashboard.hidden = view !== "dashboard"; dynamic.hidden = view === "dashboard";
  document.querySelectorAll("[data-view]").forEach(function (b) {
    const active = b.dataset.view === view; b.classList.toggle("active", active);
    if (active) b.setAttribute("aria-current", "page"); else b.removeAttribute("aria-current");
  });
  if (view === "dashboard") { updateDashboard(); return; }
  const pages = { activities: renderActivitiesPage, sports: renderSportsPage, users: renderUsersPage, photos: renderPhotosPage, reports: renderReportsPage };
  dynamic.innerHTML = pages[view]();
  if (view === "activities") {
    document.querySelector("#screen-activity-search").value = activityQuery;
    document.querySelector("#sport-filter").value = activitySport;
    document.querySelector("#status-filter").value = activityStatus;
    updateActivityPage();
  }
  if (view === "users") { document.querySelector("#user-search").value = userQuery; updateUsersPage(); }
}
async function loadSportsFromSupabase() {
  if (!supabase) { categoriesLoadError = "Supabase is not configured."; categories = []; return; }
  const { data, error } = await supabase.from("sports_categories").select("id, name, slug, is_active").order("id");
  if (error) { categoriesLoadError = error.message; categoriesFromSupabase = false; categories = []; return; }
  categories = data.map(function (row) {
    const defaults = sportsSeed.find(function (sport) { return sport.id === row.slug; }) || { icon: "🏅", group: "Other", description: "Community sport." };
    return Object.assign({}, defaults, { id: String(row.id), slug: row.slug, name: row.name, active: row.is_active });
  });
  categoriesFromSupabase = true;
  categoriesLoadError = "";
}
function localStartFields(value) {
  const start = new Date(value);
  const pad = function (part) { return String(part).padStart(2, "0"); };
  return {
    date: start.getFullYear() + "-" + pad(start.getMonth() + 1) + "-" + pad(start.getDate()),
    time: pad(start.getHours()) + ":" + pad(start.getMinutes()),
  };
}
async function loadActivitiesFromSupabase() {
  if (!supabase) { activitiesLoadError = "Supabase is not configured."; activities = []; return; }
  const { data, error } = await supabase
    .from("activities")
    .select("id, title, sport_id, location, starts_at, max_players, status, created_at")
    .order("starts_at", { ascending: true });
  if (error) {
    activitiesLoadError = error.message;
    activitiesFromSupabase = false;
    activities = [];
    return;
  }
  const { data: signupRows, error: signupError } = await supabase
    .from("activity_signups")
    .select("activity_id")
    .eq("status", "joined");
  const signupCounts = new Map();
  (signupRows || []).forEach(function (row) {
    const key = String(row.activity_id);
    signupCounts.set(key, (signupCounts.get(key) || 0) + 1);
  });
  activities = data.map(function (row) {
    const start = localStartFields(row.starts_at);
    const sport = categories.find(function (item) { return String(item.id) === String(row.sport_id); });
    const statusNames = { draft: "Draft", open: "Open", full: "Full", cancelled: "Cancelled", completed: "Completed" };
    return {
      id: String(row.id),
      name: row.title,
      sport: sport ? sport.name : "Unknown sport",
      location: row.location,
      date: start.date,
      time: start.time,
      players: signupCounts.get(String(row.id)) || 0,
      maxPlayers: row.max_players,
      status: statusNames[row.status] || "Open",
      createdAt: row.created_at ? row.created_at.slice(0, 10) : start.date,
    };
  });
  activitiesFromSupabase = true;
  activitiesLoadError = signupError ? "Activities loaded, but signup counts could not be read: " + signupError.message : "";
}
async function navigate(next) {
  view = next;
  if (next === "sports" && supabase) await loadSportsFromSupabase();
  if (next === "activities" && supabase) await loadActivitiesFromSupabase();
  renderView();
  document.querySelector("#sidebar").classList.remove("open");
  document.querySelector("#menu-toggle").setAttribute("aria-expanded", "false");
  window.scrollTo({ top: 0, behavior: "smooth" });
}
function openActivity(item) {
  editId = item ? item.id : null;
  document.querySelector("#modal-title").textContent = item ? "Edit activity" : "Create an activity";
  activityForm.querySelector('[type="submit"]').innerHTML = item ? 'Save changes <span aria-hidden="true">→</span>' : 'Save activity <span aria-hidden="true">→</span>';
  activityForm.elements.name.value = item ? item.name : "";
  const previousSport = item ? item.sport : "";
  activityForm.elements.sport.innerHTML = '<option value="">Choose a sport</option>' + categories.filter(function (sport) { return sport.active || sport.name === previousSport; }).map(function (sport) { return '<option>' + escapeHTML(sport.name) + '</option>'; }).join("");
  activityForm.elements.sport.value = item ? item.sport : "";
  activityForm.elements.location.value = item ? item.location : "";
  activityForm.elements.date.value = item ? item.date : dateOffset(1);
  activityForm.elements.time.value = item ? item.time : "18:00";
  activityForm.elements.maxPlayers.value = item ? item.maxPlayers : 12;
  activityForm.elements.status.value = item ? item.status.toLowerCase() : "open";
  activityModal.hidden = false; document.body.style.overflow = "hidden"; activityForm.elements.name.focus();
}
function closeActivity() { activityModal.hidden = true; document.body.style.overflow = ""; document.querySelector("#open-create").focus(); editId = null; }
function openEditor(title, html) {
  document.querySelector("#editor-title").textContent = title; editorBody.innerHTML = html;
  editorModal.hidden = false; document.body.style.overflow = "hidden"; editorBody.querySelector("input")?.focus();
}
function closeEditor() { editorModal.hidden = true; document.body.style.overflow = ""; }
function editSport(sport) {
  sport = sport || { id: "", name: "", icon: "🏸", group: "Racquet sports", description: "" };
  const groupOptions = ["Racquet sports", "Team sports", "Fitness", "Other"].map(function (g) { return '<option ' + (sport.group === g ? "selected" : "") + '>' + g + '</option>'; }).join("");
  openEditor(sport.id ? "Edit sports category" : "Add sports category",
    '<form id="sport-form" data-id="' + escapeHTML(sport.id) + '"><label class="field-label">Sport name<input name="name" required maxlength="28" value="' + escapeHTML(sport.name) + '" placeholder="e.g. Badminton"></label><div class="form-row"><label class="field-label">Icon or emoji<input name="icon" required maxlength="4" value="' + escapeHTML(sport.icon) + '"></label><label class="field-label">Group<select name="group">' + groupOptions + '</select></label></div><label class="field-label">Short description<input name="description" maxlength="80" value="' + escapeHTML(sport.description) + '" placeholder="A short note for players"></label><div class="modal-actions"><button class="secondary-button" type="button" data-action="close-editor">Cancel</button><button class="primary-button" type="submit">Save category <span>→</span></button></div></form>');
}
function action(name, id) {
  if (name === "create-activity") openActivity(null);
  if (name === "edit-activity") { const item = activities.find(function (a) { return a.id === id; }); if (item) openActivity(item); }
  if (name === "delete-activity") {
    const item = activities.find(function (a) { return a.id === id; });
    if (item && confirm("Remove “" + item.name + "” from Supabase? Its participant sign-ups will also be deleted.")) {
      supabase.from("activities").delete().eq("id", Number(id)).then(async function ({ error }) {
        if (error) { toastMessage("Could not remove the activity from Supabase: " + error.message); return; }
        await loadActivitiesFromSupabase();
        renderView();
        toastMessage("Activity removed from Supabase.");
      });
    }
  }
  if (name === "toggle-sport") {
    const item = categories.find(function (s) { return s.id === id; });
    if (item && supabase) {
      const nextActive = !item.active;
      supabase.from("sports_categories").update({ is_active: nextActive }).eq("id", Number(item.id)).then(function ({ error }) {
        if (error) { toastMessage("Could not update this category in Supabase: " + error.message); return; }
        item.active = nextActive;
        renderView();
        toastMessage(item.name + (item.active ? " restored in Supabase." : " archived in Supabase."));
      });
    }
  }
  if (name === "toggle-user") {
    const item = users.find(function (u) { return u.id === id; });
    if (item) { item.status = item.status === "Active" ? "Suspended" : "Active"; save(STORAGE.users, users); renderView(); toastMessage(item.name + " is now " + item.status.toLowerCase() + " in the preview."); }
  }
  if (name === "approve-photo" || name === "reject-photo") {
    const item = photos.find(function (p) { return p.id === id; });
    if (item) { item.status = name === "approve-photo" ? "Approved" : "Rejected"; save(STORAGE.photos, photos); renderView(); updateDashboard(); toastMessage("Photo " + item.status.toLowerCase() + " in the preview."); }
  }
  if (name === "generate-report") generateActivityReport();
}
function generateActivityReport() {
  const today = dateOffset(0);
  const totalPlayers = activities.reduce(function (sum, item) { return sum + Number(item.players || 0); }, 0);
  const upcomingCount = activities.filter(function (item) { return item.date >= today; }).length;
  const completedCount = activities.length - upcomingCount;
  const bySport = categories.map(function (sport) {
    const records = activities.filter(function (item) { return item.sport === sport.name; });
    return { name: sport.name, icon: sport.icon, count: records.length, players: records.reduce(function (sum, item) { return sum + Number(item.players || 0); }, 0) };
  }).filter(function (item) { return item.count > 0; }).sort(function (a, b) { return b.count - a.count; });
  const byLocation = Object.entries(activities.reduce(function (summary, item) {
    summary[item.location] = (summary[item.location] || 0) + 1;
    return summary;
  }, {})).sort(function (a, b) { return b[1] - a[1]; });
  const maxSportCount = Math.max(1, ...bySport.map(function (item) { return item.count; }));
  const sportRows = bySport.map(function (item) {
    const percent = activities.length ? Math.round(item.count / activities.length * 100) : 0;
    const width = Math.round(item.count / maxSportCount * 100);
    return '<tr><td>' + escapeHTML(item.icon) + ' ' + escapeHTML(item.name) + '</td><td>' + item.count + '</td><td>' + item.players + '</td><td>' + percent + '%</td><td><div class="bar-track"><i style="width:' + width + '%"></i></div></td></tr>';
  }).join("");
  const locationRows = byLocation.slice(0, 8).map(function (item, index) {
    return '<tr><td>' + (index + 1) + '</td><td>' + escapeHTML(item[0]) + '</td><td>' + item[1] + '</td></tr>';
  }).join("");
  const activityRows = activities.slice().sort(function (a, b) { return (a.date + a.time).localeCompare(b.date + b.time); }).map(function (item) {
    return '<tr><td>' + escapeHTML(item.name) + '</td><td>' + escapeHTML(item.sport) + '</td><td>' + escapeHTML(dateLabel(item.date, { day: "numeric", month: "short", year: "numeric" })) + '</td><td>' + escapeHTML(timeLabel(item.time)) + '</td><td>' + escapeHTML(item.location) + '</td><td>' + Number(item.players || 0) + '</td><td>' + escapeHTML(item.status) + '</td></tr>';
  }).join("");
  const generatedAt = new Intl.DateTimeFormat("en-MY", { dateStyle: "long", timeStyle: "short" }).format(new Date());
  const html = '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Sport Buddy Activity Report</title><style>' +
    'body{margin:0;background:#fff8fb;color:#302a50;font:14px/1.5 Arial,sans-serif}.report{max-width:1100px;margin:32px auto;padding:0 28px 45px}.top{display:flex;justify-content:space-between;align-items:flex-start;border-bottom:2px solid #f1dbe8;padding-bottom:18px}.brand{color:#d94b8c;font-weight:800;font-size:13px;letter-spacing:1.5px}.top h1{margin:8px 0 4px;font-size:32px;letter-spacing:-1px}.meta{color:#77758e;font-size:11px}.print{border:0;border-radius:8px;background:#f36ca7;color:white;padding:10px 14px;font-weight:bold;cursor:pointer}.notice{margin:18px 0;padding:10px 13px;border-radius:8px;background:#edf8ff;color:#52647b;font-size:11px}.metrics{display:grid;grid-template-columns:repeat(4,1fr);gap:12px;margin:20px 0}.metric{padding:14px;border:1px solid #f1e7ee;border-radius:11px;background:#fff}.metric span{display:block;color:#77758e;font-size:10px}.metric strong{display:block;margin:4px 0;font-size:24px}.metric small{color:#9994a4;font-size:9px}section{margin-top:24px}h2{font-size:17px;margin:0 0 9px}p.sub{margin:-3px 0 12px;color:#77758e;font-size:10px}table{width:100%;border-collapse:collapse;background:white;font-size:10px}th,td{text-align:left;padding:8px 9px;border-bottom:1px solid #f1eaf0}th{background:#fff0f6;color:#77758e;font-size:8px;letter-spacing:.6px}td{color:#514d67}.bar-track{height:7px;min-width:80px;border-radius:99px;background:#f3eef3;overflow:hidden}.bar-track i{display:block;height:100%;border-radius:99px;background:#f36ca7}.foot{margin-top:24px;padding-top:10px;border-top:1px solid #f1e7ee;color:#9994a4;font-size:9px}.no-data{padding:14px;color:#77758e;font-size:11px}@media(max-width:700px){.report{padding:0 14px}.metrics{grid-template-columns:repeat(2,1fr)}.top{gap:10px}.top h1{font-size:25px}.print{font-size:10px}}@media print{@page{size:A4 landscape;margin:12mm}body{background:#fff;font-size:10px}.report{max-width:none;margin:0;padding:0}.print{display:none}.notice{background:#f4f8fb}.metrics{gap:8px}.metric{padding:9px}.metric strong{font-size:18px}section{break-inside:avoid}table{font-size:8px}th,td{padding:5px 6px}.activity-register{break-before:page}.foot{position:static}}' +
    '</style></head><body><main class="report"><header class="top"><div><div class="brand">SPORT BUDDY · ADMIN REPORT</div><h1>Sports Activity Report</h1><div class="meta">Generated ' + escapeHTML(generatedAt) + ' · Reporting date ' + escapeHTML(dateLabel(today, { day: "numeric", month: "long", year: "numeric" })) + '</div></div><button class="print" onclick="window.print()">Print / Save as PDF</button></header>' +
    '<div class="notice">' + (activitiesFromSupabase ? "This report was generated from live Supabase activities and their sign-ups." : "This report uses fictional sample records from the browser preview.") + '</div>' +
    '<div class="metrics"><div class="metric"><span>Total activities</span><strong>' + activities.length + '</strong><small>' + (activitiesFromSupabase ? "Live Supabase records" : "Sample records") + '</small></div><div class="metric"><span>Players joined</span><strong>' + totalPlayers.toLocaleString("en-MY") + '</strong><small>Across activities</small></div><div class="metric"><span>Upcoming</span><strong>' + upcomingCount + '</strong><small>From reporting date onward</small></div><div class="metric"><span>Average players</span><strong>' + (activities.length ? (totalPlayers / activities.length).toFixed(1) : "0") + '</strong><small>Per activity</small></div></div>' +
    '<section><h2>Activity summary by sport</h2><p class="sub">Activity count, player participation, and share of the current activity dataset.</p><table><thead><tr><th>SPORT</th><th>ACTIVITIES</th><th>PLAYERS JOINED</th><th>SHARE</th><th>VISUAL</th></tr></thead><tbody>' + (sportRows || '<tr><td class="no-data" colspan="5">No activity records found.</td></tr>') + '</tbody></table></section>' +
    '<section><h2>Most active locations</h2><p class="sub">Locations ranked by number of activities.</p><table><thead><tr><th>RANK</th><th>LOCATION</th><th>ACTIVITIES</th></tr></thead><tbody>' + (locationRows || '<tr><td class="no-data" colspan="3">No location records found.</td></tr>') + '</tbody></table></section>' +
    '<section class="activity-register"><h2>Activity register</h2><p class="sub">' + activities.length + ' records · ' + completedCount + ' before the reporting date and ' + upcomingCount + ' upcoming.</p><table><thead><tr><th>ACTIVITY</th><th>SPORT</th><th>DATE</th><th>TIME</th><th>LOCATION</th><th>PLAYERS</th><th>STATUS</th></tr></thead><tbody>' + (activityRows || '<tr><td class="no-data" colspan="7">No activity records found.</td></tr>') + '</tbody></table></section>' +
    '<footer class="foot">Sport Buddy · Automatically generated admin report · ' + (activitiesFromSupabase ? "Data loaded from Supabase." : "Sample data is for prototype demonstration only.") + '</footer></main><script>window.addEventListener("load",function(){setTimeout(function(){window.print()},350)});</script></body></html>';
  const reportWindow = window.open("", "_blank");
  if (!reportWindow) {
    const url = URL.createObjectURL(new Blob([html], { type: "text/html;charset=utf-8" }));
    const link = document.createElement("a"); link.href = url; link.download = "sport-buddy-activity-report.html"; link.click();
    setTimeout(function () { URL.revokeObjectURL(url); }, 60000);
    toastMessage("Popup blocked. Downloaded a printable HTML report instead.");
    return;
  }
  reportWindow.document.open();
  reportWindow.document.write(html);
  reportWindow.document.close();
  toastMessage("Your activity report is ready to print or save as PDF.");
}

document.querySelectorAll("[data-view]").forEach(function (button) { button.addEventListener("click", function () { navigate(button.dataset.view); }); });
document.querySelectorAll("[data-view-link]").forEach(function (link) { link.addEventListener("click", function (event) { event.preventDefault(); navigate(link.dataset.viewLink); }); });
document.querySelector("#open-create").addEventListener("click", function () { openActivity(null); });
document.querySelector("#close-modal").addEventListener("click", closeActivity);
document.querySelector("#cancel-modal").addEventListener("click", closeActivity);
document.querySelector("#editor-close").addEventListener("click", closeEditor);
document.querySelector("#menu-toggle").addEventListener("click", function () {
  const side = document.querySelector("#sidebar"), open = side.classList.toggle("open");
  document.querySelector("#menu-toggle").setAttribute("aria-expanded", String(open));
});
activityForm.addEventListener("submit", async function (event) {
  event.preventDefault();
  const d = new FormData(activityForm), input = {
    name: String(d.get("name")).trim(),
    sport: String(d.get("sport")),
    location: String(d.get("location")).trim(),
    date: String(d.get("date")),
    time: String(d.get("time")),
    maxPlayers: Number(d.get("maxPlayers")),
    status: String(d.get("status")),
  };
  const editing = Boolean(editId);
  const sport = categories.find(function (item) { return item.name === input.sport && item.active; });
  if (!sport) { toastMessage("Choose one of the active sports categories."); return; }
  const startsAt = new Date(input.date + "T" + input.time);
  if (Number.isNaN(startsAt.valueOf())) { toastMessage("Choose a valid activity date and time."); return; }
  const payload = {
    title: input.name,
    sport_id: Number(sport.id),
    location: input.location,
    starts_at: startsAt.toISOString(),
    max_players: input.maxPlayers,
    status: input.status,
  };
  if (!editing) payload.created_by = currentAdminUserId;
  const submit = activityForm.querySelector('[type="submit"]');
  submit.disabled = true;
  submit.textContent = editing ? "Saving…" : "Creating…";
  const result = editing
    ? await supabase.from("activities").update(payload).eq("id", Number(editId))
    : await supabase.from("activities").insert(payload);
  submit.disabled = false;
  submit.innerHTML = editing ? 'Save changes <span aria-hidden="true">→</span>' : 'Save activity <span aria-hidden="true">→</span>';
  if (result.error) { toastMessage("Could not save this activity to Supabase: " + result.error.message); return; }
  await loadActivitiesFromSupabase();
  activityForm.reset();
  closeActivity();
  renderView();
  toastMessage(editing ? "Activity updated in Supabase." : "Activity created in Supabase.");
});
dynamic.addEventListener("click", function (event) {
  const button = event.target.closest("[data-action]");
  if (button) { action(button.dataset.action, button.dataset.id); return; }
  const tab = event.target.closest("[data-photo-filter]");
  if (tab) { photoTab = tab.dataset.photoFilter; renderView(); }
});
dynamic.addEventListener("input", function (event) {
  if (event.target.id === "screen-activity-search") { activityQuery = event.target.value; updateActivityPage(); }
  if (event.target.id === "user-search") { userQuery = event.target.value; updateUsersPage(); }
});
dynamic.addEventListener("change", function (event) {
  if (event.target.id === "sport-filter" || event.target.id === "status-filter") {
    activitySport = document.querySelector("#sport-filter").value; activityStatus = document.querySelector("#status-filter").value; updateActivityPage();
  }
});
dynamic.addEventListener("submit", function (event) {
  if (event.target.id !== "sport-form") return;
  event.preventDefault();
  const d = new FormData(event.target), id = event.target.dataset.id;
  const input = { name: String(d.get("name")).trim(), icon: String(d.get("icon")).trim(), group: String(d.get("group")), description: String(d.get("description")).trim(), active: true };
  if (id) {
    const oldName = categories.find(function (s) { return s.id === id; })?.name;
    categories = categories.map(function (s) { return s.id === id ? Object.assign({}, s, input) : s; });
    if (oldName && oldName !== input.name) {
      activities = activities.map(function (a) { return a.sport === oldName ? Object.assign({}, a, { sport: input.name }) : a; });
      save(STORAGE.activities, activities);
    }
  }
  else categories.push(Object.assign({ id: "sport-" + Date.now() }, input));
  save(STORAGE.sports, categories); closeEditor(); renderView(); toastMessage("Sports category saved in the browser preview.");
});
editorBody.addEventListener("click", function (event) { if (event.target.closest('[data-action="close-editor"]')) closeEditor(); });
search.addEventListener("input", updateDashboard);
document.querySelector("#filter-button").addEventListener("click", function () {
  const options = ["All", "Draft", "Open", "Full"];
  dashboardStatus = options[(options.indexOf(dashboardStatus) + 1) % options.length];
  document.querySelector("#filter-button").innerHTML = '<span aria-hidden="true">☷</span> ' + (dashboardStatus === "All" ? "Filter" : dashboardStatus);
  updateDashboard();
});
activityRows.addEventListener("click", function (event) {
  const button = event.target.closest('[data-action="edit-activity"]');
  if (button) action("edit-activity", button.dataset.id);
});
activityModal.addEventListener("click", function (event) { if (event.target === activityModal) closeActivity(); });
editorModal.addEventListener("click", function (event) { if (event.target === editorModal) closeEditor(); });
document.addEventListener("keydown", function (event) {
  if (event.key === "Escape") { if (!activityModal.hidden) closeActivity(); if (!editorModal.hidden) closeEditor(); }
});
setDate();
renderView();
