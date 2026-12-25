class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );
  // Require explicit opt-in so AndroidManifest.xml / web/index.html are configured first.
  static const bool enableGoogleMaps = bool.fromEnvironment('ENABLE_GOOGLE_MAPS');

  static bool get isSupabaseConfigured =>
      supabaseUrl.trim().isNotEmpty &&
      supabaseAnonKey.trim().isNotEmpty &&
      !supabaseUrl.contains('your-project-id');

  static bool get hasGoogleMapsKey =>
      enableGoogleMaps &&
      googleMapsApiKey.trim().isNotEmpty &&
      !googleMapsApiKey.contains('your-google-maps-api-key');

  static const String photoBucket = 'activity-photos';
  static const double desktopPhoneMaxWidth = 430;
}
