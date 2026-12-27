import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class SportBuddyColors {
  // Brand constants aligned to logo (#10C0DE cyan + #FD66C3 pink)
  static const Color pink = Color(0xFFFD66C3);
  static const Color pinkDark = Color(0xFFC02287);
  static const Color pinkTextLight = Color(0xFFAD1D78);
  static const Color pinkTextDark = Color(0xFFFF8CD4);
  static const Color blueDark = Color(0xFF10C0DE);
  static const Color lightMutedOnPastel = Color(0xFF464466);
  static const Color lightControlLine = Color(0xFFB2709B);

  // Light mode surfaces and ink
  static const Color lightSoft = Color(0xFFFFE6F5);
  static const Color lightBlue = Color(0xFFD8F5FA);
  static const Color lightInk = Color(0xFF2A2850);
  static const Color lightMuted = Color(0xFF5D5B7A);
  static const Color lightBg = Color(0xFFFFF8FC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightLine = Color(0xFFF2D2E7);

  // Dark mode surfaces and ink
  static const Color darkSoft = Color(0xFF3D223A);
  static const Color darkBlue = Color(0xFF163C4A);
  static const Color darkInk = Color(0xFFFDEEF5);
  static const Color darkMuted = Color(0xFFC3B5D3);
  static const Color darkBg = Color(0xFF1B1830);
  static const Color darkCard = Color(0xFF26223F);
  static const Color darkLine = Color(0xFF43365A);
  static const Color phoneBackdropLight = Color(0xFFFFEBF6);
  static const Color phoneBackdropDark = Color(0xFF141125);

  // Semantic states (Light)
  static const Color successBgLight = Color(0xFFDDF7EA);
  static const Color successInkLight = Color(0xFF1B7A52);
  static const Color successLineLight = Color(0xFF5BC997);
  static const Color warningBgLight = Color(0xFFFFF3D1);
  static const Color warningInkLight = Color(0xFF8A5A00);
  static const Color warningLineLight = Color(0xFFF2B93B);
  static const Color errorBgLight = Color(0xFFFFE1E6);
  static const Color errorInkLight = Color(0xFFB82545);
  static const Color errorLineLight = Color(0xFFF05B78);
  static const Color infoBgLight = Color(0xFFD8F5FA);
  static const Color infoInkLight = Color(0xFF00758C);
  static const Color infoLineLight = Color(0xFF10C0DE);

  // Semantic states (Dark)
  static const Color successBgDark = Color(0xFF173A2C);
  static const Color successInkDark = Color(0xFF8BE6BC);
  static const Color successLineDark = Color(0xFF399E71);
  static const Color warningBgDark = Color(0xFF3D2F14);
  static const Color warningInkDark = Color(0xFFFFD97D);
  static const Color warningLineDark = Color(0xFFC99220);
  static const Color errorBgDark = Color(0xFF441D28);
  static const Color errorInkDark = Color(0xFFFF9EB1);
  static const Color errorLineDark = Color(0xFFD94866);
  static const Color infoBgDark = Color(0xFF163C4A);
  static const Color infoInkDark = Color(0xFF5CE1F5);
  static const Color infoLineDark = Color(0xFF10C0DE);

  static Color softOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSoft : lightSoft;

  static Color blueOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBlue : lightBlue;

  static Color inkOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkInk : lightInk;

  static Color mutedOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkMuted : lightMuted;

  static Color bgOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBg : lightBg;

  static Color cardOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkCard : lightCard;

  static Color lineOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkLine : lightLine;

  static Color controlLineOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkLine
          : lightControlLine;

  static Color pinkTextOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? pinkTextDark
          : pinkTextLight;

  static Color mutedOnPastelOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkMuted
          : lightMutedOnPastel;

  static Color warningBgOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? warningBgDark
          : warningBgLight;

  static Color warningInkOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? warningInkDark
          : warningInkLight;

  static Color warningLineOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? warningLineDark
          : warningLineLight;

  static Color phoneBackdropOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? phoneBackdropDark
          : phoneBackdropLight;

  static Color successBgOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? successBgDark
          : successBgLight;

  static Color successInkOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? successInkDark
          : successInkLight;

  static Color successLineOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? successLineDark
          : successLineLight;

  static Color errorBgOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? errorBgDark
          : errorBgLight;

  static Color errorInkOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? errorInkDark
          : errorInkLight;

  static Color errorLineOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? errorLineDark
          : errorLineLight;

  static Color infoBgOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? infoBgDark
          : infoBgLight;

  static Color infoInkOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? infoInkDark
          : infoInkLight;

  static Color infoLineOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? infoLineDark
          : infoLineLight;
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

class SportBuddyMotion {
  static const Curve spring = Cubic(0.32, 0.72, 0, 1);
  static const Duration press = Duration(milliseconds: 140);
  static const Duration snappy = Duration(milliseconds: 240);
  static const Duration standard = Duration(milliseconds: 340);
  static const Duration reveal = Duration(milliseconds: 420);

  static Duration resolve(BuildContext context, Duration duration) =>
      MediaQuery.of(context).disableAnimations ? Duration.zero : duration;

  static AnimationStyle sheetStyle(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return AnimationStyle.noAnimation;
    }
    return const AnimationStyle(
      duration: standard,
      reverseDuration: snappy,
      curve: spring,
      reverseCurve: spring,
    );
  }
}

class SportBuddyShadows {
  static List<BoxShadow> primaryButton({bool pressed = false}) => [
    BoxShadow(
      color: SportBuddyColors.pinkDark,
      offset: Offset(0, pressed ? 2 : 6),
      blurRadius: 0,
    ),
  ];

  static List<BoxShadow> secondaryButton({bool pressed = false}) => [
    BoxShadow(
      color: SportBuddyColors.blueDark,
      offset: Offset(0, pressed ? 2 : 6),
      blurRadius: 0,
    ),
  ];

  static List<BoxShadow> phoneFrame(BuildContext context) => [
    BoxShadow(
      color: SportBuddyColors.blueOf(context),
      offset: const Offset(12, 12),
      blurRadius: 0,
    ),
  ];

  static List<BoxShadow> featuredCard(BuildContext context) => [
    BoxShadow(
      color: SportBuddyColors.blueOf(context),
      offset: const Offset(6, 6),
      blurRadius: 0,
    ),
  ];
}

class SportBuddyTheme {
  static TextTheme _buildTextTheme(Color ink, Color muted) {
    final base = GoogleFonts.dmSansTextTheme();

    // Call GoogleFonts directly per weight so Web CanvasKit loads true
    // w500/w600/w700/w800 font files instead of falling back to w400.
    return base.copyWith(
      displayLarge: GoogleFonts.bricolageGrotesque(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -1.2,
        color: ink,
      ),
      headlineLarge: GoogleFonts.bricolageGrotesque(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -0.6,
        color: ink,
      ),
      headlineSmall: GoogleFonts.bricolageGrotesque(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.08,
        letterSpacing: -0.2,
        color: ink,
      ),
      titleLarge: GoogleFonts.bricolageGrotesque(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.1,
        color: ink,
      ),
      titleMedium: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: ink,
      ),
      titleSmall: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: ink,
      ),
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 17,
        fontWeight: FontWeight.w500,
        height: 1.6,
        color: ink,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: muted,
      ),
      bodySmall: GoogleFonts.dmSans(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: muted,
      ),
      labelLarge: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.0,
        color: SportBuddyColors.lightInk,
      ),
      labelMedium: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: ink,
      ),
      labelSmall: GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.0,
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
    hoverColor: SportBuddyColors.lightSoft.withValues(alpha: 0.45),
    focusColor: SportBuddyColors.blueDark.withValues(alpha: 0.14),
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
      hoverColor: SportBuddyColors.lightSoft.withValues(alpha: 0.35),
      focusColor: SportBuddyColors.lightCard,
      prefixIconColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.error)) {
          return SportBuddyColors.errorInkLight;
        }
        if (states.contains(WidgetState.focused)) {
          return SportBuddyColors.lightInk;
        }
        return SportBuddyColors.lightMuted;
      }),
      suffixIconColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.error)) {
          return SportBuddyColors.errorInkLight;
        }
        return SportBuddyColors.lightInk;
      }),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(
          color: SportBuddyColors.lightControlLine,
          width: 2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: SportBuddyColors.blueDark, width: 2.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: SportBuddyColors.errorLineLight, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: SportBuddyColors.errorInkLight, width: 2.5),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: SportBuddyColors.lightInk,
        side: const BorderSide(
          color: SportBuddyColors.lightControlLine,
          width: 2,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: SportBuddyRadii.row,
        ),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: SportBuddyColors.lightCard,
      selectedItemColor: SportBuddyColors.pinkTextLight,
      unselectedItemColor: SportBuddyColors.lightMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: SportBuddyColors.lightInk,
      contentTextStyle: TextStyle(color: Colors.white, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: SportBuddyRadii.row),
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
    hoverColor: SportBuddyColors.darkSoft.withValues(alpha: 0.6),
    focusColor: SportBuddyColors.blueDark.withValues(alpha: 0.2),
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
      hoverColor: SportBuddyColors.darkSoft.withValues(alpha: 0.4),
      focusColor: SportBuddyColors.darkCard,
      prefixIconColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.error)) {
          return SportBuddyColors.errorInkDark;
        }
        if (states.contains(WidgetState.focused)) {
          return SportBuddyColors.darkInk;
        }
        return SportBuddyColors.darkMuted;
      }),
      suffixIconColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.error)) {
          return SportBuddyColors.errorInkDark;
        }
        return SportBuddyColors.darkInk;
      }),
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
        borderSide: const BorderSide(color: SportBuddyColors.errorLineDark, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: SportBuddyRadii.row,
        borderSide: const BorderSide(color: SportBuddyColors.errorInkDark, width: 2.5),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: SportBuddyColors.darkInk,
        side: const BorderSide(
          color: SportBuddyColors.darkLine,
          width: 2,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: SportBuddyRadii.row,
        ),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: SportBuddyColors.darkCard,
      selectedItemColor: SportBuddyColors.pinkTextDark,
      unselectedItemColor: SportBuddyColors.darkMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: SportBuddyColors.darkCard,
      contentTextStyle: TextStyle(
        color: SportBuddyColors.darkInk,
        fontSize: 14,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: SportBuddyRadii.row,
        side: BorderSide(color: SportBuddyColors.darkLine, width: 1.5),
      ),
    ),
  );
}
