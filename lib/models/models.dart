// ══════════════════════════════════════════
// MODÈLES DE DONNÉES
// ══════════════════════════════════════════

class GeoResult {
  final double lat, lng;
  final String label, full;
  GeoResult({required this.lat, required this.lng, required this.label, required this.full});
}

enum ApiStatus { idle, loading, ok, fallback, error }

class ClimateData {
  final bool ok;
  final String temp, humidity, wind, weather, precip;
  final String? feels;
  ClimateData({required this.ok, required this.temp, required this.humidity, required this.wind, required this.weather, required this.precip, this.feels});
}

class SoilData {
  final bool ok;
  final String texture, clay, soc, ph, bdod, depth;
  SoilData({required this.ok, required this.texture, required this.clay, required this.soc, required this.ph, required this.bdod, required this.depth});
}

class TopoData {
  final bool ok;
  final String elev, slope, aspect;
  TopoData({required this.ok, required this.elev, required this.slope, required this.aspect});
}

class EnvData {
  final ClimateData? climate;
  final SoilData? soil;
  final TopoData? topo;
  EnvData({this.climate, this.soil, this.topo});

  Map<String, dynamic> toJson() => {
    if (climate != null) 'climate': {'ok': climate!.ok, 'temp': climate!.temp, 'feels': climate!.feels, 'humidity': climate!.humidity, 'wind': climate!.wind, 'weather': climate!.weather, 'precip': climate!.precip},
    if (soil != null) 'soil': {'ok': soil!.ok, 'texture': soil!.texture, 'clay': soil!.clay, 'soc': soil!.soc, 'ph': soil!.ph, 'bdod': soil!.bdod, 'depth': soil!.depth},
    if (topo != null) 'topo': {'ok': topo!.ok, 'elev': topo!.elev, 'slope': topo!.slope, 'aspect': topo!.aspect},
  };

  factory EnvData.fromJson(Map<String, dynamic> j) => EnvData(
    climate: j['climate'] != null ? ClimateData(ok: j['climate']['ok'] ?? false, temp: j['climate']['temp'] ?? '—', feels: j['climate']['feels'], humidity: j['climate']['humidity'] ?? '—', wind: j['climate']['wind'] ?? '—', weather: j['climate']['weather'] ?? '—', precip: j['climate']['precip'] ?? '—') : null,
    soil: j['soil'] != null ? SoilData(ok: j['soil']['ok'] ?? false, texture: j['soil']['texture'] ?? '—', clay: j['soil']['clay'] ?? '—', soc: j['soil']['soc'] ?? '—', ph: j['soil']['ph'] ?? '—', bdod: j['soil']['bdod'] ?? '—', depth: j['soil']['depth'] ?? '—') : null,
    topo: j['topo'] != null ? TopoData(ok: j['topo']['ok'] ?? false, elev: j['topo']['elev'] ?? '—', slope: j['topo']['slope'] ?? '—', aspect: j['topo']['aspect'] ?? '—') : null,
  );
}

class Crop {
  final String id, fr, en, subFr, subEn;
  const Crop({required this.id, required this.fr, required this.en, required this.subFr, required this.subEn});
  String name(String l) => l == 'fr' ? fr : en;
  String sub(String l) => l == 'fr' ? subFr : subEn;
}

class CropCategory {
  final String label;
  final List<Crop> crops;
  const CropCategory({required this.label, required this.crops});
}

class Objective {
  final String id, icon, fr, en;
  const Objective({required this.id, required this.icon, required this.fr, required this.en});
  String name(String l) => l == 'fr' ? fr : en;
}

class Constraint {
  final String id, fr, en;
  const Constraint({required this.id, required this.fr, required this.en});
  String name(String l) => l == 'fr' ? fr : en;
}

class Scenario {
  final String id, fr, en, descFr, descEn, typeFr, typeEn, speciesFr, speciesEn, densityFr, densityEn, spacing, cropsFr, cropsEn;
  final List<String> benefitsFr, benefitsEn;
  final int score;
  const Scenario({required this.id, required this.fr, required this.en, required this.descFr, required this.descEn, required this.typeFr, required this.typeEn, required this.speciesFr, required this.speciesEn, required this.densityFr, required this.densityEn, required this.spacing, required this.cropsFr, required this.cropsEn, required this.benefitsFr, required this.benefitsEn, required this.score});
  String name(String l) => l == 'fr' ? fr : en;
  String desc(String l) => l == 'fr' ? descFr : descEn;
  String type(String l) => l == 'fr' ? typeFr : typeEn;
  String species(String l) => l == 'fr' ? speciesFr : speciesEn;
  String density(String l) => l == 'fr' ? densityFr : densityEn;
  String crops(String l) => l == 'fr' ? cropsFr : cropsEn;
  List<String> benefits(String l) => l == 'fr' ? benefitsFr : benefitsEn;
}

class FundingProgram {
  final String name, fr, en, maxFund, type;
  final int eligible, total;
  const FundingProgram({required this.name, required this.fr, required this.en, required this.eligible, required this.total, required this.maxFund, required this.type});
  String desc(String l) => l == 'fr' ? fr : en;
}

// ── Projet (legacy PDF compatibility) ──
class Project {
  double? pinLat, pinLng;
  String locationName;
  String coords;
  EnvData? envData;
  List<String> crops;
  List<String> objectives;
  List<String> constraints;
  String farmSize;
  String? scenarioId;

  Project({this.pinLat, this.pinLng, this.locationName = '', this.coords = '', this.envData, this.crops = const [], this.objectives = const [], this.constraints = const [], this.farmSize = '', this.scenarioId});

  bool get hasPin => pinLat != null && pinLng != null;
  bool get hasEnv => envData?.climate != null;

  Map<String, dynamic> toJson() => {'pinLat': pinLat, 'pinLng': pinLng, 'locationName': locationName, 'coords': coords, 'crops': crops, 'objectives': objectives, 'constraints': constraints, 'farmSize': farmSize, 'scenarioId': scenarioId, if (envData != null) 'envData': envData!.toJson()};

  factory Project.fromJson(Map<String, dynamic> j) => Project(pinLat: j['pinLat']?.toDouble(), pinLng: j['pinLng']?.toDouble(), locationName: j['locationName'] ?? '', coords: j['coords'] ?? '', envData: j['envData'] != null ? EnvData.fromJson(j['envData']) : null, crops: List<String>.from(j['crops'] ?? []), objectives: List<String>.from(j['objectives'] ?? []), constraints: List<String>.from(j['constraints'] ?? []), farmSize: j['farmSize'] ?? '', scenarioId: j['scenarioId']);
}

// ══════════════════════════════════════════
// NOUVEAUX MODÈLES v3
// ══════════════════════════════════════════

class UserProfile {
  final String id;
  final String email;
  final String fullName;
  final String? farmName;
  final String? department;
  final String lang;
  final DateTime createdAt;

  UserProfile({required this.id, required this.email, required this.fullName, this.farmName, this.department, this.lang = 'fr', required this.createdAt});

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.isEmpty || fullName.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts.last[0]}'.toUpperCase();
  }

  String get firstName => fullName.split(' ').first;

  UserProfile copyWith({String? fullName, String? farmName, String? department, String? lang}) => UserProfile(id: id, email: email, fullName: fullName ?? this.fullName, farmName: farmName ?? this.farmName, department: department ?? this.department, lang: lang ?? this.lang, createdAt: createdAt);

  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'full_name': fullName, 'farm_name': farmName, 'department': department, 'lang': lang};

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(id: j['id'] ?? '', email: j['email'] ?? '', fullName: j['full_name'] ?? '', farmName: j['farm_name'], department: j['department'], lang: j['lang'] ?? 'fr', createdAt: j['created_at'] != null ? DateTime.parse(j['created_at']) : DateTime.now());

  factory UserProfile.demo() => UserProfile(id: 'demo', email: 'demo@terrasync.eu', fullName: 'Jean Dupont', farmName: 'Ferme du Chêne', department: '62 - Pas-de-Calais', lang: 'fr', createdAt: DateTime.now());
}

class Parcel {
  final String id;
  final String userId;
  String name;
  final double lat, lng;
  String locationName;
  String coords;
  double areaHa;
  String status; // 'new', 'in_progress', 'completed'
  EnvData? envData;
  final DateTime createdAt;
  DateTime updatedAt;
  List<DiagnosticSummary> diagnostics;

  Parcel({required this.id, required this.userId, required this.name, required this.lat, required this.lng, this.locationName = '', this.coords = '', this.areaHa = 0, this.status = 'new', this.envData, required this.createdAt, required this.updatedAt, this.diagnostics = const []});

  bool get hasEnv => envData?.climate != null;
  int get completedDiagnostics => diagnostics.where((d) => d.status == 'completed').length;

  String get statusLabel {
    switch (status) {
      case 'in_progress': return 'En cours';
      case 'completed': return 'Terminé';
      default: return 'Nouveau';
    }
  }

  Map<String, dynamic> toJson() => {'id': id, 'user_id': userId, 'name': name, 'lat': lat, 'lng': lng, 'location_name': locationName, 'coords': coords, 'area_ha': areaHa, 'status': status, if (envData != null) 'env_data': envData!.toJson(), 'created_at': createdAt.toIso8601String(), 'updated_at': updatedAt.toIso8601String()};

  factory Parcel.fromJson(Map<String, dynamic> j) => Parcel(id: j['id'] ?? '', userId: j['user_id'] ?? '', name: j['name'] ?? 'Parcelle', lat: (j['lat'] as num?)?.toDouble() ?? 46.8, lng: (j['lng'] as num?)?.toDouble() ?? 2.3, locationName: j['location_name'] ?? '', coords: j['coords'] ?? '', areaHa: (j['area_ha'] as num?)?.toDouble() ?? 0, status: j['status'] ?? 'new', envData: j['env_data'] != null ? EnvData.fromJson(Map<String, dynamic>.from(j['env_data'])) : null, createdAt: j['created_at'] != null ? DateTime.parse(j['created_at']) : DateTime.now(), updatedAt: j['updated_at'] != null ? DateTime.parse(j['updated_at']) : DateTime.now());

  Project toProject() => Project(pinLat: lat, pinLng: lng, locationName: locationName, coords: coords, envData: envData, farmSize: areaHa.toString(), scenarioId: diagnostics.isNotEmpty ? diagnostics.last.scenarioId : null);
}

class DiagnosticSummary {
  final String id;
  final String parcelId;
  final String? scenarioId;
  String status; // 'in_progress', 'completed'
  final DateTime createdAt;

  DiagnosticSummary({required this.id, required this.parcelId, this.scenarioId, this.status = 'in_progress', required this.createdAt});

  Map<String, dynamic> toJson() => {'id': id, 'parcel_id': parcelId, 'scenario_id': scenarioId, 'status': status, 'created_at': createdAt.toIso8601String()};

  factory DiagnosticSummary.fromJson(Map<String, dynamic> j) => DiagnosticSummary(id: j['id'] ?? '', parcelId: j['parcel_id'] ?? '', scenarioId: j['scenario_id'], status: j['status'] ?? 'in_progress', createdAt: j['created_at'] != null ? DateTime.parse(j['created_at']) : DateTime.now());
}

class Activity {
  final String id;
  final String type;
  final String messageFr;
  final String messageEn;
  final String? parcelId;
  final String? parcelName;
  final DateTime createdAt;

  Activity({required this.id, required this.type, required this.messageFr, required this.messageEn, this.parcelId, this.parcelName, required this.createdAt});

  String message(String lang) => lang == 'fr' ? messageFr : messageEn;

  String get icon {
    switch (type) {
      case 'parcel_created': return '🌍';
      case 'diagnostic_started': return '🚀';
      case 'diagnostic_completed': return '✅';
      case 'pdf_exported': return '📄';
      case 'env_data_loaded': return '🌡️';
      default: return '📌';
    }
  }

  String get relativeTime {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes}min';
    if (diff.inHours < 24) return 'il y a ${diff.inHours}h';
    return 'il y a ${diff.inDays}j';
  }

  factory Activity.fromJson(Map<String, dynamic> j) => Activity(id: j['id'] ?? '', type: j['type'] ?? '', messageFr: j['message_fr'] ?? '', messageEn: j['message_en'] ?? '', parcelId: j['parcel_id'], parcelName: j['parcel_name'], createdAt: j['created_at'] != null ? DateTime.parse(j['created_at']) : DateTime.now());
}
