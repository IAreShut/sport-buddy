import { dateOffset } from "./utils.js";

export const STORAGE_KEYS = {
  activities: "sport-buddy-admin-demo-activities-v2",
  sports: "sport-buddy-admin-demo-sports-v2",
  users: "sport-buddy-admin-demo-users-v2",
  photos: "sport-buddy-admin-demo-photos-v2",
};

export const SPORT_DEFAULTS = [
  { slug: "pickleball", name: "Pickleball", icon: "🏓", group: "Racquet sports", description: "Casual games and coaching." },
  { slug: "padel", name: "Padel", icon: "🎾", group: "Racquet sports", description: "Social padel matches." },
  { slug: "tennis", name: "Tennis", icon: "🎾", group: "Racquet sports", description: "Singles, doubles, and practice." },
  { slug: "badminton", name: "Badminton", icon: "🏸", group: "Racquet sports", description: "Fast rallies and friendly doubles." },
  { slug: "futsal", name: "Futsal", icon: "⚽", group: "Team sports", description: "Small-sided football games." },
  { slug: "running", name: "Running", icon: "🏃", group: "Fitness", description: "Group runs for every pace." },
];

export const SPORT_ICON_CLASSES = {
  Badminton: "emoji-badminton",
  Futsal: "emoji-futsal",
  Tennis: "emoji-padel",
  Padel: "emoji-padel",
  Pickleball: "emoji-padel",
  Running: "emoji-running",
};

// Matches Flutter app DemoSeed.venues so Admin presets pin identically on MapTab.
export const VENUE_PRESETS = [
  { name: "Kompleks Sukan Negara Shah Alam", city: "Shah Alam", latitude: 3.0827, longitude: 101.5504 },
  { name: "Arena Futsal Subang Jaya", city: "Subang Jaya", latitude: 3.0650, longitude: 101.5900 },
  { name: "Padel Hub Bangi", city: "Bangi", latitude: 2.9420, longitude: 101.7750 },
  { name: "KLCC Park Running Track", city: "Kuala Lumpur", latitude: 3.1556, longitude: 101.7155 },
  { name: "UTeM Sports Complex, Durian Tunggal", city: "Melaka", latitude: 2.3138, longitude: 102.3211 },
  { name: "Stadium Hang Jebat", city: "Melaka", latitude: 2.2886, longitude: 102.2330 },
];

export function getSportDefaults(slugOrName) {
  const key = String(slugOrName || "").trim().toLowerCase();
  return (
    SPORT_DEFAULTS.find((s) => s.slug === key || s.name.toLowerCase() === key) || {
      slug: key.replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "") || "sport",
      name: slugOrName || "Sport",
      icon: "🏅",
      group: "Other",
      description: "Community sport.",
    }
  );
}

const DEMO_PATTERNS = [
  ["Social doubles game", "Pickleball", "Shah Alam", "20:00"],
  ["Beginner padel match", "Padel", "Bangi", "17:30"],
  ["Tennis doubles social", "Tennis", "Petaling Jaya", "19:00"],
  ["Doubles social game", "Badminton", "Seri Kembangan", "20:30"],
  ["5-a-side friendly", "Futsal", "Kajang", "21:00"],
  ["Easy evening group run", "Running", "Putrajaya", "18:15"],
];

const DEMO_NAMES = [
  "Aina Rahman", "Daniel Lim", "Sofia Tan", "Amir Hakim", "Priya Nair", "Jason Wong",
  "Nadia Ismail", "Adam Lee", "Mei Chen", "Farah Aziz", "Irfan Musa", "Chloe Ng",
];

const DEMO_CITIES = ["Shah Alam", "Kajang", "Cheras", "Bangi", "Petaling Jaya", "Putrajaya"];
const DEMO_SKILLS = ["Beginner", "Intermediate", "Advanced"];

export function createDemoCategories() {
  return SPORT_DEFAULTS.map((sport, i) => ({
    id: String(i + 1),
    slug: sport.slug,
    name: sport.name,
    icon: sport.icon,
    group: sport.group,
    description: sport.description,
    active: true,
  }));
}

export function createDemoActivities() {
  return DEMO_PATTERNS.map((p, i) => ({
    id: String(100 + i),
    name: p[0],
    sportId: String((i % SPORT_DEFAULTS.length) + 1),
    sport: p[1],
    location: p[2],
    time: p[3],
    date: dateOffset(i === 5 ? 3 : i - 1),
    players: i === 5 ? 0 : 4 + (i * 2),
    maxPlayers: 12 + (i % 3) * 4,
    status: i === 5 ? "Pending" : i === 2 ? "Full" : "Open",
    createdAt: dateOffset(-Math.max(1, i + 1)),
  }));
}

export function createDemoUsers() {
  return DEMO_NAMES.map((name, i) => ({
    id: "demo-user-" + String(i + 1).padStart(3, "0"),
    name,
    email: "player" + String(i + 1).padStart(2, "0") + "@example.test",
    role: i === 0 ? "admin" : "member",
    isSuspended: i === 5,
    status: i === 5 ? "Suspended" : "Active",
    location: DEMO_CITIES[i % DEMO_CITIES.length],
    skillLevel: DEMO_SKILLS[i % DEMO_SKILLS.length],
    availability: i % 2 === 0 ? "Weeknights" : "Weekends",
    updatedAt: dateOffset(-(i * 3)),
  }));
}

export function createDemoPhotos() {
  return [
    ["Aina Rahman", "Social doubles game", "Pickleball", "Great rally tonight!", "photo-pink", -1, "approved"],
    ["Daniel Lim", "Beginner padel match", "Padel", "First win on court 2.", "photo-blue", -1, "approved"],
    ["Sofia Tan", "Tennis doubles social", "Tennis", "Sunny evening set.", "photo-lilac", -2, "approved"],
    ["Amir Hakim", "Doubles social game", "Badminton", "Full house at court 5.", "photo-yellow", -2, "approved"],
    ["Priya Nair", "5-a-side friendly", "Futsal", "Close 4-3 match.", "photo-green", -3, "approved"],
    ["Mei Chen", "Easy evening group run", "Running", "5 km loop complete.", "photo-blue", -4, "approved"],
  ].map((p, i) => ({
    id: String(200 + i),
    userId: "demo-user-00" + ((i % 6) + 1),
    user: p[0],
    activity: p[1],
    sport: p[2],
    icon: getSportDefaults(p[2]).icon,
    caption: p[3],
    tone: p[4],
    date: dateOffset(p[5]),
    status: p[6],
    imagePath: null,
    signedUrl: null,
  }));
}
