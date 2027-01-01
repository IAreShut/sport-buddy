# Sport Buddy — Project Rules (`GEMINI.md`)

> Personal workflow, strict mentor mode (no direct file edits), BM casual persona, and general coding discipline live in global rules (`~/.gemini/config/rules/personal-workflow.md`). This file defines rules specific to **Sport Buddy**.

## 1. Project Context & Source of Truth

- **Project:** Sport Buddy — smart sports community, teammate matching, and activity discovery platform (ICM658 Capstone Project, UiTM).
- **Authoritative Docs:**
  - [PRD.md](PRD.md) — Functional specs, data models, Supabase extension notes, and architecture update for the Flutter User Mobile App (`sport_buddy_app/`).
  - [DESIGN.md](DESIGN.md) — Sporty Pastel Neo-Brutalism design tokens, typography, shadows, and Light/Dark mode rules.
  - [README-TRANSFER.md](Sport-Buddy-Project-transfer/README-TRANSFER.md) — Setup instructions for the Vite + Supabase web admin app.
  - [user_app_extension.sql](supabase/user_app_extension.sql) — Additive, idempotent Supabase SQL migration for User Mobile App features.
- **UI Language:** English UI with Malaysian seed data (Shah Alam, Melaka, Kuala Lumpur). Do not enforce bilingual `en.json`/`ms.json` dictionaries unless explicitly requested.

## 2. Architecture & Scope Split

- **User Mobile App (`sport_buddy_app/`):**
  - Flutter `3.50.4` (`package:material_ui/material_ui.dart`) targeting **Android** (primary deliverable) + **Web preview** (`430px` phone frame on desktop) with a 4-tab shell (`Home`, `Explore`, `Map`, `Profile`). Chats tab and Find Teammates `Message` button are removed; inline Activity Comments remain active.
  - All user-facing errors route through `lib/utils/error_messages.dart` (`formatUserError`).
  - Packages: `supabase_flutter`, `provider`, `google_fonts`, `google_maps_flutter`, `flutter_map` + `latlong2` (fallback when Maps API key is absent), `geolocator`, `image_picker`, `url_launcher`, `shared_preferences`, `intl`.
  - Hybrid repository pattern: connects live to the shared **Supabase** database when `--dart-define=SUPABASE_URL` and `SUPABASE_ANON_KEY` are provided; falls back automatically to local `DemoRepository` (6 sports matching Admin) when unconfigured.
  - Map tab defaults to **Courts** (reading `public.venues` via `state.venues`), toggles to **Games**, uses `geolocator` + `latlong2` `Distance` to show the user's current location and sort nearest courts first (silently falling back if denied), and launches `HostActivitySheet(initialVenue: ...)` via **Host Here**.
  - Sports categories are loaded **dynamically** from `public.sports_categories` (currently 6: `Pickleball`, `Padel`, `Tennis`, `Badminton`, `Futsal`, `Running`).
- **Supabase Extension (`supabase/`):**
  - `supabase/user_app_extension.sql` — additive schema, `activities.status` check including `pending`/`rejected`, host-activity approval guard + `auto_join_host_on_approve` trigger, RLS policies (member-hosted activities insert as `pending`, photos publish directly as `approved` with admin delete grant, split anon/authenticated Storage SELECT, suspended-user blocks, member re-join, active-sport & future-date activity creation checks, strict DM `thread_key` regex), capacity lock triggers, private `activity-photos` Storage bucket (signed URLs), scoped `get_activity_signup_counts()`, `activity_comments`, and optional/legacy `community_messages` + `get_community_messages` RPC (retained unused by the 4-tab mobile app for DB safety).
- **Web Admin (`Sport-Buddy-Project-transfer/`):**
  - Vite (`^8.4.4`) + `@supabase/supabase-js` (`^2.120.1`) modular ES admin dashboard (`index.html`, `app.js`, `styles.css`, `supabase-client.js`, `src/state.js`, `src/demo-data.js`, `src/utils.js`, `src/api.js`, `src/views/*.js`, `supabase/`).
  - Live Supabase mode wires all 6 views (Dashboard, Activities, Sports Categories CRUD, Users suspend/restore, Photo Review via `get_photo_feed()` + private `activity-photos` signed URLs, Reports with CSV export + printable HTML) with zero sample-row mixing; explicit Demo Mode is available only when `.env.local` is unconfigured.
  - Run locally with `npm.cmd install` then `npm.cmd run dev` inside `Sport-Buddy-Project-transfer/`.
- **Root Static Docs (`index.html`, `PRD.md`, `DESIGN.md`, `RULES.md`):**
  - Static landing page (`index.html`) + authoritative specifications.

## 3. Design System & Implementation Guardrails

- **Strict `DESIGN.md` Fidelity:** Use `SportBuddyColors`, `SportBuddyRadii`, and `SportBuddyTheme` tokens (`--pink`, `--pink-d`, `--soft`, `--blue`, `--blue-d`, `--ink`, `--muted`, `--bg`, `--card`, `--line`), `Bricolage Grotesque` + `DM Sans`, solid offset shadows (`0 6px 0`, `12px 12px 0`), `2px`–`3px` borders, and pill radii (`999px`). Avoid default blurred Material shadows.
- **Reuse Shared Widgets:** Prefer shared widgets/components (`neo_button`, `phone_frame_wrapper`, `status_badge`, `sport_chip`) before duplicating inline styling.
- **Accessibility & Responsive Layout:** Keep tap targets >= `48x48dp`, respect reduced-motion preferences, and frame the desktop User view in the `430px` phone wrapper while keeping Admin full-width.
- **Flutter Cross-Platform Constraints (`sport_buddy_app/`):**
  - Use `package:material_ui/material_ui.dart` (Flutter 3.50.4 convention — avoids `package:flutter/material.dart` deprecation and `google_fonts` `TextTheme` mismatch).
  - NEVER import `dart:io`; use `Image.memory(bytes)` / `uploadBinary()` so Android and Web preview both work cleanly.
  - Use `google_maps_flutter` only when both `ENABLE_GOOGLE_MAPS=true` and `GOOGLE_MAPS_API_KEY` are provided; Web loads Google Maps JS dynamically and falls back automatically to `flutter_map` (`OSM Fallback`) if loading fails, while native Android requires uncommenting `AndroidManifest.xml`. Without those flags, fall back cleanly to `flutter_map` (OpenStreetMap) + external Google Maps URL launch.
  - Do NOT add weather widgets or OpenWeather API.
- **Supabase Security (`sport_buddy_app/` & `Sport-Buddy-Project-transfer/`):**
  - Never commit or expose `.env`, `.env.local`, or secret/service-role keys in client code; pass keys via `--dart-define` (Flutter) or `.env.local` (Vite).
  - Coordinate with Admin before running `supabase/user_app_extension.sql` against the live project.

## 4. Continuous Doc Review, Sync & Workspace State

- **Pre-Flight Spec Check:** Before planning or building any change, review the relevant docs—[PRD.md](PRD.md), [DESIGN.md](DESIGN.md), and [README-TRANSFER.md](Sport-Buddy-Project-transfer/README-TRANSFER.md)—so every build stays aligned with specs, design tokens, data models, and exclusions.
- **Mandatory Same-Task Doc Sync:** Whenever changes affect requirements, screens/flows, seed data, data models, tokens, setup commands, Supabase boundaries, or folder structure, provide updated snippets for the affected `.md` files in the same step/delivery alongside your code guidance (or apply them directly if explicitly commanded).
- **Post-Change Consistency Audit:** Before finishing any task, verify that [PRD.md](PRD.md), [DESIGN.md](DESIGN.md), [GEMINI.md](GEMINI.md), and [README-TRANSFER.md](Sport-Buddy-Project-transfer/README-TRANSFER.md) match the actual workspace state (no stale paths, tokens, or contradictory rules).
- **Workspace Git State:** Root `d:\Users\Irfan\Eelda` has no `.git` repository; do not run `git init` or generate commit handoffs unless a repo is initialized.
