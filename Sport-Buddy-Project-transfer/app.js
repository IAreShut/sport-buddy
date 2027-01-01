import { isSupabaseConfigured, supabase } from "./supabase-client.js";
import { state } from "./src/state.js";
import {
  deleteActivityRecord,
  deletePhotoRecord,
  loadActivities,
  loadAllData,
  loadPhotos,
  loadSports,
  loadUsers,
  loadVenues,
  resetDemoData,
  saveActivityRecord,
  saveSportRecord,
  saveVenueRecord,
  setActivityApprovalStatus,
  toggleSportActive,
  toggleUserSuspension,
  toggleVenueActive,
} from "./src/api.js";
import { dateOffset, escapeHTML, getInitials, toastMessage } from "./src/utils.js";
import { updateDashboard } from "./src/views/dashboard.js";
import { renderActivitiesPage, updateActivityPage } from "./src/views/activities.js";
import { renderSportsPage } from "./src/views/sports.js";
import { renderVenuesPage, updateVenuesPage } from "./src/views/venues.js";
import { renderUsersPage, updateUsersPage } from "./src/views/users.js";
import { renderPhotosPage } from "./src/views/photos.js";
import { exportActivitiesCSV, generateActivityReport, renderReportsPage } from "./src/views/reports.js";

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
const demoLoginButton = document.querySelector("#enter-demo-mode");
const resetDemoButton = document.querySelector("#reset-demo-data");
const dynamic = document.querySelector("#dynamic-view");
const search = document.querySelector("#activity-search");
const activityModal = document.querySelector("#modal-backdrop");
const activityForm = document.querySelector("#activity-form");
const editorModal = document.querySelector("#editor-backdrop");
const editorBody = document.querySelector("#editor-content");
const activityRows = document.querySelector("#activity-rows");
const THEME_KEY = "sb_admin_theme";
const themeColorMeta = document.querySelector('meta[name="theme-color"]');

function currentTheme() {
  const explicit = document.documentElement.dataset.theme;
  if (explicit === "dark" || explicit === "light") return explicit;
  return window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light";
}

function syncThemeControls(theme) {
  const isDark = theme === "dark";
  document.querySelectorAll("#theme-toggle, #login-theme-toggle").forEach((btn) => {
    btn.setAttribute("aria-pressed", String(isDark));
    btn.setAttribute("aria-label", isDark ? "Switch to light mode" : "Switch to dark mode");
  });
  if (themeColorMeta) {
    themeColorMeta.setAttribute("content", isDark ? "#1b1830" : "#fff8fb");
  }
}

function initTheme() {
  let saved = null;
  try {
    saved = localStorage.getItem(THEME_KEY);
  } catch {
    saved = null;
  }
  if (saved === "dark" || saved === "light") {
    document.documentElement.dataset.theme = saved;
  }
  syncThemeControls(currentTheme());
}

function toggleTheme() {
  const next = currentTheme() === "dark" ? "light" : "dark";
  document.documentElement.dataset.theme = next;
  try {
    localStorage.setItem(THEME_KEY, next);
  } catch {
    // Ignore storage errors in restricted browsing modes.
  }
  syncThemeControls(next);
}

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
  if (demoLoginButton) demoLoginButton.hidden = true;
  document.querySelector("#login-title").textContent = "Set a new password";
}

function returnToLogin(message) {
  resetPanel.hidden = true;
  loginForm.hidden = false;
  loginOptions.hidden = false;
  backToLogin.hidden = true;
  if (demoLoginButton) demoLoginButton.hidden = isSupabaseConfigured;
  document.querySelector("#login-title").textContent = "Welcome back";
  resetMessage.hidden = true;
  loginScreen.hidden = false;
  adminApp.hidden = true;
  if (message) showLoginMessage(message);
}

function setAdminName(name) {
  const displayName = name || "Sport Buddy Admin";
  state.currentAdminName = displayName;
  const initials = getInitials(displayName);
  document.querySelector("#admin-name").textContent = displayName;
  document.querySelector("#sidebar-admin-name").textContent = displayName;
  document.querySelector("#sidebar-avatar").textContent = initials;
  document.querySelector("#top-avatar").textContent = initials;
}

function setDate() {
  const now = new Date();
  document.querySelector("#today-label").textContent = new Intl.DateTimeFormat("en-MY", {
    day: "numeric",
    month: "short",
    year: "numeric",
  }).format(now);
  document.querySelector("#welcome-date").textContent = new Intl.DateTimeFormat("en-MY", {
    weekday: "long",
    day: "numeric",
    month: "long",
    year: "numeric",
  }).format(now);
  document.querySelector("#greeting").textContent =
    now.getHours() < 12 ? "Good morning" : now.getHours() < 18 ? "Good afternoon" : "Good evening";
}

function updateBreadcrumb() {
  const labels = {
    dashboard: "Overview",
    activities: "Activities",
    sports: "Sports categories",
    venues: "Venues",
    users: "Users",
    photos: "Photo feed",
    reports: "Reports",
  };
  const strong = document.querySelector(".breadcrumb strong");
  if (strong) strong.textContent = labels[state.view] || "Overview";
}

function renderView() {
  dashboard.hidden = state.view !== "dashboard";
  dynamic.hidden = state.view === "dashboard";
  updateBreadcrumb();
  document.querySelectorAll("[data-view]").forEach((btn) => {
    const active = btn.dataset.view === state.view;
    btn.classList.toggle("active", active);
    if (active) btn.setAttribute("aria-current", "page");
    else btn.removeAttribute("aria-current");
  });

  if (resetDemoButton) {
    resetDemoButton.hidden = state.mode !== "demo";
  }

  if (state.view === "dashboard") {
    updateDashboard();
    return;
  }

  const pages = {
    activities: renderActivitiesPage,
    sports: renderSportsPage,
    venues: renderVenuesPage,
    users: renderUsersPage,
    photos: renderPhotosPage,
    reports: renderReportsPage,
  };
  dynamic.innerHTML = pages[state.view]();

  if (state.view === "activities") {
    document.querySelector("#screen-activity-search").value = state.activityQuery;
    document.querySelector("#sport-filter").value = state.activitySport;
    document.querySelector("#status-filter").value = state.activityStatus;
    updateActivityPage();
  }
  if (state.view === "venues") {
    document.querySelector("#venue-search").value = state.venueQuery;
    document.querySelector("#venue-sport-filter").value = state.venueSport;
    document.querySelector("#venue-status-filter").value = state.venueFilter;
    updateVenuesPage();
  }
  if (state.view === "users") {
    document.querySelector("#user-search").value = state.userQuery;
    document.querySelector("#user-status-filter").value = state.userStatusFilter;
    updateUsersPage();
  }
}

async function navigate(next) {
  state.view = next;
  if (state.mode === "live") {
    if (next === "dashboard") await loadAllData();
    if (next === "sports") {
      await loadSports();
      await loadActivities();
    }
    if (next === "venues") await loadVenues();
    if (next === "activities") {
      await loadVenues();
      await loadActivities();
    }
    if (next === "users") await loadUsers();
    if (next === "photos") await loadPhotos();
    if (next === "reports") await loadAllData();
  }
  renderView();
  document.querySelector("#sidebar").classList.remove("open");
  document.querySelector("#menu-toggle").setAttribute("aria-expanded", "false");
  window.scrollTo({ top: 0, behavior: "smooth" });
}

async function enterDemoMode() {
  state.mode = "demo";
  state.currentAdminUserId = "demo-admin";
  await loadAllData();
  setAdminName("Demo Admin");
  renderView();
  loginScreen.hidden = true;
  adminApp.hidden = false;
  toastMessage("Demo mode enabled (local browser storage only).");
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
  state.mode = "live";
  state.currentAdminUserId = session.user.id;
  await loadAllData();
  setAdminName(profile.full_name);
  renderView();
  loginScreen.hidden = true;
  adminApp.hidden = false;
  window.scrollTo(0, 0);
}

function populateVenuePresets(sportName, currentLocation) {
  const presetSelect = activityForm.elements.venuePreset;
  if (!presetSelect) return;
  const activeVenues = state.venues.filter((v) => v.active);
  const matching = sportName ? activeVenues.filter((v) => v.sport === sportName) : activeVenues;
  const others = sportName ? activeVenues.filter((v) => v.sport !== sportName) : [];
  const optionHTML = (v) =>
    '<option value="' + escapeHTML(v.id) + '">' + escapeHTML(v.name + (v.area ? " — " + v.area : "")) + "</option>";

  let html = '<option value="">Custom venue</option>';
  if (matching.length) {
    html += '<optgroup label="' + escapeHTML(sportName ? sportName + " venues" : "All venues") + '">' + matching.map(optionHTML).join("") + "</optgroup>";
  }
  if (others.length) {
    html += '<optgroup label="Other sports">' + others.map(optionHTML).join("") + "</optgroup>";
  }
  presetSelect.innerHTML = html;
  const matched = activeVenues.find((v) => v.name === currentLocation && (!sportName || v.sport === sportName))
    || activeVenues.find((v) => v.name === currentLocation);
  presetSelect.value = matched ? matched.id : "";
}

function openActivity(item) {
  state.editId = item ? item.id : null;
  document.querySelector("#modal-title").textContent = item ? "Edit activity" : "Create an activity";
  activityForm.querySelector('[type="submit"]').innerHTML = item
    ? 'Save changes <span aria-hidden="true">→</span>'
    : 'Save activity <span aria-hidden="true">→</span>';
  activityForm.elements.name.value = item ? item.name : "";
  const previousSport = item ? item.sport : "";
  activityForm.elements.sport.innerHTML =
    '<option value="">Choose a sport</option>' +
    state.categories
      .filter((sport) => sport.active || sport.name === previousSport)
      .map((sport) => "<option>" + escapeHTML(sport.name) + "</option>")
      .join("");
  activityForm.elements.sport.value = item ? item.sport : "";
  populateVenuePresets(activityForm.elements.sport.value, item ? item.location : "");
  activityForm.elements.location.value = item ? item.location : "";
  activityForm.elements.latitude.value = item && item.latitude != null ? item.latitude : "";
  activityForm.elements.longitude.value = item && item.longitude != null ? item.longitude : "";
  activityForm.elements.description.value = item ? (item.description || "") : "";
  activityForm.elements.date.value = item ? item.date : dateOffset(1);
  activityForm.elements.time.value = item ? item.time : "18:00";
  activityForm.elements.maxPlayers.value = item ? item.maxPlayers : 12;
  activityForm.elements.status.value = item ? item.status.toLowerCase() : "open";
  const formNote = activityForm.querySelector(".form-note");
  if (formNote) {
    formNote.textContent =
      state.mode === "live"
        ? "Activities are saved to Supabase. Player counts come from activity sign-ups."
        : "Demo mode: activities are saved locally in this browser.";
  }
  activityModal.hidden = false;
  document.body.style.overflow = "hidden";
  activityForm.elements.name.focus();
}

function closeActivity() {
  activityModal.hidden = true;
  document.body.style.overflow = "";
  document.querySelector("#open-create")?.focus();
  state.editId = null;
}

function openEditor(title, html) {
  document.querySelector("#editor-title").textContent = title;
  editorBody.innerHTML = html;
  editorModal.hidden = false;
  document.body.style.overflow = "hidden";
  editorBody.querySelector("input")?.focus();
}

function closeEditor() {
  editorModal.hidden = true;
  document.body.style.overflow = "";
}

function openSportEditor(sport) {
  const target = sport || { id: "", name: "", icon: "🏅", group: "Racquet sports", description: "" };
  const isLive = state.mode === "live";
  const groupOptions = ["Racquet sports", "Team sports", "Fitness", "Other"]
    .map((g) => "<option " + (target.group === g ? "selected" : "") + ">" + g + "</option>")
    .join("");
  const extraFields = isLive
    ? '<p class="form-note">Saved to Supabase (name, slug, and active state). Icons match defaults by slug.</p>'
    : '<div class="form-row"><label class="field-label">Icon or emoji<input name="icon" required maxlength="4" value="' + escapeHTML(target.icon) + '"></label>' +
      '<label class="field-label">Group<select name="group">' + groupOptions + "</select></label></div>" +
      '<label class="field-label">Short description<input name="description" maxlength="80" value="' + escapeHTML(target.description) + '" placeholder="A short note for players"></label>';

  openEditor(
    target.id ? "Edit sports category" : "Add sports category",
    '<form id="sport-form" data-id="' + escapeHTML(target.id) + '">' +
      '<label class="field-label">Sport name<input name="name" required maxlength="28" value="' + escapeHTML(target.name) + '" placeholder="e.g. Badminton"></label>' +
      extraFields +
      '<div class="modal-actions"><button class="secondary-button" type="button" data-action="close-editor">Cancel</button>' +
      '<button class="primary-button" type="submit">Save category <span>→</span></button></div></form>',
  );
}

function openVenueEditor(venue) {
  const target = venue || { id: "", name: "", area: "", region: "Klang Valley", sport: state.categories[0]?.name || "", latitude: "", longitude: "" };
  const sportOpts = state.categories
    .map((s) => '<option value="' + escapeHTML(s.name) + '"' + (target.sport === s.name ? " selected" : "") + ">" + escapeHTML(s.name) + "</option>")
    .join("");
  const regionOpts = ["Klang Valley", "Melaka", "Other"]
    .map((r) => "<option" + (target.region === r ? " selected" : "") + ">" + r + "</option>")
    .join("");

  openEditor(
    target.id ? "Edit venue" : "Add venue",
    '<form id="venue-form" data-id="' + escapeHTML(target.id) + '">' +
      '<label class="field-label">Venue name<input name="name" required maxlength="80" value="' + escapeHTML(target.name) + '" placeholder="e.g. City Padel KL"></label>' +
      '<div class="form-row"><label class="field-label">Sport<select name="sport" required>' + sportOpts + "</select></label>" +
      '<label class="field-label">Region<select name="region">' + regionOpts + "</select></label></div>" +
      '<label class="field-label">Area / neighbourhood<input name="area" maxlength="80" value="' + escapeHTML(target.area) + '" placeholder="e.g. KLCC, Kuala Lumpur"></label>' +
      '<div class="form-row"><label class="field-label">Latitude (optional)<input name="latitude" type="number" step="any" min="-90" max="90" value="' + escapeHTML(target.latitude ?? "") + '" placeholder="e.g. 3.1578"></label>' +
      '<label class="field-label">Longitude (optional)<input name="longitude" type="number" step="any" min="-180" max="180" value="' + escapeHTML(target.longitude ?? "") + '" placeholder="e.g. 101.7135"></label></div>' +
      '<p class="form-note">Leave coordinates blank if not verified yet. Paste exact Google Maps coords so pins appear on the mobile Map tab.</p>' +
      '<div class="modal-actions"><button class="secondary-button" type="button" data-action="close-editor">Cancel</button>' +
      '<button class="primary-button" type="submit">Save venue</button></div></form>',
  );
}

async function handleAction(name, id) {
  if (name === "create-venue") {
    openVenueEditor(null);
    return;
  }
  if (name === "edit-venue") {
    const item = state.venues.find((v) => v.id === id);
    if (item) openVenueEditor(item);
    return;
  }
  if (name === "toggle-venue") {
    const { error, item } = await toggleVenueActive(id);
    if (error) {
      toastMessage("Could not update venue: " + error);
      return;
    }
    renderView();
    toastMessage(item.name + (item.active ? " restored." : " archived."));
    return;
  }
  if (name === "create-activity") {
    openActivity(null);
    return;
  }
  if (name === "edit-activity") {
    const item = state.activities.find((a) => a.id === id);
    if (item) openActivity(item);
    return;
  }
  if (name === "delete-activity") {
    const item = state.activities.find((a) => a.id === id);
    if (!item) return;
    const msg =
      state.mode === "live"
        ? "Remove “" + item.name + "” from Supabase? Its participant sign-ups will also be deleted."
        : "Remove “" + item.name + "” from demo data?";
    if (!confirm(msg)) return;
    const { error } = await deleteActivityRecord(id);
    if (error) {
      toastMessage("Could not remove activity: " + error);
      return;
    }
    renderView();
    toastMessage(state.mode === "live" ? "Activity removed from Supabase." : "Activity removed.");
    return;
  }
  if (name === "create-sport") {
    openSportEditor(null);
    return;
  }
  if (name === "edit-sport") {
    const item = state.categories.find((s) => s.id === id);
    if (item) openSportEditor(item);
    return;
  }
  if (name === "toggle-sport") {
    const { error, item } = await toggleSportActive(id);
    if (error) {
      toastMessage("Could not update category: " + error);
      return;
    }
    renderView();
    toastMessage(item.name + (item.active ? " restored." : " archived."));
    return;
  }
  if (name === "toggle-user") {
    const { error, item } = await toggleUserSuspension(id);
    if (error) {
      toastMessage("Could not update user: " + error);
      return;
    }
    renderView();
    toastMessage(item.name + " is now " + item.status.toLowerCase() + ".");
    return;
  }
  if (name === "approve-activity" || name === "reject-activity") {
    const nextStatus = name === "approve-activity" ? "open" : "rejected";
    const { error } = await setActivityApprovalStatus(id, nextStatus);
    if (error) {
      toastMessage("Could not update activity status: " + error);
      return;
    }
    renderView();
    updateDashboard();
    toastMessage(nextStatus === "open" ? "Activity approved and opened." : "Activity rejected.");
    return;
  }
  if (name === "delete-photo") {
    const item = state.photos.find((p) => p.id === id);
    if (!item) return;
    if (!confirm("Remove this photo from the community feed?")) return;
    const { error } = await deletePhotoRecord(id);
    if (error) {
      toastMessage("Could not remove photo: " + error);
      return;
    }
    renderView();
    toastMessage("Photo removed.");
    return;
  }
  if (name === "export-csv") {
    exportActivitiesCSV();
    return;
  }
  if (name === "generate-report") {
    generateActivityReport();
  }
}

loginForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  loginMessage.hidden = true;
  if (!isSupabaseConfigured) {
    showLoginMessage("Supabase connection details are not set up yet. Add them to .env.local or use Demo Mode below.");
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
    showLoginMessage(
      error.message === "Invalid login credentials"
        ? "Email or password is incorrect. If you have not set a password yet, request a password recovery email."
        : error.message,
    );
    return;
  }
  await showAuthorizedAdmin(data.session);
});

if (demoLoginButton) {
  demoLoginButton.hidden = isSupabaseConfigured;
  demoLoginButton.addEventListener("click", enterDemoMode);
}

if (resetDemoButton) {
  resetDemoButton.addEventListener("click", () => {
    if (state.mode !== "demo") return;
    resetDemoData();
    renderView();
    toastMessage("Demo data reset to defaults.");
  });
}

document.querySelector("#show-password").addEventListener("change", (event) => {
  document.querySelector("#login-password").type = event.target.checked ? "text" : "password";
});

document.querySelector("#forgot-password").addEventListener("click", (event) => {
  event.preventDefault();
  if (!isSupabaseConfigured) {
    showLoginMessage("Connect Supabase first to request a password recovery email.");
    return;
  }
  const email = String(loginForm.elements.email.value).trim();
  if (!email) {
    showLoginMessage("Enter your email address first, then choose Forgot password again.");
    loginForm.elements.email.focus();
    return;
  }
  supabase.auth
    .resetPasswordForEmail(email, { redirectTo: window.location.origin + window.location.pathname })
    .then(({ error }) => {
      if (error) {
        const rateLimited = /rate limit|over_email_send_rate_limit/i.test(error.message + " " + (error.code || ""));
        showLoginMessage(
          rateLimited
            ? "Supabase’s built-in email service allows only two Auth emails per hour. Check your inbox and spam folder, or try again later."
            : error.message,
        );
        return;
      }
      showLoginMessage("If this email belongs to an account, Supabase will send a password recovery link.");
    });
});

resetForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  const password = String(resetForm.elements.password.value);
  const confirmPassword = String(resetForm.elements.confirmPassword.value);
  if (password.length < 8) {
    showResetMessage("Use at least 8 characters for your password.", true);
    return;
  }
  if (password !== confirmPassword) {
    showResetMessage("The passwords do not match.", true);
    return;
  }
  if (!supabase) {
    showResetMessage("Supabase is not configured yet.", true);
    return;
  }
  const submit = resetForm.querySelector('[type="submit"]');
  submit.disabled = true;
  submit.innerHTML = "Saving…";
  const { error } = await supabase.auth.updateUser({ password });
  submit.disabled = false;
  submit.innerHTML = 'Save new password <span aria-hidden="true">→</span>';
  if (error) {
    showResetMessage(error.message, true);
    return;
  }
  await supabase.auth.signOut();
  history.replaceState(null, "", window.location.pathname);
  resetForm.reset();
  returnToLogin("Your password has been updated. Sign in with your new password.");
});

backToLogin.addEventListener("click", () => returnToLogin());
document.querySelector("#sign-out").addEventListener("click", async () => {
  if (supabase && state.mode === "live") await supabase.auth.signOut();
  state.currentAdminUserId = null;
  returnToLogin("You have signed out.");
});

document.querySelectorAll("[data-view]").forEach((btn) =>
  btn.addEventListener("click", () => navigate(btn.dataset.view)),
);
document.querySelectorAll("[data-view-link]").forEach((link) =>
  link.addEventListener("click", (event) => {
    event.preventDefault();
    navigate(link.dataset.viewLink);
  }),
);
document.querySelector("#open-create").addEventListener("click", () => openActivity(null));
document.querySelector("#close-modal").addEventListener("click", closeActivity);
document.querySelector("#cancel-modal").addEventListener("click", closeActivity);
document.querySelector("#editor-close").addEventListener("click", closeEditor);
document.querySelector("#menu-toggle").addEventListener("click", (event) => {
  event.stopPropagation();
  const side = document.querySelector("#sidebar");
  const open = side.classList.toggle("open");
  document.querySelector("#menu-toggle").setAttribute("aria-expanded", String(open));
});
document.addEventListener("click", (event) => {
  const side = document.querySelector("#sidebar");
  if (!side?.classList.contains("open")) return;
  if (!event.target.closest("#sidebar") && !event.target.closest("#menu-toggle")) {
    side.classList.remove("open");
    document.querySelector("#menu-toggle").setAttribute("aria-expanded", "false");
  }
});
document.querySelectorAll("#theme-toggle, #login-theme-toggle").forEach((btn) =>
  btn.addEventListener("click", toggleTheme),
);
document.querySelector("#notification-button")?.addEventListener("click", () => {
  state.activityStatus = state.activities.some((a) => a.status === "Pending") ? "Pending" : "All";
  navigate("activities");
});
document.querySelector("#view-sports-btn")?.addEventListener("click", () => navigate("sports"));
document.querySelector("#view-activities-btn")?.addEventListener("click", () => navigate("activities"));

activityForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  const d = new FormData(activityForm);
  const input = {
    name: String(d.get("name")).trim(),
    sport: String(d.get("sport")),
    location: String(d.get("location")).trim(),
    latitude: String(d.get("latitude") || "").trim(),
    longitude: String(d.get("longitude") || "").trim(),
    description: String(d.get("description") || "").trim(),
    date: String(d.get("date")),
    time: String(d.get("time")),
    maxPlayers: Number(d.get("maxPlayers")),
    status: String(d.get("status")),
  };
  const editing = Boolean(state.editId);
  const submit = activityForm.querySelector('[type="submit"]');
  submit.disabled = true;
  submit.textContent = editing ? "Saving…" : "Creating…";
  const { error } = await saveActivityRecord(state.editId, input);
  submit.disabled = false;
  submit.innerHTML = editing
    ? 'Save changes <span aria-hidden="true">→</span>'
    : 'Save activity <span aria-hidden="true">→</span>';
  if (error) {
    toastMessage("Could not save activity: " + error);
    return;
  }
  activityForm.reset();
  closeActivity();
  renderView();
  toastMessage(editing ? "Activity updated." : "Activity created.");
});

activityForm.elements.sport?.addEventListener("change", (event) => {
  populateVenuePresets(event.target.value, activityForm.elements.location.value);
});

activityForm.elements.venuePreset?.addEventListener("change", (event) => {
  const preset = state.venues.find((v) => v.id === event.target.value);
  if (!preset) return;
  activityForm.elements.location.value = preset.name;
  activityForm.elements.latitude.value = preset.latitude != null ? preset.latitude : "";
  activityForm.elements.longitude.value = preset.longitude != null ? preset.longitude : "";
});

dynamic.addEventListener("click", (event) => {
  const button = event.target.closest("[data-action]");
  if (button) {
    handleAction(button.dataset.action, button.dataset.id);
  }
});

dynamic.addEventListener("input", (event) => {
  if (event.target.id === "screen-activity-search") {
    state.activityQuery = event.target.value;
    updateActivityPage();
  }
  if (event.target.id === "venue-search") {
    state.venueQuery = event.target.value;
    updateVenuesPage();
  }
  if (event.target.id === "user-search") {
    state.userQuery = event.target.value;
    updateUsersPage();
  }
});

dynamic.addEventListener("change", (event) => {
  if (event.target.id === "sport-filter" || event.target.id === "status-filter") {
    state.activitySport = document.querySelector("#sport-filter").value;
    state.activityStatus = document.querySelector("#status-filter").value;
    updateActivityPage();
  }
  if (event.target.id === "venue-sport-filter" || event.target.id === "venue-status-filter") {
    state.venueSport = document.querySelector("#venue-sport-filter").value;
    state.venueFilter = document.querySelector("#venue-status-filter").value;
    updateVenuesPage();
  }
  if (event.target.id === "user-status-filter") {
    state.userStatusFilter = event.target.value;
    updateUsersPage();
  }
});

editorBody.addEventListener("submit", async (event) => {
  if (event.target.id === "venue-form") {
    event.preventDefault();
    const d = new FormData(event.target);
    const id = event.target.dataset.id || null;
    const input = {
      name: String(d.get("name") || "").trim(),
      sport: String(d.get("sport") || ""),
      region: String(d.get("region") || "Klang Valley"),
      area: String(d.get("area") || "").trim(),
      latitude: String(d.get("latitude") || "").trim(),
      longitude: String(d.get("longitude") || "").trim(),
    };
    const { error } = await saveVenueRecord(id, input);
    if (error) {
      toastMessage("Could not save venue: " + error);
      return;
    }
    closeEditor();
    renderView();
    toastMessage(id ? "Venue updated." : "Venue added.");
    return;
  }
  if (event.target.id !== "sport-form") return;
  event.preventDefault();
  const d = new FormData(event.target);
  const id = event.target.dataset.id || null;
  const input = {
    name: String(d.get("name") || "").trim(),
    icon: String(d.get("icon") || "").trim(),
    group: String(d.get("group") || "Other"),
    description: String(d.get("description") || "").trim(),
  };
  const { error } = await saveSportRecord(id, input);
  if (error) {
    toastMessage("Could not save sports category: " + error);
    return;
  }
  closeEditor();
  renderView();
  toastMessage(id ? "Sports category updated." : "Sports category added.");
});

editorBody.addEventListener("click", (event) => {
  if (event.target.closest('[data-action="close-editor"]')) closeEditor();
});
search.addEventListener("input", updateDashboard);
document.querySelector("#filter-button").addEventListener("click", () => {
  const options = ["All", "Draft", "Open", "Full", "Cancelled", "Completed"];
  state.dashboardStatus = options[(options.indexOf(state.dashboardStatus) + 1) % options.length];
  document.querySelector("#filter-button").innerHTML =
    '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 6h16M7 12h10M10 18h4"/></svg><span>' +
    escapeHTML(state.dashboardStatus === "All" ? "Filter" : state.dashboardStatus) +
    "</span>";
  updateDashboard();
});
activityRows.addEventListener("click", (event) => {
  const button = event.target.closest('[data-action="edit-activity"]');
  if (button) handleAction("edit-activity", button.dataset.id);
});
activityModal.addEventListener("click", (event) => {
  if (event.target === activityModal) closeActivity();
});
editorModal.addEventListener("click", (event) => {
  if (event.target === editorModal) closeEditor();
});
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    const side = document.querySelector("#sidebar");
    if (side?.classList.contains("open")) {
      side.classList.remove("open");
      document.querySelector("#menu-toggle").setAttribute("aria-expanded", "false");
    }
    if (!activityModal.hidden) closeActivity();
    if (!editorModal.hidden) closeEditor();
  }
});

if (!isSupabaseConfigured) {
  showLoginMessage("Supabase is not configured. Use Demo Mode below to preview, or add keys to .env.local.");
}
if (supabase) {
  supabase.auth.onAuthStateChange((event, session) => {
    if (event === "PASSWORD_RECOVERY" || new URLSearchParams(window.location.hash.slice(1)).get("type") === "recovery") {
      showResetForm();
      return;
    }
    if (["INITIAL_SESSION", "SIGNED_IN"].includes(event) && session && state.currentAdminUserId !== session.user.id) {
      setTimeout(() => showAuthorizedAdmin(session), 0);
    }
    if (event === "SIGNED_OUT") {
      state.currentAdminUserId = null;
      loginScreen.hidden = false;
      adminApp.hidden = true;
    }
  });
  supabase.auth.getSession().then(({ data, error }) => {
    if (error) showLoginMessage("Could not restore the Supabase session. Please sign in again.");
    else if (data.session && new URLSearchParams(window.location.hash.slice(1)).get("type") !== "recovery") {
      showAuthorizedAdmin(data.session);
    }
  });
}

initTheme();
setDate();
renderView();
