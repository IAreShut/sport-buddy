import { isSupabaseConfigured } from "../supabase-client.js";

export const state = {
  mode: isSupabaseConfigured ? "live" : "demo",
  currentAdminUserId: null,
  currentAdminName: "Sport Buddy Admin",
  view: "dashboard",
  dashboardStatus: "All",
  editId: null,
  photoTab: "all",
  activityQuery: "",
  activitySport: "All",
  activityStatus: "All",
  userQuery: "",
  userStatusFilter: "All",
  venueQuery: "",
  venueSport: "All",
  venueFilter: "All",
  activities: [],
  categories: [],
  venues: [],
  users: [],
  photos: [],
  totalSignups: 0,
  errors: {
    categories: "",
    venues: "",
    activities: "",
    signups: "",
    users: "",
    photos: "",
  },
  loaded: {
    categories: false,
    venues: false,
    activities: false,
    users: false,
    photos: false,
  },
};

export function resetErrors() {
  state.errors.categories = "";
  state.errors.venues = "";
  state.errors.activities = "";
  state.errors.signups = "";
  state.errors.users = "";
  state.errors.photos = "";
}
