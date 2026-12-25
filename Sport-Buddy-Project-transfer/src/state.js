import { isSupabaseConfigured } from "../supabase-client.js";

export const state = {
  mode: isSupabaseConfigured ? "live" : "demo",
  currentAdminUserId: null,
  currentAdminName: "Sport Buddy Admin",
  view: "dashboard",
  dashboardStatus: "All",
  editId: null,
  photoTab: "pending",
  activityQuery: "",
  activitySport: "All",
  activityStatus: "All",
  userQuery: "",
  userStatusFilter: "All",
  activities: [],
  categories: [],
  users: [],
  photos: [],
  totalSignups: 0,
  errors: {
    categories: "",
    activities: "",
    signups: "",
    users: "",
    photos: "",
  },
  loaded: {
    categories: false,
    activities: false,
    users: false,
    photos: false,
  },
};

export function resetErrors() {
  state.errors.categories = "";
  state.errors.activities = "";
  state.errors.signups = "";
  state.errors.users = "";
  state.errors.photos = "";
}
