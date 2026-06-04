import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api_services.dart';

/// ══════════════════════════════════════════
/// STATE MANAGEMENT — Provider principal
/// ══════════════════════════════════════════
class ProjectProvider extends ChangeNotifier {
  // ── Langue ──
  String _lang = 'fr';
  String get lang => _lang;
  void setLang(String l) {
    _lang = l;
    notifyListeners();
    _savePrefs();
  }

  // ── Navigation ──
  static const _order = [
    'lang', 'landing', 'auth', 'parcel', 'crops',
    'objectives', 'scenarios', 'design', 'funding', 'next',
  ];
  String _screen = 'lang';
  String get screen => _screen;
  bool _forward = true;
  bool get isForward => _forward;

  void go(String s) {
    final from = _order.indexOf(_screen);
    final to = _order.indexOf(s);
    _forward = to >= from;
    _screen = s;
    notifyListeners();
  }

  // ── Projet ──
  Project _project = Project();
  Project get project => _project;

  // ── API Status ──
  ApiStatus climateStatus = ApiStatus.idle;
  ApiStatus soilStatus = ApiStatus.idle;
  ApiStatus topoStatus = ApiStatus.idle;
  bool get isLoading =>
      climateStatus == ApiStatus.loading ||
      soilStatus == ApiStatus.loading ||
      topoStatus == ApiStatus.loading;

  // ── Recherche ──
  List<GeoResult> searchResults = [];
  bool showDropdown = false;

  // ── Carte ──
  bool isSatellite = false;
  void toggleSatellite() {
    isSatellite = !isSatellite;
    notifyListeners();
  }

  // ── Actions ──

  /// Rechercher une adresse
  Future<void> search(String query) async {
    if (query.length < 3) {
      searchResults = [];
      showDropdown = false;
      notifyListeners();
      return;
    }
    searchResults = await GeocodingService.search(query, lang: _lang);
    showDropdown = searchResults.isNotEmpty;
    notifyListeners();
  }

  /// Sélectionner un lieu (depuis résultat ou clic carte)
  Future<void> selectLocation(double lat, double lng, {String? name}) async {
    _project.pinLat = lat;
    _project.pinLng = lng;
    _project.coords = '${lat.toStringAsFixed(4)}°N, ${lng.toStringAsFixed(4)}°E';
    showDropdown = false;
    notifyListeners();

    // Reverse geocoding si pas de nom
    if (name == null || name.isEmpty) {
      name = await GeocodingService.reverse(lat, lng, lang: _lang);
    }
    _project.locationName = name;
    notifyListeners();

    // Fetch environnemental parallèle
    await fetchEnvData(lat, lng);
  }

  /// Charger les données environnementales
  Future<void> fetchEnvData(double lat, double lng) async {
    climateStatus = ApiStatus.loading;
    soilStatus = ApiStatus.loading;
    topoStatus = ApiStatus.loading;
    _project.envData = null; // null → shimmer ; EnvData() avec champs nulls créait des NPE
    notifyListeners();

    try {
      final env = await EnvService.fetchAll(lat, lng, lang: _lang);
      _project.envData = env;

      debugPrint('fetchEnvData OK — climate=${env.climate?.ok} soil=${env.soil?.ok} topo=${env.topo?.ok}');
      debugPrint('  soil.texture=${env.soil?.texture}  soil.clay=${env.soil?.clay}');

      climateStatus = env.climate?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
      soilStatus    = env.soil?.ok    == true ? ApiStatus.ok : ApiStatus.fallback;
      topoStatus    = env.topo?.ok    == true ? ApiStatus.ok : ApiStatus.fallback;
    } catch (e) {
      debugPrint('fetchEnvData ERROR: $e');
      // Forcer un fallback visible plutôt que de rester en shimmer infini
      _project.envData = await EnvService.fallbackAll(lat, lng, lang: _lang);
      climateStatus = ApiStatus.fallback;
      soilStatus    = ApiStatus.fallback;
      topoStatus    = ApiStatus.fallback;
    }
    notifyListeners();
  }

  /// Toggle sélection (crops, objectives, constraints)
  void toggleSelection(String field, String id) {
    List<String> list;
    switch (field) {
      case 'crops':
        list = List.from(_project.crops);
        break;
      case 'objectives':
        list = List.from(_project.objectives);
        break;
      case 'constraints':
        list = List.from(_project.constraints);
        break;
      default:
        return;
    }
    if (list.contains(id)) {
      list.remove(id);
    } else {
      list.add(id);
    }
    switch (field) {
      case 'crops':
        _project.crops = list;
        break;
      case 'objectives':
        _project.objectives = list;
        break;
      case 'constraints':
        _project.constraints = list;
        break;
    }
    notifyListeners();
  }

  void setFarmSize(String v) {
    _project.farmSize = v;
    notifyListeners();
  }

  void selectScenario(String id) {
    _project.scenarioId = id;
    notifyListeners();
  }

  /// Réinitialiser le projet
  void reset() {
    _project = Project();
    climateStatus = ApiStatus.idle;
    soilStatus = ApiStatus.idle;
    topoStatus = ApiStatus.idle;
    searchResults = [];
    showDropdown = false;
    _screen = 'landing';
    notifyListeners();
  }

  // ── Persistance locale ──
  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('lang', _lang);
    prefs.setBool('langSeen', true);
  }

  Future<void> loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _lang = prefs.getString('lang') ?? 'fr';
    if (prefs.getBool('langSeen') == true) {
      _screen = 'landing';
    }
    notifyListeners();
  }
}
