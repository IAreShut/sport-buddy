import { supabase } from "../supabase-client.js";
import { state } from "./state.js";
import {
  STORAGE_KEYS,
  createDemoActivities,
  createDemoCategories,
  createDemoPhotos,
  createDemoUsers,
  createDemoVenues,
  getSportDefaults,
} from "./demo-data.js";
import { capitalize, localStartFields, readStorage, saveStorage, slugify } from "./utils.js";

const PHOTO_TONES = ["photo-pink", "photo-blue", "photo-lilac", "photo-yellow", "photo-green"];
const STATUS_NAMES = {
  draft: "Draft",
  pending: "Pending",
  open: "Open",
  full: "Full",
  cancelled: "Cancelled",
  completed: "Completed",
  rejected: "Rejected",
};

function persistDemo() {
  saveStorage(STORAGE_KEYS.sports, state.categories);
  saveStorage(STORAGE_KEYS.venues, state.venues);
  saveStorage(STORAGE_KEYS.activities, state.activities);
  saveStorage(STORAGE_KEYS.users, state.users);
  saveStorage(STORAGE_KEYS.photos, state.photos);
}

export function loadDemoData() {
  state.categories = readStorage(STORAGE_KEYS.sports, createDemoCategories());
  state.venues = readStorage(STORAGE_KEYS.venues, createDemoVenues());
  state.activities = readStorage(STORAGE_KEYS.activities, createDemoActivities());
  state.users = readStorage(STORAGE_KEYS.users, createDemoUsers());
  state.photos = readStorage(STORAGE_KEYS.photos, createDemoPhotos());
  state.totalSignups = state.activities.reduce((sum, a) => sum + Number(a.players || 0), 0);
  state.loaded = { categories: true, venues: true, activities: true, users: true, photos: true };
  state.errors = { categories: "", venues: "", activities: "", signups: "", users: "", photos: "" };
  persistDemo();
}

export function resetDemoData() {
  state.categories = createDemoCategories();
  state.venues = createDemoVenues();
  state.activities = createDemoActivities();
  state.users = createDemoUsers();
  state.photos = createDemoPhotos();
  state.totalSignups = state.activities.reduce((sum, a) => sum + Number(a.players || 0), 0);
  persistDemo();
}

export async function loadSports() {
  if (state.mode === "demo") {
    state.categories = readStorage(STORAGE_KEYS.sports, createDemoCategories());
    state.loaded.categories = true;
    state.errors.categories = "";
    return;
  }
  const { data, error } = await supabase
    .from("sports_categories")
    .select("id, name, slug, is_active")
    .order("id", { ascending: true });
  if (error) {
    state.errors.categories = error.message;
    state.categories = [];
    state.loaded.categories = false;
    return;
  }
  state.categories = (data || []).map((row) => {
    const defaults = getSportDefaults(row.slug || row.name);
    return {
      id: String(row.id),
      slug: row.slug || defaults.slug,
      name: row.name,
      icon: defaults.icon,
      group: defaults.group,
      description: defaults.description,
      active: Boolean(row.is_active),
    };
  });
  state.errors.categories = "";
  state.loaded.categories = true;
}

export async function loadActivities() {
  if (state.mode === "demo") {
    state.activities = readStorage(STORAGE_KEYS.activities, createDemoActivities());
    state.totalSignups = state.activities.reduce((sum, a) => sum + Number(a.players || 0), 0);
    state.loaded.activities = true;
    state.errors.activities = "";
    state.errors.signups = "";
    return;
  }
  let activityRes = await supabase
    .from("activities")
    .select("id, title, sport_id, location, starts_at, max_players, status, created_at, description, latitude, longitude")
    .order("starts_at", { ascending: true });
  if (activityRes.error && /column .* does not exist|schema cache/i.test(activityRes.error.message)) {
    activityRes = await supabase
      .from("activities")
      .select("id, title, sport_id, location, starts_at, max_players, status, created_at")
      .order("starts_at", { ascending: true });
  }
  const { data, error } = activityRes;
  if (error) {
    state.errors.activities = error.message;
    state.activities = [];
    state.totalSignups = 0;
    state.loaded.activities = false;
    return;
  }
  const { data: signupRows, error: signupError } = await supabase
    .from("activity_signups")
    .select("activity_id")
    .eq("status", "joined");
  const signupCounts = new Map();
  let totalJoined = 0;
  (signupRows || []).forEach((row) => {
    const key = String(row.activity_id);
    signupCounts.set(key, (signupCounts.get(key) || 0) + 1);
    totalJoined += 1;
  });
  state.totalSignups = totalJoined;
  state.errors.signups = signupError ? signupError.message : "";
  state.activities = (data || []).map((row) => {
    const start = localStartFields(row.starts_at);
    const sport = state.categories.find((item) => String(item.id) === String(row.sport_id));
    return {
      id: String(row.id),
      sportId: String(row.sport_id),
      name: row.title,
      sport: sport ? sport.name : "Unknown sport",
      location: row.location,
      startsAt: row.starts_at || null,
      date: start.date,
      time: start.time,
      description: row.description || "",
      latitude: row.latitude != null ? Number(row.latitude) : null,
      longitude: row.longitude != null ? Number(row.longitude) : null,
      players: signupCounts.get(String(row.id)) || 0,
      maxPlayers: Number(row.max_players || 0),
      status: STATUS_NAMES[row.status] || "Open",
      createdAt: row.created_at ? row.created_at.slice(0, 10) : start.date,
    };
  });
  state.errors.activities = "";
  state.loaded.activities = true;
}

export async function loadUsers() {
  if (state.mode === "demo") {
    state.users = readStorage(STORAGE_KEYS.users, createDemoUsers());
    state.loaded.users = true;
    state.errors.users = "";
    return;
  }
  let res = await supabase
    .from("profiles")
    .select("id, full_name, email, role, is_suspended, location, skill_level, availability, updated_at")
    .order("full_name", { ascending: true });
  if (res.error && /column .* does not exist/i.test(res.error.message)) {
    res = await supabase
      .from("profiles")
      .select("id, full_name, email, role, is_suspended")
      .order("full_name", { ascending: true });
  }
  if (res.error) {
    state.errors.users = res.error.message;
    state.users = [];
    state.loaded.users = false;
    return;
  }
  state.users = (res.data || []).map((row) => ({
    id: String(row.id),
    name: row.full_name || "Sport Buddy Player",
    email: row.email || "",
    role: row.role || "member",
    isSuspended: Boolean(row.is_suspended),
    status: row.is_suspended ? "Suspended" : "Active",
    location: row.location || "Not set",
    skillLevel: row.skill_level || "Not set",
    availability: row.availability || "Not set",
    updatedAt: row.updated_at ? String(row.updated_at).slice(0, 10) : "",
  }));
  state.errors.users = "";
  state.loaded.users = true;
}

async function resolveSignedPhotoUrls(items) {
  const paths = Array.from(new Set(items.map((item) => item.imagePath).filter(Boolean)));
  if (!paths.length || !supabase) return new Map();
  const urlMap = new Map();
  const { data, error } = await supabase.storage
    .from("activity-photos")
    .createSignedUrls(paths, 3600);
  if (!error && Array.isArray(data)) {
    data.forEach((entry) => {
      if (entry.path && entry.signedUrl) urlMap.set(entry.path, entry.signedUrl);
    });
  }
  return urlMap;
}

export async function loadPhotos() {
  if (state.mode === "demo") {
    state.photos = readStorage(STORAGE_KEYS.photos, createDemoPhotos());
    state.loaded.photos = true;
    state.errors.photos = "";
    return;
  }
  let rows = null;
  const rpcRes = await supabase.rpc("get_photo_feed");
  if (!rpcRes.error && Array.isArray(rpcRes.data)) {
    rows = rpcRes.data;
  } else {
    const fallback = await supabase
      .from("photo_submissions")
      .select("id, user_id, activity_id, caption, image_path, image_url, status, created_at")
      .order("id", { ascending: false });
    if (fallback.error) {
      state.errors.photos = fallback.error.message;
      state.photos = [];
      state.loaded.photos = false;
      return;
    }
    rows = fallback.data || [];
  }
  const mapped = rows.map((row, idx) => {
    const sportObj = state.categories.find((s) => String(s.id) === String(row.sport_id));
    const userObj = state.users.find((u) => String(u.id) === String(row.user_id));
    const activityObj = state.activities.find((a) => String(a.id) === String(row.activity_id));
    const sportName = sportObj ? sportObj.name : activityObj ? activityObj.sport : "Community";
    const status = String(row.status || "approved").toLowerCase();
    return {
      id: String(row.id),
      userId: String(row.user_id || ""),
      user: row.uploader_name || (userObj ? userObj.name : "Sport Buddy Player"),
      activity: row.activity_title || (activityObj ? activityObj.name : "Community photo"),
      sport: sportName,
      icon: getSportDefaults(sportName).icon,
      caption: row.caption || "",
      tone: PHOTO_TONES[idx % PHOTO_TONES.length],
      date: row.created_at ? String(row.created_at).slice(0, 10) : "",
      status,
      imagePath: row.image_path || null,
      signedUrl: row.image_url || null,
    };
  });
  const signedMap = await resolveSignedPhotoUrls(mapped);
  mapped.forEach((item) => {
    if (item.imagePath && signedMap.has(item.imagePath)) {
      item.signedUrl = signedMap.get(item.imagePath);
    }
  });
  state.photos = mapped;
  state.errors.photos = "";
  state.loaded.photos = true;
}

export async function loadAllData() {
  if (state.mode === "demo") {
    loadDemoData();
    return;
  }
  await loadSports();
  await Promise.all([loadVenues(), loadActivities(), loadUsers()]);
  await loadPhotos();
}

export async function saveActivityRecord(editingId, input) {
  const sport = state.categories.find((item) => item.name === input.sport && item.active);
  if (!sport) return { error: "Choose one of the active sports categories." };
  const startsAt = new Date(input.date + "T" + input.time);
  if (Number.isNaN(startsAt.valueOf())) return { error: "Choose a valid activity date and time." };
  if ((input.status === "open" || input.status === "full") && startsAt.getTime() <= Date.now()) {
    return { error: "Open or Full activities must use a future date and time." };
  }
  const lat = input.latitude === "" || input.latitude == null ? null : Number(input.latitude);
  const lng = input.longitude === "" || input.longitude == null ? null : Number(input.longitude);
  if ((lat != null && (Number.isNaN(lat) || lat < -90 || lat > 90)) || (lng != null && (Number.isNaN(lng) || lng < -180 || lng > 180))) {
    return { error: "Enter valid latitude (-90 to 90) and longitude (-180 to 180)." };
  }
  if ((lat == null) !== (lng == null)) {
    return { error: "Provide both latitude and longitude, or leave both blank." };
  }

  if (state.mode === "demo") {
    const record = {
      id: editingId || "demo-" + Date.now(),
      sportId: sport.id,
      name: input.name,
      sport: sport.name,
      location: input.location,
      startsAt: startsAt.toISOString(),
      date: input.date,
      time: input.time,
      description: input.description || "",
      latitude: lat,
      longitude: lng,
      players: editingId ? (state.activities.find((a) => a.id === editingId)?.players || 0) : 0,
      maxPlayers: input.maxPlayers,
      status: capitalize(input.status),
      createdAt: new Date().toISOString().slice(0, 10),
    };
    state.activities = editingId
      ? state.activities.map((a) => (a.id === editingId ? record : a))
      : [...state.activities, record];
    state.totalSignups = state.activities.reduce((sum, a) => sum + Number(a.players || 0), 0);
    saveStorage(STORAGE_KEYS.activities, state.activities);
    return { error: null };
  }

  const basePayload = {
    title: input.name,
    sport_id: Number(sport.id),
    location: input.location,
    starts_at: startsAt.toISOString(),
    max_players: input.maxPlayers,
    status: input.status,
  };
  const payload = {
    ...basePayload,
    description: input.description || "",
    latitude: lat,
    longitude: lng,
  };
  if (!editingId) {
    payload.created_by = state.currentAdminUserId;
    basePayload.created_by = state.currentAdminUserId;
  }
  let result = editingId
    ? await supabase.from("activities").update(payload).eq("id", Number(editingId))
    : await supabase.from("activities").insert(payload);
  if (result.error && /column .* does not exist|schema cache/i.test(result.error.message)) {
    result = editingId
      ? await supabase.from("activities").update(basePayload).eq("id", Number(editingId))
      : await supabase.from("activities").insert(basePayload);
  }
  if (result.error) return { error: result.error.message };
  await loadActivities();
  return { error: null };
}

export async function deleteActivityRecord(id) {
  if (state.mode === "demo") {
    state.activities = state.activities.filter((a) => a.id !== id);
    state.totalSignups = state.activities.reduce((sum, a) => sum + Number(a.players || 0), 0);
    saveStorage(STORAGE_KEYS.activities, state.activities);
    return { error: null };
  }
  const { error } = await supabase.from("activities").delete().eq("id", Number(id));
  if (error) return { error: error.message };
  await loadActivities();
  return { error: null };
}

export async function saveSportRecord(editingId, input) {
  const slug = slugify(input.name);
  if (!input.name || !slug) return { error: "Enter a valid sport name." };
  if (state.mode === "demo") {
    if (editingId) {
      const oldName = state.categories.find((s) => s.id === editingId)?.name;
      state.categories = state.categories.map((s) =>
        s.id === editingId ? { ...s, name: input.name, slug, icon: input.icon || s.icon, group: input.group || s.group, description: input.description } : s,
      );
      if (oldName && oldName !== input.name) {
        state.activities = state.activities.map((a) => (a.sport === oldName ? { ...a, sport: input.name } : a));
        saveStorage(STORAGE_KEYS.activities, state.activities);
      }
    } else {
      state.categories.push({
        id: String(Date.now()),
        slug,
        name: input.name,
        icon: input.icon || "🏅",
        group: input.group || "Other",
        description: input.description || "Community sport.",
        active: true,
      });
    }
    saveStorage(STORAGE_KEYS.sports, state.categories);
    return { error: null };
  }
  const result = editingId
    ? await supabase.from("sports_categories").update({ name: input.name, slug }).eq("id", Number(editingId))
    : await supabase.from("sports_categories").insert({ name: input.name, slug, is_active: true });
  if (result.error) return { error: result.error.message };
  await loadSports();
  return { error: null };
}

export async function toggleSportActive(id) {
  const item = state.categories.find((s) => s.id === id);
  if (!item) return { error: "Category not found." };
  const nextActive = !item.active;
  if (state.mode === "demo") {
    item.active = nextActive;
    saveStorage(STORAGE_KEYS.sports, state.categories);
    return { error: null, item };
  }
  const { error } = await supabase
    .from("sports_categories")
    .update({ is_active: nextActive })
    .eq("id", Number(item.id));
  if (error) return { error: error.message };
  item.active = nextActive;
  return { error: null, item };
}

export async function toggleUserSuspension(id) {
  const item = state.users.find((u) => u.id === id);
  if (!item) return { error: "User not found." };
  if (state.currentAdminUserId && item.id === state.currentAdminUserId) {
    return { error: "You cannot suspend your own admin account." };
  }
  const nextSuspended = !item.isSuspended;
  if (state.mode === "demo") {
    item.isSuspended = nextSuspended;
    item.status = nextSuspended ? "Suspended" : "Active";
    saveStorage(STORAGE_KEYS.users, state.users);
    return { error: null, item };
  }
  const { error } = await supabase
    .from("profiles")
    .update({ is_suspended: nextSuspended })
    .eq("id", item.id);
  if (error) return { error: error.message };
  item.isSuspended = nextSuspended;
  item.status = nextSuspended ? "Suspended" : "Active";
  return { error: null, item };
}

export async function loadVenues() {
  if (state.mode === "demo") {
    state.venues = readStorage(STORAGE_KEYS.venues, createDemoVenues());
    state.loaded.venues = true;
    state.errors.venues = "";
    return;
  }
  const { data, error } = await supabase
    .from("venues")
    .select("id, name, area, region, sport_id, latitude, longitude, is_active")
    .order("name", { ascending: true });
  if (error) {
    state.errors.venues = error.message;
    state.venues = [];
    state.loaded.venues = false;
    return;
  }
  state.venues = (data || []).map((row) => {
    const sport = state.categories.find((s) => String(s.id) === String(row.sport_id));
    return {
      id: String(row.id),
      name: row.name,
      area: row.area || "",
      region: row.region || "Klang Valley",
      sportId: String(row.sport_id),
      sport: sport ? sport.name : "Unknown sport",
      latitude: row.latitude != null ? Number(row.latitude) : null,
      longitude: row.longitude != null ? Number(row.longitude) : null,
      active: Boolean(row.is_active),
    };
  });
  state.errors.venues = "";
  state.loaded.venues = true;
}

export async function saveVenueRecord(editingId, input) {
  const sport = state.categories.find((s) => s.name === input.sport);
  if (!sport) return { error: "Choose a valid sport category." };
  if (!input.name) return { error: "Enter a venue name." };
  const lat = input.latitude === "" || input.latitude == null ? null : Number(input.latitude);
  const lng = input.longitude === "" || input.longitude == null ? null : Number(input.longitude);
  if ((lat != null && (Number.isNaN(lat) || lat < -90 || lat > 90)) || (lng != null && (Number.isNaN(lng) || lng < -180 || lng > 180))) {
    return { error: "Enter valid latitude (-90 to 90) and longitude (-180 to 180)." };
  }
  if ((lat == null) !== (lng == null)) {
    return { error: "Provide both latitude and longitude, or leave both blank." };
  }
  if (state.mode === "demo") {
    const record = {
      id: editingId || "demo-venue-" + Date.now(),
      name: input.name,
      area: input.area || "",
      region: input.region || "Klang Valley",
      sportId: sport.id,
      sport: sport.name,
      latitude: lat,
      longitude: lng,
      active: editingId ? Boolean(state.venues.find((v) => v.id === editingId)?.active ?? true) : true,
    };
    state.venues = editingId
      ? state.venues.map((v) => (v.id === editingId ? record : v))
      : [...state.venues, record];
    saveStorage(STORAGE_KEYS.venues, state.venues);
    return { error: null };
  }
  const payload = {
    name: input.name,
    area: input.area || "",
    region: input.region || "Klang Valley",
    sport_id: Number(sport.id),
    latitude: lat,
    longitude: lng,
  };
  const result = editingId
    ? await supabase.from("venues").update(payload).eq("id", Number(editingId))
    : await supabase.from("venues").insert({ ...payload, is_active: true });
  if (result.error) return { error: result.error.message };
  await loadVenues();
  return { error: null };
}

export async function toggleVenueActive(id) {
  const item = state.venues.find((v) => v.id === id);
  if (!item) return { error: "Venue not found." };
  const nextActive = !item.active;
  if (state.mode === "demo") {
    item.active = nextActive;
    saveStorage(STORAGE_KEYS.venues, state.venues);
    return { error: null, item };
  }
  const { error } = await supabase
    .from("venues")
    .update({ is_active: nextActive })
    .eq("id", Number(item.id));
  if (error) return { error: error.message };
  item.active = nextActive;
  return { error: null, item };
}

export async function setActivityApprovalStatus(id, nextStatus) {
  const item = state.activities.find((a) => a.id === id);
  if (!item) return { error: "Activity not found." };
  if (state.mode === "demo") {
    const nextPlayers =
      nextStatus === "open" && item.status === "Pending"
        ? Math.max(1, Number(item.players || 0))
        : Number(item.players || 0);
    state.activities = state.activities.map((a) =>
      a.id === id
        ? { ...a, status: capitalize(nextStatus), players: nextPlayers }
        : a,
    );
    state.totalSignups = state.activities.reduce((sum, a) => sum + Number(a.players || 0), 0);
    saveStorage(STORAGE_KEYS.activities, state.activities);
    return { error: null };
  }
  const { error } = await supabase
    .from("activities")
    .update({ status: nextStatus })
    .eq("id", Number(id));
  if (error) return { error: error.message };
  await loadActivities();
  return { error: null };
}

export async function deletePhotoRecord(id) {
  const item = state.photos.find((p) => p.id === id);
  if (!item) return { error: "Photo not found." };
  if (state.mode === "demo") {
    state.photos = state.photos.filter((p) => p.id !== id);
    saveStorage(STORAGE_KEYS.photos, state.photos);
    return { error: null };
  }
  const { error } = await supabase
    .from("photo_submissions")
    .delete()
    .eq("id", Number(item.id));
  if (error) return { error: error.message };
  if (item.imagePath) {
    await supabase.storage.from("activity-photos").remove([item.imagePath]);
  }
  await loadPhotos();
  return { error: null };
}
