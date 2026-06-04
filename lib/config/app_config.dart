class AppConfig {
  // ── Clés API ── (temporaire — à sortir via --dart-define en prod)
  static const String openWeatherKey = '';
  static const String supabaseUrl = '';
  static const String supabaseAnonKey =
      ';


  // ── API URLs ──
  static const String nominatimUrl    = 'https://nominatim.openstreetmap.org';
  static const String soilGridsUrl    = 'https://rest.isric.org/soilgrids/v2.0/properties/query';
  static const String ignAltiUrl      = 'https://api.open-elevation.com/api/v1/lookup';
  static const String openWeatherUrl  = 'https://api.openweathermap.org/data/2.5/weather';

  // ── Tiles ──
  // tile.openstreetmap.org : serveur unique, pas de {s} subdomain
  static const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String satTileUrl =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

  // ── Timeouts ──
  static const Duration apiTimeout    = Duration(seconds: 10);
  static const Duration searchDebounce = Duration(milliseconds: 450);

  // ── App ──
  static const String appVersion        = '3.0.0';
  static const String nominatimUserAgent = 'TerraSync/$appVersion (contact@terrasync.eu)';
}
