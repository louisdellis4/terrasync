import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/api_services.dart';
import '../services/supabase_service.dart';

class ParcelProvider extends ChangeNotifier {
  final List<Parcel> _parcels = [];
  Parcel? _current;
  bool _isLoading = false;
  ApiStatus _climateStatus = ApiStatus.idle;
  ApiStatus _soilStatus = ApiStatus.idle;
  ApiStatus _topoStatus = ApiStatus.idle;
  List<GeoResult> _searchResults = [];
  bool _showDropdown = false;
  bool _isSatellite = false;
  final List<Activity> _activities = [];

  List<Parcel> get parcels => List.unmodifiable(_parcels);
  Parcel? get current => _current;
  bool get isLoading => _isLoading;
  ApiStatus get climateStatus => _climateStatus;
  ApiStatus get soilStatus => _soilStatus;
  ApiStatus get topoStatus => _topoStatus;
  bool get isEnvLoading => _climateStatus == ApiStatus.loading || _soilStatus == ApiStatus.loading || _topoStatus == ApiStatus.loading;
  List<GeoResult> get searchResults => _searchResults;
  bool get showDropdown => _showDropdown;
  bool get isSatellite => _isSatellite;
  List<Activity> get activities => List.unmodifiable(_activities);

  double get totalAreaHa => _parcels.fold(0.0, (sum, p) => sum + p.areaHa);
  int get completedDiagnostics => _parcels.fold(0, (sum, p) => sum + p.completedDiagnostics);

  void toggleSatellite() { _isSatellite = !_isSatellite; notifyListeners(); }

  Future<void> loadParcels(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      if (SupabaseService.isConfigured && SupabaseService.isLoggedIn) {
        final loaded = await SupabaseService.getParcels();
        _parcels.clear();
        _parcels.addAll(loaded);
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadActivities() async {
    try {
      if (SupabaseService.isConfigured && SupabaseService.isLoggedIn) {
        final loaded = await SupabaseService.getActivities();
        _activities.clear();
        _activities.addAll(loaded);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<Parcel> createParcel({required String userId, required String name, required double lat, required double lng, required String locationName, double areaHa = 0, String lang = 'fr'}) async {
    final coords = '${lat.toStringAsFixed(4)}°N, ${lng.toStringAsFixed(4)}°E';
    Parcel parcel;

    if (SupabaseService.isConfigured && SupabaseService.isLoggedIn) {
      final created = await SupabaseService.createParcel(name: name, lat: lat, lng: lng, locationName: locationName, coords: coords, areaHa: areaHa);
      parcel = created ?? _makeLocalParcel(userId: userId, name: name, lat: lat, lng: lng, locationName: locationName, coords: coords, areaHa: areaHa);
    } else {
      parcel = _makeLocalParcel(userId: userId, name: name, lat: lat, lng: lng, locationName: locationName, coords: coords, areaHa: areaHa);
    }

    _parcels.insert(0, parcel);
    _current = parcel;
    _activities.insert(0, Activity(id: const Uuid().v4(), type: 'parcel_created', messageFr: 'Parcelle "$name" créée', messageEn: 'Parcel "$name" created', parcelId: parcel.id, createdAt: DateTime.now()));
    notifyListeners();

    // Auto-load env data
    unawaited(loadEnvData(parcel.id, lat, lng, lang: lang));
    return parcel;
  }

  Parcel _makeLocalParcel({required String userId, required String name, required double lat, required double lng, required String locationName, required String coords, required double areaHa}) {
    final now = DateTime.now();
    return Parcel(id: const Uuid().v4(), userId: userId, name: name, lat: lat, lng: lng, locationName: locationName, coords: coords, areaHa: areaHa, createdAt: now, updatedAt: now);
  }

  Future<void> deleteParcel(String id) async {
    _parcels.removeWhere((p) => p.id == id);
    if (_current?.id == id) _current = null;
    notifyListeners();
    if (SupabaseService.isConfigured && SupabaseService.isLoggedIn) {
      await SupabaseService.deleteParcel(id);
    }
  }

  void setCurrent(Parcel p) {
    _current = p;
    notifyListeners();
  }

  Future<void> loadEnvData(String parcelId, double lat, double lng, {String lang = 'fr'}) async {
    final idx = _parcels.indexWhere((p) => p.id == parcelId);
    _climateStatus = ApiStatus.loading;
    _soilStatus = ApiStatus.loading;
    _topoStatus = ApiStatus.loading;
    notifyListeners();

    try {
      final env = await EnvService.fetchAll(lat, lng, lang: lang);
      _climateStatus = env.climate?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
      _soilStatus = env.soil?.ok == true ? ApiStatus.ok : ApiStatus.fallback;
      _topoStatus = env.topo?.ok == true ? ApiStatus.ok : ApiStatus.fallback;

      if (idx >= 0) {
        _parcels[idx].envData = env;
        if (_current?.id == parcelId) _current = _parcels[idx];
      }
      _activities.insert(0, Activity(id: const Uuid().v4(), type: 'env_data_loaded', messageFr: 'Données environnementales chargées', messageEn: 'Environmental data loaded', parcelId: parcelId, createdAt: DateTime.now()));

      if (SupabaseService.isConfigured && SupabaseService.isLoggedIn && idx >= 0) {
        await SupabaseService.updateParcel(_parcels[idx]);
      }
    } catch (e) {
      final env = await EnvService.fallbackAll(lat, lng, lang: lang);
      _climateStatus = ApiStatus.fallback;
      _soilStatus = ApiStatus.fallback;
      _topoStatus = ApiStatus.fallback;
      if (idx >= 0) {
        _parcels[idx].envData = env;
        if (_current?.id == parcelId) _current = _parcels[idx];
      }
    }
    notifyListeners();
  }

  void updateParcelStatus(String parcelId, String status) {
    final idx = _parcels.indexWhere((p) => p.id == parcelId);
    if (idx >= 0) {
      _parcels[idx].status = status;
      _parcels[idx].updatedAt = DateTime.now();
      if (_current?.id == parcelId) _current = _parcels[idx];
      notifyListeners();
    }
  }

  void addDiagnosticToParcel(String parcelId, DiagnosticSummary diag) {
    final idx = _parcels.indexWhere((p) => p.id == parcelId);
    if (idx >= 0) {
      _parcels[idx].diagnostics = [diag, ..._parcels[idx].diagnostics];
      _parcels[idx].status = 'in_progress';
      if (_current?.id == parcelId) _current = _parcels[idx];
      notifyListeners();
    }
  }

  void completeDiagnosticOnParcel(String parcelId, String diagId, String scenarioId) {
    final idx = _parcels.indexWhere((p) => p.id == parcelId);
    if (idx >= 0) {
      final diagIdx = _parcels[idx].diagnostics.indexWhere((d) => d.id == diagId);
      if (diagIdx >= 0) {
        _parcels[idx].diagnostics[diagIdx].status = 'completed';
      }
      _parcels[idx].status = 'completed';
      if (_current?.id == parcelId) _current = _parcels[idx];
      _activities.insert(0, Activity(id: const Uuid().v4(), type: 'diagnostic_completed', messageFr: 'Diagnostic terminé sur ${_parcels[idx].name}', messageEn: 'Diagnostic completed on ${_parcels[idx].name}', parcelId: parcelId, createdAt: DateTime.now()));
      notifyListeners();
    }
  }

  // ── Search ──
  Future<void> search(String query, {String lang = 'fr'}) async {
    if (query.length < 3) { _searchResults = []; _showDropdown = false; notifyListeners(); return; }
    _searchResults = await GeocodingService.search(query, lang: lang);
    _showDropdown = _searchResults.isNotEmpty;
    notifyListeners();
  }

  void closeDropdown() { _showDropdown = false; notifyListeners(); }
}

void unawaited(Future<void> future) {}
