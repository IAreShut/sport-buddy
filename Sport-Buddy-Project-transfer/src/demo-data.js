import { dateOffset } from "./utils.js";

export const STORAGE_KEYS = {
  activities: "sport-buddy-admin-demo-activities-v2",
  sports: "sport-buddy-admin-demo-sports-v2",
  venues: "sport-buddy-admin-demo-venues-v1",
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

// Matches supabase/venues_seed.sql (60 Klang Valley venues, 10 per sport).
const DEMO_VENUE_ROWS = [
  ["padel", "ASCARO Padel & Social Club", "Bandar Utama, Petaling Jaya", 3.1502, 101.6153],
  ["padel", "City Padel KL", "KLCC, Kuala Lumpur", 3.1578, 101.7135],
  ["padel", "Joy Division Padel", "Petaling Jaya", 3.0886, 101.6331],
  ["padel", "PadelDepot", "Sentul, Kuala Lumpur", 3.1812, 101.6835],
  ["padel", "Padelground", "Bukit Kiara, Kuala Lumpur", 3.1432, 101.6421],
  ["padel", "Pop Padel", "Bamboo Hills, Kuala Lumpur", 3.1975, 101.6854],
  ["padel", "Jom Padel", "Jalan Ampang, Kuala Lumpur", 3.1598, 101.7383],
  ["padel", "The Rally Padel Club", "Quill City Mall, Kuala Lumpur", 3.1572, 101.7001],
  ["padel", "Skycourts Padel & Pickle", "KLCC, Kuala Lumpur", 3.1581, 101.7162],
  ["padel", "Reserve Pickle & Padel", "Kota Damansara, Selangor", 3.1551, 101.5897],
  ["pickleball", "Pickle Social Club", "Bukit Kiara, Kuala Lumpur", 3.14085, 101.64397],
  ["pickleball", "PickleDepot", "Sentul, Kuala Lumpur", 3.18302, 101.68780],
  ["pickleball", "Stadium Pickleball KWC", "Pudu, Kuala Lumpur", 3.13610, 101.70843],
  ["pickleball", "Hyprground", "Seksyen 19, Petaling Jaya", null, null],
  ["pickleball", "Grand Rally Pickleball", "Seksyen 7, Shah Alam", 3.06570, 101.48887],
  ["pickleball", "Pickle Point", "Sungai Penchala, Kuala Lumpur", null, null],
  ["pickleball", "Pickle In The Sky", "Bukit Ceylon, Kuala Lumpur", 3.15048, 101.70724],
  ["pickleball", "KL City Pickleball", "Kampung Pandan, Kuala Lumpur", 3.13860, 101.72462],
  ["pickleball", "9Pickle", "Setia Alam, Selangor", null, null],
  ["pickleball", "DINKiT Pickleball", "Kota Kemuning, Shah Alam", null, null],
  ["futsal", "Republic of Futsal", "Seksyen 51A, Petaling Jaya", null, null],
  ["futsal", "Futsalhub @ Sunsuria Avenue", "Kota Damansara, Selangor", 3.1551, 101.5897],
  ["futsal", "The Sports Barn PJ", "Petaling Jaya", null, null],
  ["futsal", "Centre Mart Futsal Centre", "Setapak, Kuala Lumpur", null, null],
  ["futsal", "Galacticos de Futsal", "Ampang, Selangor", 3.10768, 101.75155],
  ["futsal", "BBC Best Bola Challenger Futsal Center", "Setapak, Kuala Lumpur", null, null],
  ["futsal", "Sports Seven Futsal Centre", "Wangsa Maju, Kuala Lumpur", 3.20465, 101.72747],
  ["futsal", "Padang @ 1 Utama", "Bandar Utama, Petaling Jaya", 3.1502, 101.6153],
  ["futsal", "LGM Futsal Court", "Jalan Ampang, Kuala Lumpur", null, null],
  ["futsal", "Dwi Emas Sports Complex", "Seksyen 14, Shah Alam", 3.07294, 101.52479],
  ["tennis", "Tun Razak National Tennis Centre", "Jalan Duta, Kuala Lumpur", 3.17427, 101.67654],
  ["tennis", "Kompleks Sukan Titiwangsa", "Titiwangsa, Kuala Lumpur", 3.17566, 101.70578],
  ["tennis", "Kompleks Sukan Bangsar", "Bangsar, Kuala Lumpur", 3.13368, 101.66792],
  ["tennis", "Duta International Tennis Academy", "Jalan Duta, Kuala Lumpur", 3.17391, 101.67620],
  ["tennis", "Kuala Lumpur Indoor Courts (KLIC)", "Chow Kit, Kuala Lumpur", null, null],
  ["tennis", "Pusat Komuniti Bukit Bandaraya", "Bangsar, Kuala Lumpur", 3.13841, 101.65903],
  ["tennis", "Pusat Komuniti Taman Tun Dr Ismail", "TTDI, Kuala Lumpur", 3.14820, 101.62226],
  ["tennis", "Rekt-It Club", "Jalan Ipoh, Kuala Lumpur", null, null],
  ["tennis", "Ace Tennis Academy", "Petaling Jaya, Selangor", null, null],
  ["tennis", "Time To Tennis @ Citta Mall", "Ara Damansara, Selangor", null, null],
  ["badminton", "W (Sentul) Badminton Centre", "Sentul, Kuala Lumpur", 3.20217, 101.68861],
  ["badminton", "Setapak Badminton Centre", "Setapak, Kuala Lumpur", 3.19750, 101.72369],
  ["badminton", "OUG Shuttle Bug Sports Centre", "Taman OUG, Kuala Lumpur", 3.07220, 101.67440],
  ["badminton", "Pioneer Badminton Academy", "Shamelin, Kuala Lumpur", 3.12214, 101.74002],
  ["badminton", "Pro One Badminton Centre", "Wangsa Maju, Kuala Lumpur", 3.20052, 101.72547],
  ["badminton", "Lavana 3 Badminton Centre", "Kepong, Kuala Lumpur", 3.20872, 101.63982],
  ["badminton", "Sports Arena Sentosa", "Taman Sri Sentosa, Kuala Lumpur", 3.08091, 101.66329],
  ["badminton", "Medalist International Sports Centre", "Puchong, Selangor", 3.02478, 101.60192],
  ["badminton", "Cheras Badminton Centre", "Seri Kembangan, Selangor", null, null],
  ["badminton", "FBSA by Nuova Sport Arena", "Shah Alam, Selangor", null, null],
  ["running", "KLCC Park", "KLCC, Kuala Lumpur", 3.1556, 101.7148],
  ["running", "Taman Tasik Titiwangsa", "Titiwangsa, Kuala Lumpur", 3.1781, 101.7078],
  ["running", "Perdana Botanical Gardens", "Tasik Perdana, Kuala Lumpur", 3.1438, 101.6844],
  ["running", "Desa ParkCity Central Park", "Desa ParkCity, Kuala Lumpur", 3.1864, 101.6318],
  ["running", "Bukit Jalil Recreational Park", "Bukit Jalil, Kuala Lumpur", 3.0529, 101.6758],
  ["running", "Bukit Kiara Park", "TTDI, Kuala Lumpur", 3.1479, 101.6327],
  ["running", "Kepong Metropolitan Park", "Kepong, Kuala Lumpur", 3.2239, 101.6448],
  ["running", "Taman Tasik Permaisuri", "Cheras, Kuala Lumpur", 3.0960, 101.7197],
  ["running", "Taman Jaya", "Petaling Jaya, Selangor", 3.1035, 101.6450],
  ["running", "Taman Tasik Shah Alam", "Shah Alam, Selangor", 3.0758, 101.5161],
];

export function createDemoVenues() {
  return DEMO_VENUE_ROWS.map((row, idx) => {
    const sportIdx = SPORT_DEFAULTS.findIndex((s) => s.slug === row[0]);
    const sport = SPORT_DEFAULTS[sportIdx] || SPORT_DEFAULTS[0];
    return {
      id: String(idx + 1),
      name: row[1],
      area: row[2],
      region: "Klang Valley",
      sportId: String(sportIdx + 1),
      sport: sport.name,
      latitude: row[3],
      longitude: row[4],
      active: true,
    };
  });
}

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
