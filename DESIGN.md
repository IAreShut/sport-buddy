# Sport Buddy — Design System (`DESIGN.md`)

> Playful, energetic, community-first visual design system for **Sport Buddy** — covering the **Web Landing Page** and **Flutter Mobile App**. Derived directly from `index.html`.

---

## 1. Visual Direction & Personality

- **Aesthetic:** Sporty pastel neo-brutalism — soft pinks, sky blues, deep indigo ink, chunky rounded corners, solid offset shadows, and subtle tilted accents.
- **Tone:** Friendly, welcoming, casual-athletic, and clutter-free. Feels closer to a social game-day invite than a corporate fitness tracker.
- **Core Visual Signatures:**
  - Hard-edged offset shadows (`0 6px 0`, `12px 12px 0`) instead of soft blurs.
  - High-radius pill shapes (`999px`) for interactive actions and tags.
  - Playful micro-rotations (`-2deg` hero highlight span, `-1.2deg` marquee strip).
  - Alternating pastel card surfaces (`--soft` → `--blue` → `--card`).
  - Thick, crisp borders (`2px`–`3px`) paired with deep ink (`#2a2850`).

---

## 2. Color System

### 2.0 Brand Logo Assets

Source artwork: `img/logo sport buddy.jpg` (1600x1600, background `#F6F7F1`, cyan `#10C0DE` `SPORT`, pink `#FD66C3` `BUDDY`, dark runner `#1C1D1F`).

Transparent PNG variants (anti-aliased, cream background removed):
- **Full lockup (Login, Splash):** `logo-light.png` (dark runner) and `logo-dark.png` (`#FDEEF5` runner).
- **Runner mark (Navbar, Sidebar, Register AppBar):** `logo-mark-light.png` and `logo-mark-dark.png`.
- **Icons:** `favicon.png` (64x64 runner + cyan/pink bar on `#F6F7F1`), `Icon-192.png`, `Icon-512.png`, `Icon-maskable-192.png`, `Icon-maskable-512.png`.

Asset folders: `img/` (Landing), `Sport-Buddy-Project-transfer/public/` (Admin Vite), `sport_buddy_app/assets/images/` (Flutter), `sport_buddy_app/web/` (Flutter Web icons).

### 2.1 Core Brand & Surface Tokens (Aligned to Logo)

| Token | Role | Light Mode | Dark Mode | Flutter Usage |
| :--- | :--- | :--- | :--- | :--- |
| `--pink` | Primary accent from logo (`BUDDY`), active chips, primary buttons, step circles, marquee | `#fd66c3` | `#fd66c3` | `colorScheme.primary` |
| `--pink-d` | Primary shadow, active borders, Admin white-text CTA fill (`5.50:1`) | `#c02287` | `#c02287` | Button shadow, pressed state |
| `--pink-text` | Accessible pink text links and hero highlight | `#ad1d78` | `#ff8cd4` | `pinkTextOf(context)` |
| `--soft` | Soft pink surface (card 1, panels, chips, table header, hero highlight bg) | `#ffe6f5` | `#3d223a` | `primaryContainer` / tinted card |
| `--blue` | Soft cyan surface (card 2, secondary buttons, activity rows, phone shadow) | `#d8f5fa` | `#163c4a` | `secondaryContainer` / highlight card |
| `--blue-d` | Secondary cyan accent from logo (`SPORT`), focus ring, alternating timeline bars | `#10c0de` | `#10c0de` | `colorScheme.secondary`, focus border |
| `--ink` | Primary text, device frame border, footer background (light) | `#2a2850` | `#fdeef5` | `colorScheme.onSurface` |
| `--muted` | Secondary copy, timestamps, nav links, table/card body | `#5d5b7a` | `#c3b5d3` | `onSurfaceVariant` |
| `--bg` | Page / scaffold background | `#fff8fc` | `#1b1830` | `scaffoldBackgroundColor` |
| `--card` | Elevated card, phone frame, table, badges | `#ffffff` | `#26223f` | `colorScheme.surface` |
| `--line` | Borders, dividers, chip outlines, table rules | `#f2d2e7` | `#43365a` | `colorScheme.outlineVariant` |

> **Footer Note (Dark & Light):** In `index.html`, the web footer uses `#2a2850` (`--ink` in light mode) with `#fff` headings, `#d9cfe8` body copy, and `#bdb2d6` metadata text. In Flutter dark mode, keep the deep indigo footer/header surfaces (`#2a2850` or `#1b1830`) distinct from `#26223f` cards.

### 2.2 Semantic State Tokens (Flutter Forms & Badges)

Pastel-matched states designed to harmonize with `--soft` and `--blue`:

| State | Role | Light Bg | Light Ink / Border | Dark Bg | Dark Ink / Border |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Success** | Join confirmed, spots open, check-in done | `#ddf7ea` | `#1b7a52` / `#5bc997` | `#173a2c` | `#8be6bc` / `#399e71` |
| **Warning** | Few spots left (1–2), pending moderation | `#fff3d1` | `#8a5a00` / `#f2b93b` | `#3d2f14` | `#ffd97d` / `#c99220` |
| **Error** | Court full, cancelled, form validation error | `#ffe1e6` | `#b82545` / `#f05b78` | `#441d28` | `#ff9eb1` / `#d94866` |
| **Info** | Map directions, tips, neutral announcements | `#d8f5fa` | `#00758c` / `#10c0de` | `#163c4a` | `#5ce1f5` / `#10c0de` |

### 2.3 Dark Mode & WCAG AA Contrast Rules

- **Web:** Follows `@media (prefers-color-scheme: dark)` unless `[data-theme="light"]` is set; manual override via `[data-theme="dark"]`.
- **Flutter:** Map both `theme` (`ThemeData.light()`) and `darkTheme` (`ThemeData.dark()`) using `ThemeMode.system` by default, with an optional user toggle.
- `--pink`, `--pink-d`, and `--blue-d` stay constant for fills, borders, and shadows across both modes.
- **Verified WCAG AA Text Overrides (Flutter App & Web):**
  - On `#fd66c3` (`--pink`) buttons, tabs, chips, and badges: use `#2a2850` (`inkLight`, `5.18:1`) instead of `#ffffff` (`2.67:1`).
  - On Web Admin white-text CTA buttons: use `#c02287` (`5.50:1` with `#fff`; hover `#a11a70` `7.25:1`).
  - For pink text links/highlights (`pinkTextOf`): use `#ad1d78` in Light Mode (`5.55:1` on `--soft`, `6.51:1` on `--card`, `5.70:1` on `--blue`) and `#ff8cd4` in Dark Mode (`6.69:1` on `--soft`, `7.20:1` on `--card`, `5.59:1` on `--blue`).
  - For secondary text on light pastel cards (`mutedOnPastelOf`): use `#464466` (`7.85:1` on `--soft`, `8.06:1` on `--blue`).
  - For light-mode control/input outlines (`controlLineOf`): use `#b2709b` (`3.69:1` non-text contrast on white).

---

## 3. Typography

### 3.1 Font Families

- **Display / Headings:** `Bricolage Grotesque` (weights `500`, `800`)
  - Fallback (Web): `'DM Sans', system-ui, sans-serif`
  - Used for: `h1`, `h2`, `h3`, logo wordmark, marquee strip, step numbers, table headers.
- **Body / UI:** `DM Sans` (weights `400`, `500`, `700`)
  - Fallback (Web): `system-ui, sans-serif`
  - Used for: paragraphs, buttons, chips, form labels, metadata, timestamps.

### 3.2 Type Scale

| Role | Web Size | Weight | Line Height | Letter Spacing | Flutter Equivalent |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Hero Title (`h1`) | `clamp(44px, 7vw, 84px)` | `800` | `1.05` | `-0.03em` | `36`–`42sp` (`displayLarge`) |
| Section Title (`h2`) | `clamp(34px, 5vw, 56px)` | `800` | `1.05` | `-0.02em` | `26`–`30sp` (`headlineLarge`) |
| Panel Title (`h3` lg) | `30px` | `800` | `1.05` | `-0.01em` | `22`–`24sp` (`headlineSmall`) |
| Card Title (`h3`) | `20px`–`22px` | `800` | `1.05` | `0` | `18`–`20sp` (`titleLarge`) |
| Hero Lead | `19px` | `500` | `1.6` | `0` | `16`–`17sp` (`bodyLarge`) |
| Body | `17px` | `500` | `1.6` | `0` | `15`–`16sp` (`bodyMedium`) |
| Button | `16px` | `700` | `1.0` | `0` | `15`–`16sp` (`labelLarge`) |
| Card Body / Table | `15px`–`15.5px` | `500` | `1.5` | `0` | `14sp` (`bodySmall`) |
| Chip | `14px` | `600` | `1.2` | `0` | `13`–`14sp` (`labelMedium`) |
| Activity Subtext / Timeline | `13px` | `500` | `1.3` | `0` | `12`–`13sp` (`bodySmall`) |
| Pill Badge (`em`) | `12px` | `700` | `1.0` | `0` | `11`–`12sp` (`labelSmall`) |

---

## 4. Spacing, Radii, Borders & Elevation

### 4.1 Spacing Scale

Use a `4px` base grid across Web and Flutter:
- `4px` — timeline gaps, tight icon/label pairing
- `8px` — chip gap, logo icon gap
- `10px`–`12px` — activity row stack gap, compact inner padding
- `14px`–`16px` — chip/button vertical padding, mobile screen horizontal padding
- `18px`–`22px` — card grid gap, nav padding, container side padding (`wrap`: `0 22px`)
- `24px` — standard card padding
- `30px`–`36px` — panel padding, section lead bottom margin
- `40px` — hero column gap
- `70px`–`80px` — major web section vertical rhythm

### 4.2 Border Radius Tokens

| Token | Value | Usage |
| :--- | :--- | :--- |
| `radius.pill` | `999px` | Buttons, chips, badges, timeline bars, step circles, logo dot |
| `radius.frame` | `38px` | Phone mockup frame |
| `radius.footer` | `36px 36px 0 0` | Footer top corners |
| `radius.panel` | `30px` | Large split panels, Flutter bottom sheet top corners |
| `radius.card` | `26px` | Feature & problem cards |
| `radius.table` | `20px` | Data tables, modal cards |
| `radius.row` | `18px` | Activity list rows, Flutter text inputs |
| `radius.highlight` | `14px` | Hero highlight span background |

### 4.3 Borders & Solid Offset Shadows

No blurred drop shadows. Depth comes from crisp borders and solid offset shadows:

| Style | Definition | Usage |
| :--- | :--- | :--- |
| Primary Button | `box-shadow: 0 6px 0 var(--pink-d)` (hover: `translateY(2px)` + `0 4px 0`) | Primary CTA |
| Secondary Button | `box-shadow: 0 6px 0 var(--blue-d)` (hover: `translateY(2px)` + `0 4px 0`) | Secondary CTA |
| Phone / Hero Card | `border: 3px solid var(--ink); box-shadow: 12px 12px 0 var(--blue)` | Featured mockup card |
| Standard Card | `border: 2px solid var(--line)` | Grid cards, tables, chips |
| Step Divider | `border-left: 3px dashed var(--pink)` | Process steps |
| Focus Ring | `outline: 3px solid var(--blue-d); outline-offset: 3px` | Keyboard `:focus-visible` |

---

## 5. Motion & Interaction

- **Spring Curve (`SportBuddyMotion.spring`):** `Cubic(0.32, 0.72, 0, 1)` for all transitions, tab settles, chip toggles, card entrances, and bottom sheets (no `linear` or default `ease-in-out`).
- **Duration Scale:** `press` `140ms`, `snappy` `240ms`, `standard` `340ms`, `reveal` `420ms`.
- **Button Press & Icon Nudge:** Scale `0.98`, translate down `3px` over `140ms`, reducing bottom shadow from `6px` to `2px`; trailing/leading icon subtly shifts `(2px, -0.5px)` at `1.08×` scale on hover.
- **GPU-Safe Transforms Only:** Animate exclusively `Transform` and `Opacity` (`MotionEntrance` staggered fade-up capped at `6 × 45ms`, `_AnimatedTabStack` tab settle, `AnimatedScale` on cards/chips, `sheetAnimationStyle` on modal sheets).
- **Marquee Strip (Web):** Continuous horizontal slide, `28s linear infinite`, tilted `-1.2deg`.
- **Smooth Scrolling:** Enabled globally on HTML (`scroll-behavior: smooth`).
- **Reduced Motion:** Always honor `@media (prefers-reduced-motion: reduce)` on Web and `MediaQuery.of(context).disableAnimations` in Flutter (resolves all durations to `Duration.zero` and stops animations).
- **Micro-rotations:** Static accents only (`-2deg` hero highlight, `-1.2deg` marquee). Never tilt dense reading cards or forms.

---

## 6. Layout & Responsiveness

- **Web Max Container:** `1080px` centered with `22px` horizontal padding.
- **Responsive Breakpoint:** `max-width: 820px`
  - Hero and split panels collapse from 2 columns to 1 column.
  - Phone demo centers horizontally (`margin: 0 auto`).
  - Nav collapses secondary links (mobile shows logo + final link; Flutter uses bottom nav).
- **Auto-fit Grids:**
  - Cards: `repeat(auto-fit, minmax(250px, 1fr))` with `18px` gap.
  - Steps: `repeat(auto-fit, minmax(200px, 1fr))` with dashed left connectors.
- **Safe Areas:** Use `env(safe-area-inset-top)` / `env(safe-area-inset-bottom)` on Web and `SafeArea` in Flutter.

---

## 7. Component Specs

### 7.1 Web Components (from `index.html`)

- **Navbar:** Horizontal flex (`space-between`), `18px 0` padding. Logo combines `30px` pink radial-gradient ball with `inset 0 0 0 3px var(--pink-d)` + `Bricolage Grotesque 800 22px`.
- **Buttons:**
  - `.btn` (Primary): `--pink` fill, `#fff` bold text, `14px 26px` padding, `999px` radius, `0 6px 0 var(--pink-d)`.
  - `.btn.alt` (Secondary): `--blue` fill, `--ink` bold text, `0 6px 0 var(--blue-d)`.
- **Sport Filter Chips:** Pill shape, `2px solid var(--line)`, `--soft` bg. Selected state (`aria-pressed="true"`): `--pink` fill, `--pink-d` border, `#fff` text.
- **Activity Row (`.act`):** `--blue` fill, `18px` radius, `12px 14px` padding. Left `26px` emoji icon, middle stacked title (`15px` bold) + metadata (`13px` muted), right pill action badge (`--card` bg, `12px` bold).
- **Feature & Problem Cards (`.card`):** `26px` radius, `24px` padding, `2px solid var(--line)`. Surface cycles automatically: `3n+1` (`--soft`), `3n+2` (`--blue`), `3n` (`--card`).
- **Process Steps (`.step`):** Left `3px dashed var(--pink)` border, `42px` circular numbered badge (`--pink` bg, `#fff` bold).
- **Split Panels (`.panel`):** `30px` radius, `34px` padding. Left panel `--soft`, right panel `--blue`.
- **Data Table:** Full width, `20px` radius, `2px solid var(--line)`, `--soft` header cells, wrapped in horizontal scroll container.
- **Timeline (11-week Gantt):** 11-column CSS grid (`min-width: 640px`, scrollable), pill bars `14px` tall alternating `--pink` and `--blue-d`.
- **Footer:** `--ink` background, top corners rounded `36px`, generous vertical padding (`50px 0 40px`).

### 7.2 Flutter Mobile App Patterns

Extend the exact same tokens and tactile style to mobile screens:

- **Bottom Navigation Bar:**
  - Surface: `--card` with top border `2px solid var(--line)`.
  - 4–5 items (e.g., Home, Explore, Map, Chats, Profile).
  - Active item: pill-shaped `--soft` indicator behind icon + `--pink-d` icon/label.
  - Inactive item: `--muted`.
  - Height: `68px`–`76px` inside `SafeArea`.
- **Text Input Fields:**
  - Radius: `18px` (`radius.row`), fill: `--card` (or `--soft` when inactive/search).
  - Default border: `2px solid var(--line)`.
  - Focused border: `2.5px solid var(--blue-d)`.
  - Error border: `2px solid #f05b78` with matching error helper text below.
  - Minimum tap height: `48px`–`52px`.
- **Modal / Bottom Sheet:**
  - Top corners: `30px` (`radius.panel`), surface: `--card`, border top `2px solid var(--line)`.
  - Drag handle: `44px × 5px` pill in `--line`.
  - Used for: activity details, join confirmation, sport filters, photo upload picker.
- **Status Badges:**
  - Pill (`999px`), `11`–`12sp` bold, padding `4px 10px`.
  - Examples: `Open` (Success), `2 spots left` (Warning), `Full` (Error), `New` (`--pink` / `#fff`).
- **Empty & Loading States:**
  - Empty: Centered sport emoji (`40`–`48px`) inside `--soft` circle, `h3` title, muted one-line hint, and primary `.btn` CTA (e.g., "Reset filters").
  - Loading: Rounded skeleton blocks (`18px` / `26px` radius) pulsing softly between `--soft` and `--line` (respect `disableAnimations`).
- **Tap Targets & Accessibility:**
  - Minimum interactive area: `48 × 48dp` in Flutter (wrap chips/badges if visual height is smaller).
  - Always pair icons with semantic labels (`Semantics` widget in Flutter; `aria-label`, `aria-pressed`, `aria-live="polite"` on Web).

---

## 8. Code-Ready Token Snippets

### 8.1 CSS Custom Properties (`index.html` + Semantic Additions)

```css
:root {
  /* Core brand & surfaces */
  --pink: #ff6fae;
  --pink-d: #e0468b;
  --soft: #ffe6f0;
  --blue: #bfe5ff;
  --blue-d: #5fb4ea;
  --ink: #2a2850;
  --muted: #6b6a8c;
  --bg: #fff8fb;
  --card: #ffffff;
  --line: #f6d3e3;

  /* Semantic states */
  --success-bg: #ddf7ea;
  --success-ink: #1b7a52;
  --success-line: #5bc997;
  --warning-bg: #fff3d1;
  --warning-ink: #8a5a00;
  --warning-line: #f2b93b;
  --error-bg: #ffe1e6;
  --error-ink: #b82545;
  --error-line: #f05b78;
  --info-bg: #bfe5ff;
  --info-ink: #1a527a;
  --info-line: #5fb4ea;

  color-scheme: light;
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --soft: #3a2540;
    --blue: #1f3c58;
    --ink: #fdeef5;
    --muted: #c3b5d3;
    --bg: #1b1830;
    --card: #26223f;
    --line: #43365a;

    --success-bg: #173a2c;
    --success-ink: #8be6bc;
    --success-line: #399e71;
    --warning-bg: #3d2f14;
    --warning-ink: #ffd97d;
    --warning-line: #c99220;
    --error-bg: #441d28;
    --error-ink: #ff9eb1;
    --error-line: #d94866;
    --info-bg: #1f3c58;
    --info-ink: #b7e1ff;
    --info-line: #5fb4ea;

    color-scheme: dark;
  }
}

:root[data-theme="dark"] {
  --soft: #3a2540;
  --blue: #1f3c58;
  --ink: #fdeef5;
  --muted: #c3b5d3;
  --bg: #1b1830;
  --card: #26223f;
  --line: #43365a;

  --success-bg: #173a2c;
  --success-ink: #8be6bc;
  --success-line: #399e71;
  --warning-bg: #3d2f14;
  --warning-ink: #ffd97d;
  --warning-line: #c99220;
  --error-bg: #441d28;
  --error-ink: #ff9eb1;
  --error-line: #d94866;
  --info-bg: #1f3c58;
  --info-ink: #b7e1ff;
  --info-line: #5fb4ea;

  color-scheme: dark;
}
```

### 8.2 Flutter `ThemeData`, `Color` & `TextStyle`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class SportBuddyColors {
  // Brand constants (same in light & dark)
  static const Color pink = Color(0xFFFF6FAE);
  static const Color pinkDark = Color(0xFFE0468B);
  static const Color blueDark = Color(0xFF5FB4EA);

  // Light surfaces & ink
  static const Color lightSoft = Color(0xFFFFE6F0);
  static const Color lightBlue = Color(0xFFBFE5FF);
  static const Color lightInk = Color(0xFF2A2850);
  static const Color lightMuted = Color(0xFF6B6A8C);
  static const Color lightBg = Color(0xFFFFF8FB);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightLine = Color(0xFFF6D3E3);

  // Dark surfaces & ink
  static const Color darkSoft = Color(0xFF3A2540);
  static const Color darkBlue = Color(0xFF1F3C58);
  static const Color darkInk = Color(0xFFFDEEF5);
  static const Color darkMuted = Color(0xFFC3B5D3);
  static const Color darkBg = Color(0xFF1B1830);
  static const Color darkCard = Color(0xFF26223F);
  static const Color darkLine = Color(0xFF43365A);

  // Semantic states (light)
  static const Color successBgLight = Color(0xFFDDF7EA);
  static const Color successInkLight = Color(0xFF1B7A52);
  static const Color warningBgLight = Color(0xFFFFF3D1);
  static const Color warningInkLight = Color(0xFF8A5A00);
  static const Color errorBgLight = Color(0xFFFFE1E6);
  static const Color errorInkLight = Color(0xFFB82545);

  // Semantic states (dark)
  static const Color successBgDark = Color(0xFF173A2C);
  static const Color successInkDark = Color(0xFF8BE6BC);
  static const Color warningBgDark = Color(0xFF3D2F14);
  static const Color warningInkDark = Color(0xFFFFD97D);
  static const Color errorBgDark = Color(0xFF441D28);
  static const Color errorInkDark = Color(0xFFFF9EB1);
}

class SportBuddyRadii {
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
  static const BorderRadius frame = BorderRadius.all(Radius.circular(38));
  static const BorderRadius panel = BorderRadius.all(Radius.circular(30));
  static const BorderRadius card = BorderRadius.all(Radius.circular(26));
  static const BorderRadius table = BorderRadius.all(Radius.circular(20));
  static const BorderRadius row = BorderRadius.all(Radius.circular(18));
  static const BorderRadius highlight = BorderRadius.all(Radius.circular(14));
}

class SportBuddyTheme {
  static TextTheme _buildTextTheme(Color ink, Color muted) {
    final display = GoogleFonts.bricolageGrotesqueTextTheme();
    final body = GoogleFonts.dmSansTextTheme();

    return body.copyWith(
      displayLarge: display.displayLarge?.copyWith(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -1.2,
        color: ink,
      ),
      headlineLarge: display.headlineLarge?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -0.6,
        color: ink,
      ),
      titleLarge: display.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.1,
        color: ink,
      ),
      bodyLarge: body.bodyLarge?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: ink,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: muted,
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: SportBuddyColors.lightInk,
      ),
      labelMedium: body.labelMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    );
  }

  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: SportBuddyColors.lightBg,
    colorScheme: const ColorScheme.light(
      primary: SportBuddyColors.pink,
      onPrimary: SportBuddyColors.lightInk,
      primaryContainer: SportBuddyColors.lightSoft,
      onPrimaryContainer: SportBuddyColors.lightInk,
      secondary: SportBuddyColors.blueDark,
      onSecondary: SportBuddyColors.lightInk,
      secondaryContainer: SportBuddyColors.lightBlue,
      onSecondaryContainer: SportBuddyColors.lightInk,
      surface: SportBuddyColors.lightCard,
      onSurface: SportBuddyColors.lightInk,
      onSurfaceVariant: SportBuddyColors.lightMuted,
      outlineVariant: SportBuddyColors.lightLine,
      error: SportBuddyColors.errorInkLight,
      errorContainer: SportBuddyColors.errorBgLight,
    ),
    textTheme: _buildTextTheme(
      SportBuddyColors.lightInk,
      SportBuddyColors.lightMuted,
    ),
    cardTheme: CardThemeData(
      color: SportBuddyColors.lightCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: SportBuddyRadii.card,
        side: const BorderSide(color: SportBuddyColors.lightLine, width: 2),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SportBuddyColors.lightCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: SportBuddyColors.lightLine, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: SportBuddyColors.blueDark, width: 2.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: Color(0xFFF05B78), width: 2),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: SportBuddyColors.lightCard,
      selectedItemColor: SportBuddyColors.pinkDark,
      unselectedItemColor: SportBuddyColors.lightMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: SportBuddyColors.darkBg,
    colorScheme: const ColorScheme.dark(
      primary: SportBuddyColors.pink,
      onPrimary: SportBuddyColors.lightInk,
      primaryContainer: SportBuddyColors.darkSoft,
      onPrimaryContainer: SportBuddyColors.darkInk,
      secondary: SportBuddyColors.blueDark,
      onSecondary: SportBuddyColors.darkInk,
      secondaryContainer: SportBuddyColors.darkBlue,
      onSecondaryContainer: SportBuddyColors.darkInk,
      surface: SportBuddyColors.darkCard,
      onSurface: SportBuddyColors.darkInk,
      onSurfaceVariant: SportBuddyColors.darkMuted,
      outlineVariant: SportBuddyColors.darkLine,
      error: SportBuddyColors.errorInkDark,
      errorContainer: SportBuddyColors.errorBgDark,
    ),
    textTheme: _buildTextTheme(
      SportBuddyColors.darkInk,
      SportBuddyColors.darkMuted,
    ),
    cardTheme: CardThemeData(
      color: SportBuddyColors.darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: SportBuddyRadii.card,
        side: const BorderSide(color: SportBuddyColors.darkLine, width: 2),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SportBuddyColors.darkCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: SportBuddyColors.darkLine, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: SportBuddyColors.blueDark, width: 2.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: Color(0xFFD94866), width: 2),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: SportBuddyColors.darkCard,
      selectedItemColor: SportBuddyColors.pink,
      unselectedItemColor: SportBuddyColors.darkMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );
}
```
