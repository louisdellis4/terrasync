import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/api_services.dart';
import '../services/supabase_service.dart';

class DiagnosticProvider extends ChangeNotifier {
  Parcel? _parcel;
  String _diagId = '';
  String _lang = 'fr';

  int _step = 1;
  List<String> _crops = [];
  List<String> _objectives = [];
  List<String> _constraints = [];
  String _farmSize = '';
  String? _scenarioId;
  List<bool> _actionChecks = List.filled(6, false);

  ApiStatus _climateStatus = ApiStatus.idle;
  ApiStatus _soilStatus = ApiStatus.idle;
  ApiStatus _topoStatus = ApiStatus.idle;
  EnvData? _envData;

  bool _isSatellite = false;
  List<GeoResult> _searchResults = [];
  bool _showDropdown = false;

  // ── Getters ──
  Parcel? get parcel => _parcel;
  int get step => _step;
  String get lang => _lang;
  List<String> get crops => _crops;
  List<String> get objectives => _objectives;
  List<String> get constraints => _constraints;
  String get farmSize => _farmSize;
  String? get scenarioId => _scenarioId;
  List<bool> get actionChecks => _actionChecks;
  ApiStatus get climateStatus => _climateStatus;
  ApiStatus get soilStatus => _soilStatus;
  ApiStatus get topoStatus => _topoStatus;
  EnvData? get envData => _envData;
  bool get isEnvLoading => _climateStatus == ApiStatus.loading || _soilStatus == ApiStatus.loading || _topoStatus == ApiStatus.loading;
  bool get hasEnv => _envData?.climate != null;
  bool get isSatellite => _isSatellite;
  List<GeoResult> get searchResults => _searchResults;
  bool get showDropdown => _showDropdown;

  void init(Parcel parcel, String lang) {
    _parcel = parcel;
    _lang = lang;
    _diagId = const Uuid().v4();
    _step = 1;
    _crops = [];
    _objectives = [];
    _constraints = [];
    _farmSize = parcel.areaHa > 0 ? parcel.areaHa.toStringAsFixed(1) : '';
    _scenarioId = null;
    _actionChecks = List.filled(6, false);
    _envData = parcel.envData;
    if (parcel.envData != null) {
      _climateStatus = parcel.envData!.climate?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
      _soilStatus = parcel.envData!.soil?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
      _topoStatus = parcel.envData!.topo?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
    } else {
      _climateStatus = ApiStatus.idle;
      _soilStatus = ApiStatus.idle;
      _topoStatus = ApiStatus.idle;
    }
    notifyListeners();
  }

  // ── Navigation ──
  void goToStep(int s) { _step = s.clamp(1, 7); notifyListeners(); }
  void nextStep() { if (_step < 7) { _step++; notifyListeners(); } }
  void prevStep() { if (_step > 1) { _step--; notifyListeners(); } }

  // ── Step 2 crops ──
  void toggleCrop(String id) {
    final list = List<String>.from(_crops);
    list.contains(id) ? list.remove(id) : list.add(id);
    _crops = list;
    notifyListeners();
  }

  // ── Step 3 objectives/constraints ──
  void toggleObjective(String id) {
    final list = List<String>.from(_objectives);
    list.contains(id) ? list.remove(id) : list.add(id);
    _objectives = list;
    notifyListeners();
  }

  void toggleConstraint(String id) {
    final list = List<String>.from(_constraints);
    list.contains(id) ? list.remove(id) : list.add(id);
    _constraints = list;
    notifyListeners();
  }

  void setFarmSize(String v) { _farmSize = v; notifyListeners(); }

  // ── Step 4 scenario ──
  void selectScenario(String id) { _scenarioId = id; notifyListeners(); }

  /// Score dynamique selon objectifs
  int getAdjustedScore(String scenId) {
    int base;
    switch (scenId) {
      case 'alley': base = 92; break;
      case 'silvo': base = 85; break;
      case 'hedge': base = 78; break;
      default: base = 80;
    }
    if (scenId == 'alley' && _objectives.contains('carbon')) base += 5;
    if (scenId == 'hedge' && _objectives.contains('biodiv')) base += 5;
    if (scenId == 'silvo' && _objectives.contains('shade')) base += 10;
    return base.clamp(0, 99);
  }

  // ── Step 7 action plan ──
  void toggleActionCheck(int i) {
    _actionChecks = List.from(_actionChecks);
    _actionChecks[i] = !_actionChecks[i];
    notifyListeners();
  }

  // ── Env data ──
  Future<void> fetchEnvData() async {
    if (_parcel == null) return;
    _climateStatus = ApiStatus.loading;
    _soilStatus = ApiStatus.loading;
    _topoStatus = ApiStatus.loading;
    _envData = null;
    notifyListeners();

    try {
      final env = await EnvService.fetchAll(_parcel!.lat, _parcel!.lng, lang: _lang);
      _envData = env;
      _climateStatus = env.climate?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
      _soilStatus = env.soil?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
      _topoStatus = env.topo?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
    } catch (_) {
      _envData = await EnvService.fallbackAll(_parcel!.lat, _parcel!.lng, lang: _lang);
      _climateStatus = ApiStatus.fallback;
      _soilStatus = ApiStatus.fallback;
      _topoStatus = ApiStatus.fallback;
    }
    notifyListeners();
  }

  // ── Complete diagnostic ──
  Future<void> complete() async {
    if (SupabaseService.isConfigured && SupabaseService.isLoggedIn && _parcel != null && _scenarioId != null) {
      try {
        await SupabaseService.completeDiagnostic(_diagId, scenarioId: _scenarioId!, crops: _crops, objectives: _objectives, constraints: _constraints, farmSize: double.tryParse(_farmSize) ?? 0);
      } catch (_) {}
    }
  }

  // ── Map ──
  void toggleSatellite() { _isSatellite = !_isSatellite; notifyListeners(); }

  Future<void> search(String query) async {
    if (query.length < 3) { _searchResults = []; _showDropdown = false; notifyListeners(); return; }
    _searchResults = await GeocodingService.search(query, lang: _lang);
    _showDropdown = _searchResults.isNotEmpty;
    notifyListeners();
  }

  void closeDropdown() { _showDropdown = false; notifyListeners(); }

  Project toProject() => Project(
    pinLat: _parcel?.lat,
    pinLng: _parcel?.lng,
    locationName: _parcel?.locationName ?? '',
    coords: _parcel?.coords ?? '',
    envData: _envData,
    crops: _crops,
    objectives: _objectives,
    constraints: _constraints,
    farmSize: _farmSize,
    scenarioId: _scenarioId,
  );
}
