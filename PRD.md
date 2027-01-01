# Product Requirements Document (PRD): Sport Buddy (Flutter Prototype)

> [!IMPORTANT]
> **Updated Architecture Note (Current Phase — Supersedes legacy mock-only notes below):** The User Mobile App (`sport_buddy_app/`) targets **Android + Web preview** using Flutter `3.50.4` (`package:material_ui/material_ui.dart`) connected to the shared **Supabase (PostgreSQL)** backend (`Sport-Buddy-Project-transfer/`) with an automatic local Demo Mode fallback when env keys are not set. Default theme is `ThemeMode.system` (effective brightness resolved dynamically; manual Light/Dark toggle supported). Sports categories load dynamically from `public.sports_categories` (6 sports: `Pickleball`, `Padel`, `Tennis`, `Badminton`, `Futsal`, `Running`). Map opens on **Courts** by default (showing listed venues from `public.venues`, including an expandable nearest-first list sheet with unpinned courts and one-tap **Host Here** pre-fill), toggles to **Games** (upcoming activities with coordinates), detects current location via `geolocator` (Android + Web, graceful fallback if denied), defaults to `flutter_map` (OpenStreetMap) with region-filtered pins, and switches to **`google_maps_flutter`** when **both** `ENABLE_GOOGLE_MAPS=true` and `GOOGLE_MAPS_API_KEY` are configured (Web loads Google Maps JS dynamically and falls back automatically to `OSM Fallback` if loading fails; Android requires uncommenting `AndroidManifest.xml`). Additive database changes live in `supabase/user_app_extension.sql` (private `activity-photos` bucket with signed URLs, split anon/authenticated Storage policies, member re-join RLS, capacity lock triggers, active-sport & future-date insert validation, scoped `get_activity_signup_counts()` RPC, strict DM `thread_key` regex, and `get_community_messages` RPC). In Demo Mode, Sign In validates email/password/suspended status (`demo-password` for seeded accounts), signups are tracked per user, member-hosted activities start as `pending` (`0/N` players) until approved by Admin (auto-joining the host as `1/N` on approval) or rejected (`rejected`, visible only to host and Admin), hosts manage their games with Cancel Activity confirmation rather than leaving, photos publish directly to the community feed as `approved` (Admins can delete inappropriate photos only), custom venues remain unpinned (`latitude`/`longitude` null), and uploaded images <= 200 KB persist as base64 in `SharedPreferences` (larger images show a session-only preview notice). Home separates `Upcoming` and `Past / Closed` games. The User app uses a 4-tab bottom navigation (`Home`, `Explore`, `Map`, `Profile`): the Chats tab and Find Teammates `Message` button were removed while inline Activity Comments remain active in `ActivityDetailSheet`. All user-facing auth, database, storage, and network errors pass through `lib/utils/error_messages.dart` (`formatUserError`) so raw technical errors never leak to users; Supabase **Confirm email** should be toggled **OFF** during testing/viva to avoid the built-in ~2 emails/hour rate limit. Legacy Sections 1–8 below describe the initial mock-only baseline (Admin Module, `fl_chart`, and CSV export are handled separately by the Vite Web Admin app).

## 1. Project Overview
**Sport Buddy** is a smart sports community, teammate matching, and activity discovery platform developed as a Capstone Project for **ICM658 (Digital Information Content Management Project), UiTM**.

This PRD specifies a **high-fidelity interactive mock prototype** built as a **single Flutter Web codebase** combining both the **User Module (Mobile App experience)** and **Administrator Module (Web Dashboard experience)** for live viva presentation.

- **Visual Design System:** Strictly follow `DESIGN.md` (Sporty Pastel Neo-Brutalism, `SportBuddyTheme`, `Bricolage Grotesque` + `DM Sans`, hard-edged offset shadows, pill radii, Light/Dark mode).
- **Entry Point:** Linked from the existing `index.html` landing page (or opened directly via deployed Flutter Web URL).
- **UI Language:** English (with Malaysian seed data: Shah Alam, Melaka, Kuala Lumpur).

---

## 2. Scope & Boundaries

### 2.1 In-Scope
- **Authentication & Demo Switcher:** Standard Login/Register forms + 1-click **"Demo User"** and **"Demo Admin"** buttons + Light/Dark mode toggle.
- **User Module (Mobile View):**
  - Profile Management & Favourite Sports Selection
  - Activity Browsing, Filtering & Participation (Join/Leave)
  - Teammate Discovery (Filter by sport, skill level, and availability)
  - Mock Community/Teammate Chat (Static threads + instant auto-reply)
  - Photo Upload (Pick local image, preview in RAM, display in activity/community feed)
  - Interactive Sports Location Map (`flutter_map` / OpenStreetMap)
- **Admin Module (Desktop View):**
  - Overview Dashboard (KPI cards + participation chart)
  - User Management (View, toggle active/suspended status, delete)
  - Activity Management (Full CRUD: Create, Read, Update, Delete)
  - Sports Category Management (Full CRUD)
  - Photo Moderation (Approve / Reject / Delete uploaded photos)
  - Report Generation (Visual summary chart + client-side **Export CSV** download)
- **State & Mock Persistence:** Hybrid persistence (`shared_preferences` for text/JSON data + in-memory `Uint8List` for newly uploaded photos) + **"Reset Demo Data"** button.

### 2.2 Out-of-Scope (Strict Exclusions)
- **No real backend/database:** Do NOT integrate Laravel, PHP, MySQL, or Firebase.
- **No paid/external APIs:** Do NOT use Google Maps API or OpenWeather API.
- **No weather features:** Do NOT build mock weather badges or weather widgets.
- **No native mobile build dependencies:** Target **Flutter Web** (`flutter build web`) only. Avoid `dart:io`.

---

## 3. Technical Architecture & Packages

### 3.1 Tech Stack
- **Framework:** Flutter (Web target, Material 3)
- **State Management:** `provider` (`ChangeNotifier`)
- **Local Persistence:** `shared_preferences` (maps to browser `localStorage`)
- **Maps:** `flutter_map` + `latlong2` (OpenStreetMap tiles — no API key required)
- **Charts:** `fl_chart` (for Admin Dashboard & Report analytics)
- **Typography:** `google_fonts` (`Bricolage Grotesque` & `DM Sans`)
- **Image Picking:** `image_picker` (Web-compatible `XFile.readAsBytes()`)
- **CSV Export:** Web-safe Blob download using `package:web` (or `universal_html`) — **never** `dart:io`.

### 3.2 Responsive Layout Rules
- **User Module (Desktop Browser):** Automatically wrap the entire User UI inside a centered **Phone Frame** (`maxWidth: 430px`, `border: 3px solid var(--ink)`, `borderRadius: 38px`, `boxShadow: 12px 12px 0 var(--blue)` as defined in `DESIGN.md`). On actual mobile viewports (`< 500px`), render full-screen without the outer frame.
- **Admin Module:** Render as a full-width desktop dashboard with a persistent left navigation sidebar (collapsing to a drawer on narrow screens).
- **Role Switching:** Provide a discreet header/profile button to switch between User View, Admin View, or return to the Login screen during viva demos.

---

## 4. Data Models & Persistence Strategy

All state lives in a central `AppStateProvider` (`ChangeNotifier`) serialized to/from JSON in `shared_preferences`.

### 4.1 Core Models
1. **`AppUser`**
   - `id` (String), `name` (String), `email` (String), `password` (String), `role` (`user` | `admin`), `status` (`active` | `suspended`), `skillLevel` (`Beginner` | `Intermediate` | `Advanced`), `availability` (String, e.g., `"Weeknights & Weekends"`), `favouriteSports` (`List<String>`), `location` (String), `avatarEmoji` (String).
2. **`SportCategory`**
   - `id` (String), `name` (String), `emoji` (String), `description` (String).
3. **`SportActivity`**
   - `id` (String), `title` (String), `categoryId` (String), `date` (String), `time` (String), `venueName` (String), `city` (String), `lat` (double), `lng` (double), `skillLevel` (String), `maxParticipants` (int), `joinedUserIds` (`List<String>`), `hostName` (String), `description` (String).
4. **`ActivityPhoto`**
   - `id` (String), `userId` (String), `userName` (String), `activityId` (String), `caption` (String), `status` (`pending` | `approved` | `rejected`), `uploadedAt` (String), `imageUrl` (String? — for seed images), `memoryBytes` (`Uint8List?` — RAM only for newly uploaded images).
5. **`ChatThread` & `ChatMessage`**
   - `threadId` (String), `peerName` (String), `peerSport` (String), `peerEmoji` (String), `messages` (`List<ChatMessage>` with `sender`, `text`, `timestamp`).

### 4.2 Persistence & Reset Rules
- **Text/JSON Data:** Save `users`, `categories`, `activities`, `chatThreads`, and `photo` metadata to `shared_preferences` on every mutation.
- **Uploaded Images:** Store `Uint8List` in RAM (`memoryBytes`) to prevent `localStorage` quota overflow. Display a subtle note or graceful placeholder if refreshed.
- **Reset Demo Button:** Available on the Login screen and Admin sidebar. Clears `shared_preferences` and reloads the default Malaysian seed data immediately.

---

## 5. Seed Data Specification (Malaysia Context)

Pre-populate the app with realistic local data:
- **Sports Categories:** Badminton (`🏸`), Futsal (`⚽`), Pickleball (`🏓`), Running (`🏃`), Basketball (`🏀`), Tennis (`🎾`).
- **Sample Venues & Coordinates:**
  - *Kompleks Sukan Negara Shah Alam* (`3.0827, 101.5504`)
  - *UTeM Sports Complex, Durian Tunggal, Melaka* (`2.3138, 102.3211`)
  - *Stadium Hang Jebat, Melaka* (`2.2886, 102.2330`)
  - *KLCC Park Running Track, Kuala Lumpur* (`3.1556, 101.7155`)
  - *Arena Futsal Subang Jaya* (`3.0650, 101.5900`)
- **Sample Users:** 1 Admin (`Dr. Admin / admin@sportbuddy.my`) + 5–6 realistic student/working-adult profiles (e.g., *Aiman*, *Nurul*, *Jason*, *Priya*, *Haziq*) with varied skills and favourite sports.
- **Sample Activities:** 6–8 upcoming games with mixed statuses (`Open`, `2 spots left`, `Full`) to showcase semantic badges from `DESIGN.md`.

---

## 6. Functional Requirements

### 6.1 Authentication Screen
- Email & Password fields + Login / Register toggle.
- **Quick Demo Bar:** Two prominent pill buttons:
  - `Demo User` (logs in as default student user → User Module)
  - `Demo Admin` (logs in as admin → Admin Module)
- **Theme Toggle:** Light / Dark mode switch.
- **Reset Demo:** Resets all mock data to factory seed state.

### 6.2 User Module (Bottom Navigation — 5 Tabs)
1. **Home Tab (Activity Discovery):**
   - Greeting header + Favourite Sports horizontal filter chips (`--soft` / `--pink` selected).
   - Search bar for activities/venues.
   - Activity cards (`.act` style) showing emoji, title, date/time, venue, participant count (`6/8`), and semantic status badge (`Open`, `2 spots left`, `Full`).
   - **Activity Detail Bottom Sheet / Screen:** Full description, mini map preview, participant list, **Join / Leave Activity** toggle button (updates state & count live), and **Upload Photo** action.
2. **Explore Tab (Teammate Matching & Community Feed):**
   - Segmented toggle: **Find Teammates** | **Photo Feed**.
   - **Find Teammates:** Filter players by Sport, Skill Level, and Availability. Each card has a **"Message"** button that opens a chat thread in the Chats tab.
   - **Photo Feed:** Displays `approved` activity photos + a primary **"Upload Photo"** button (opens `image_picker`, lets user add caption & select activity, submits as `pending` or auto-visible with a `Pending Moderation` badge).
3. **Map Tab (Sports Location Mapping):**
   - Interactive `flutter_map` centered on Peninsular Malaysia (Melaka / Klang Valley) with custom sporty pins for each activity venue.
   - Clicking a pin opens a bottom card with venue details, sport tag, and **"View Activity"** / **"Get Directions"** (opens Google Maps URL in new tab as navigation assistance).
4. **Chats Tab (Mock Messaging):**
   - List of active teammate/group chats.
   - Chat detail screen where sending a message appends it immediately and triggers a realistic delayed (800ms) mock auto-reply (e.g., *"Sounds good! See you at the court 🏸"*).
5. **Profile Tab:**
   - User avatar, name, skill level, availability, and editable **Favourite Sports** chips.
   - List of **"My Joined Activities"**.
   - Light/Dark mode toggle, **"Switch to Admin"** shortcut (for viva), and Logout button.

### 6.3 Admin Module (Desktop Sidebar — 6 Views)
1. **Dashboard:**
   - 4 KPI cards (Total Users, Active Activities, Total Participations, Pending Photos) using alternating pastel surfaces (`--soft`, `--blue`, `--card`).
   - Bar/Pie chart (`fl_chart`) showing activity participation by sport category.
2. **User Management:**
   - Searchable data table (`radius.table`, `2px solid --line`).
   - Actions: Toggle `Active` / `Suspended` status, Delete user.
3. **Activity Management:**
   - Table of all sports activities + **"Create Activity"** primary button.
   - Modal form for Create/Edit (Title, Sport Category, Date, Time, Venue, City, Lat/Lng preset, Max Participants, Skill Level).
   - Delete action with confirmation dialog.
4. **Sports Category Management:**
   - Grid/table of categories with emoji, name, and description.
   - Add, Edit, and Delete categories (immediately reflects in User filter chips).
5. **Photo Moderation:**
   - Grid of user-uploaded photos with status badges (`Pending`, `Approved`, `Rejected`).
   - One-click **Approve**, **Reject**, or **Delete** actions (immediately updates User Photo Feed).
6. **Reports & Analytics:**
   - Summary metrics: Top Sport, Most Active Venue, Participation Rate.
   - Visual chart (`fl_chart`).
   - **"Export CSV"** button: Generates and downloads a real `.csv` file containing activity participation data (Activity Name, Sport, Venue, Date, Joined Count, Max Capacity).

---

## 7. Recommended Folder Structure

```text
lib/
├── main.dart                  # App entry, MultiProvider, MaterialApp (light/dark themes)
├── theme/
│   └── sport_buddy_theme.dart # Exact tokens & ThemeData from DESIGN.md
├── models/
│   ├── app_user.dart
│   ├── sport_category.dart
│   ├── sport_activity.dart
│   ├── activity_photo.dart
│   └── chat_thread.dart
├── data/
│   └── seed_data.dart         # Malaysian venues, users, activities, chats
├── providers/
│   └── app_state_provider.dart # State, CRUD, shared_preferences, resetDemo()
├── utils/
│   └── csv_exporter.dart      # Web-safe CSV Blob download (no dart:io)
├── widgets/
│   ├── neo_button.dart        # Pill button with offset shadow & press animation
│   ├── phone_frame_wrapper.dart # Centers User UI in 430px phone frame on desktop
│   ├── status_badge.dart      # Semantic Open / Warning / Full pill badges
│   └── sport_chip.dart        # Selectable sport filter chip
└── screens/
    ├── auth/
    │   └── login_screen.dart
    ├── user/
    │   ├── user_shell.dart    # Bottom nav (Home, Explore, Map, Chats, Profile)
    │   ├── home_tab.dart
    │   ├── activity_detail_sheet.dart
    │   ├── explore_tab.dart
    │   ├── map_tab.dart
    │   ├── chats_tab.dart
    │   └── profile_tab.dart
    └── admin/
        ├── admin_shell.dart   # Desktop sidebar + Reset Demo + Theme toggle
        ├── admin_dashboard.dart
        ├── admin_users.dart
        ├── admin_activities.dart
        ├── admin_categories.dart
        ├── admin_photos.dart
        └── admin_reports.dart
```

---

## 8. Implementation Guardrails for AI Coding Tools
1. **Strict Design Fidelity:** Import and use `SportBuddyColors`, `SportBuddyRadii`, and `SportBuddyTheme` from `DESIGN.md`. Do not use default Material blurred drop shadows — use solid offset shadows and `2px`–`3px` borders.
2. **Web-Safe Only:** Never import `dart:io`. Use `Image.memory(bytes)` for picked images and `package:web` (or `dart:js_interop`) for CSV downloads.
3. **Accessibility & Motion:** Respect `MediaQuery.of(context).disableAnimations` and ensure all interactive buttons/chips meet minimum `48x48dp` tap targets.
4. **Keep Mock Features Lightweight:** Teammate matching is simple attribute filtering; Chat is local state with a simple timer auto-reply. Do not over-engineer.
5. **End-to-End Viva Verification:** Ensure creating an activity in Admin immediately appears in User Home & Map, joining an activity in User immediately updates Admin Reports & CSV export, and approving a photo in Admin immediately displays it in the User Photo Feed.