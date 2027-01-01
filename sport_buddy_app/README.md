# Sport Buddy Mobile App (Flutter)

User Mobile App for **Sport Buddy** (ICM658 Capstone Project, UiTM), built with Flutter `3.50.4` (`package:material_ui/material_ui.dart`) targeting **Android** (primary deliverable) and **Web preview** (`430px` phone frame on desktop).

## Quick Run (Demo Mode)

No backend keys are required to preview all screens and flows locally:

```powershell
cd sport_buddy_app
flutter pub get
flutter run -d edge
```

On the login screen, tap **Try Demo User** (or sign in with `aiman@uitm.edu.my` / `demo-password`) to browse the 4-tab app (`Home`, `Explore`, `Map`, `Profile`) across the 6 sports matching the Admin dashboard (`Pickleball`, `Padel`, `Tennis`, `Badminton`, `Futsal`, `Running`). Community interaction stays available through inline activity comments inside Activity Details. Uploaded demo photos up to `200 KB` persist locally across reloads; larger photos display a session-only preview notice. Custom venues outside the built-in presets remain unpinned (`null` coordinates) and link out to Google Maps search.

## Connect Live Supabase & Google Maps

1. Have your friend/admin review and run `../supabase/user_app_extension.sql` in the shared Supabase SQL Editor (after verifying existing column types).
2. In Supabase Dashboard under **Authentication -> Providers -> Email**, set **Confirm email** to **OFF** during testing/viva so new registrations do not hit Supabase's free built-in email limit (~2 emails/hour). Connect custom SMTP before enabling email confirmation in production.
3. Run with `--dart-define` (never commit real keys; see `.env.example`):

```powershell
flutter run -d edge `
  --dart-define=SUPABASE_URL=https://your-project-id.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=your-supabase-publishable-key `
  --dart-define=ENABLE_GOOGLE_MAPS=true `
  --dart-define=GOOGLE_MAPS_API_KEY=your-google-maps-api-key
```

4. On Web, Google Maps JavaScript loads dynamically from `GOOGLE_MAPS_API_KEY` (no key needed in `web/index.html`) and falls back automatically to OpenStreetMap (`OSM Fallback`) if loading fails. For native Android Google Maps tiles, uncomment the API key `<meta-data>` in `android/app/src/main/AndroidManifest.xml` **before** setting `ENABLE_GOOGLE_MAPS=true`. Without that flag, the map safely defaults to OpenStreetMap (`flutter_map`) with an external Google Maps directions button.
5. The **Map** tab opens on **Courts** by default (showing listed venues from `public.venues`), supports switching to **Games**, detects current location via `geolocator` (Android + Web, sorting nearest courts first when permission is granted), and provides **Host Here** to pre-fill `HostActivitySheet` with the chosen court.
6. Uploaded activity photos use a **private** `activity-photos` Storage bucket rendered through short-lived signed URLs and publish directly to the community feed (Admins can remove inappropriate photos). Member-hosted activities start as `pending` (`0/N` players) until an Admin approves them to `open` (auto-joining the host as `1/N`) or rejects them.

## Build Deliverables for Viva

- **Android APK (for phone install / demo):**
  ```powershell
  flutter build apk --release
  ```
  Output: `build/app/outputs/flutter-apk/app-release.apk`
- **Web Preview (for laptop / Netlify / Vercel):**
  ```powershell
  flutter build web --release
  ```
  Output: `build/web/`
