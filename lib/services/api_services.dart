import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/models.dart';

/// ══════════════════════════════════════════
/// SERVICE DE GÉOCODAGE (Nominatim / OpenStreetMap)
/// ══════════════════════════════════════════
class GeocodingService {
  static Future<List<GeoResult>> search(String query, {String lang = 'fr'}) async {
    try {
      final url = Uri.parse(
        '${AppConfig.nominatimUrl}/search?format=json&q=${Uri.encodeComponent(query)}&countrycodes=fr&limit=6&addressdetails=1',
      );
      final r = await http.get(url, headers: {
        'User-Agent': AppConfig.nominatimUserAgent,
        'Accept-Language': lang,
      }).timeout(AppConfig.apiTimeout);
      if (r.statusCode != 200) return [];
      final data = jsonDecode(r.body) as List;
      return data.map((x) {
        final a = x['address'] ?? {};
        final name = [
          a['village'] ?? a['town'] ?? a['city'] ?? a['municipality'],
          a['county'] ?? a['state'],
        ].where((e) => e != null).join(', ');
        return GeoResult(
          lat: double.parse(x['lat']),
          lng: double.parse(x['lon']),
          label: name.isNotEmpty ? name : x['display_name'] ?? '',
          full: x['display_name'] ?? '',
        );
      }).toList();
    } catch (e) {
      debugPrint('Geocoding search error: $e');
      return [];
    }
  }

  static Future<String> reverse(double lat, double lng, {String lang = 'fr'}) async {
    try {
      final url = Uri.parse(
        '${AppConfig.nominatimUrl}/reverse?format=json&lat=$lat&lon=$lng&addressdetails=1',
      );
      final r = await http.get(url, headers: {
        'User-Agent': AppConfig.nominatimUserAgent,
        'Accept-Language': lang,
      }).timeout(AppConfig.apiTimeout);
      if (r.statusCode != 200) return '${lat.toStringAsFixed(4)}°N, ${lng.toStringAsFixed(4)}°E';
      final d = jsonDecode(r.body);
      final a = d['address'] ?? {};
      final name = [
        a['village'] ?? a['town'] ?? a['city'] ?? a['municipality'],
        a['county'] ?? a['state'],
      ].where((e) => e != null).join(', ');
      return name.isNotEmpty ? name : d['display_name'] ?? '';
    } catch (e) {
      return '${lat.toStringAsFixed(4)}°N, ${lng.toStringAsFixed(4)}°E';
    }
  }
}

/// ══════════════════════════════════════════
/// SERVICE CLIMAT (OpenWeather)
/// ══════════════════════════════════════════
class ClimateService {
  static Future<ClimateData> fetch(double lat, double lng, {String lang = 'fr'}) async {
    print('[ClimateService] fetch → lat=$lat lng=$lng kIsWeb=$kIsWeb key=${AppConfig.openWeatherKey.substring(0, 6)}...');

    if (AppConfig.openWeatherKey == 'DEMO_KEY') {
      print('[ClimateService] DEMO_KEY → fallback');
      return _fallback(lat, lang);
    }

    try {
      final url = Uri.parse(
        '${AppConfig.openWeatherUrl}?lat=$lat&lon=$lng&appid=${AppConfig.openWeatherKey}&units=metric&lang=$lang',
      );
      print('[ClimateService] GET $url');
      final r = await http.get(url).timeout(AppConfig.apiTimeout);
      print('[ClimateService] HTTP ${r.statusCode} — body len=${r.body.length}');
      if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}: ${r.body}');
      final d = jsonDecode(r.body);
      final data = ClimateData(
        ok: true,
        temp: '${(d['main']['temp'] as num).toStringAsFixed(1)}°C',
        feels: '${(d['main']['feels_like'] as num).toStringAsFixed(1)}°C',
        humidity: '${d['main']['humidity']}%',
        wind: '${(d['wind']['speed'] as num).toStringAsFixed(1)} m/s',
        weather: d['weather']?[0]?['description'] ?? '—',
        precip: d['rain'] != null
            ? '${d['rain']['1h'] ?? 0} mm/h'
            : (d['snow'] != null ? '${d['snow']['1h'] ?? 0} mm/h' : '0 mm/h'),
      );
      print('[ClimateService] ✅ real data: temp=${data.temp} humidity=${data.humidity}');
      return data;
    } catch (e) {
      print('[ClimateService] ❌ error: $e → fallback');
      return _fallback(lat, lang);
    }
  }

  static ClimateData _fallback(double lat, String lang) {
    final rng = Random();
    final tmp = (12.5 - (lat - 46.5).abs() * 0.8).toStringAsFixed(1);
    final data = ClimateData(
      ok: false,
      temp: '~$tmp°C',
      feels: '~${(double.parse(tmp) - 1.5).toStringAsFixed(1)}°C',
      humidity: '~${70 + rng.nextInt(15)}%',
      wind: '~${(2 + rng.nextDouble() * 4).toStringAsFixed(1)} m/s',
      weather: lang == 'fr' ? 'Estimation latitude' : 'Latitude estimate',
      precip: '~${600 + rng.nextInt(400)} mm/an',
    );
    print('[ClimateService] fallback → temp=${data.temp}');
    return data;
  }
}

/// ══════════════════════════════════════════
/// SERVICE SOL (ISRIC SoilGrids)
/// Web → estimation géographique (CORS bloqué)
/// Mobile → appel direct
/// ══════════════════════════════════════════
class SoilService {
  static Future<SoilData> fetch(double lat, double lng, {String lang = 'fr'}) async {
    print('[SoilService] fetch → lat=$lat lng=$lng kIsWeb=$kIsWeb');

    if (kIsWeb) {
      print('[SoilService] web → _estimateFromLocation');
      final data = _estimateFromLocation(lat, lng, lang);
      print('[SoilService] estimate → texture=${data.texture} clay=${data.clay}');
      return data;
    }

    try {
      final url = Uri.parse(
        '${AppConfig.soilGridsUrl}?lon=${lng.toStringAsFixed(4)}&lat=${lat.toStringAsFixed(4)}'
        '&property=clay&property=soc&property=phh2o&property=bdod'
        '&depth=0-30cm&value=mean',
      );
      print('[SoilService] GET $url');
      final r = await http.get(url).timeout(AppConfig.apiTimeout);
      print('[SoilService] HTTP ${r.statusCode}');
      if (r.statusCode != 200) throw Exception('SoilGrids HTTP ${r.statusCode}');
      final d = jsonDecode(r.body);
      final layers = d['properties']?['layers'] as List? ?? [];

      num? getValue(String name) {
        final layer = layers.cast<Map>().firstWhere(
              (l) => l['name'] == name,
              orElse: () => {},
            );
        return layer['depths']?[0]?['values']?['mean'];
      }

      final clayRaw = getValue('clay');
      final socRaw  = getValue('soc');
      final phRaw   = getValue('phh2o');
      final bdodRaw = getValue('bdod');

      String texture = '—';
      if (clayRaw != null) {
        final c = clayRaw / 10;
        if (c < 15) {
          texture = lang == 'fr' ? 'Sableux / Limoneux' : 'Sandy / Silty';
        } else if (c < 25) {
          texture = lang == 'fr' ? 'Limono-argileux' : 'Silty-clay';
        } else if (c < 40) {
          texture = lang == 'fr' ? 'Argilo-limoneux' : 'Clay-loam';
        } else {
          texture = lang == 'fr' ? 'Argileux' : 'Clay';
        }
      }

      final data = SoilData(
        ok: true,
        texture: texture,
        clay:  clayRaw  != null ? '${(clayRaw  / 10 ).toStringAsFixed(1)}%'      : '—',
        soc:   socRaw   != null ? '${(socRaw   / 10 ).toStringAsFixed(1)} g/kg'  : '—',
        ph:    phRaw    != null ? (phRaw / 10).toStringAsFixed(1)                  : '—',
        bdod:  bdodRaw  != null ? '${(bdodRaw  / 100).toStringAsFixed(2)} g/cm³'  : '—',
        depth: lang == 'fr' ? '0-30 cm (couche analysée)' : '0-30 cm (analyzed layer)',
      );
      print('[SoilService] ✅ real data: texture=${data.texture}');
      return data;
    } catch (e) {
      print('[SoilService] ❌ error: $e → fallback');
      return _fallback(lang);
    }
  }

  static SoilData _estimateFromLocation(double lat, double lng, String lang) {
    final fr = lang == 'fr';
    if (lat > 49.0) {
      return SoilData(ok: false,
        texture: fr ? 'Limon argileux'        : 'Clay loam',
        clay:  '20-28%',   soc:  '14-20 g/kg',
        ph:    '6.8-7.5',  bdod: '1.28 g/cm3',
        depth: fr ? 'Estimation Nord France' : 'Northern France estimate');
    }
    if (lat > 47.5 && lat < 49.5 && lng > 0.5 && lng < 3.5) {
      return SoilData(ok: false,
        texture: fr ? 'Limoneux profond'      : 'Deep loam',
        clay:  '18-22%',   soc:  '12-18 g/kg',
        ph:    '7.2-7.8',  bdod: '1.30 g/cm3',
        depth: fr ? 'Estimation Bassin Parisien' : 'Paris Basin estimate');
    }
    if (lat < 45.5 && lng < 1.0) {
      return SoilData(ok: false,
        texture: fr ? 'Argilo-calcaire'       : 'Clay-limestone',
        clay:  '30-40%',   soc:  '15-22 g/kg',
        ph:    '7.5-8.2',  bdod: '1.25 g/cm3',
        depth: fr ? 'Estimation Sud-Ouest' : 'Southwest estimate');
    }
    if (lat < 46.0 && lng > 5.0) {
      return SoilData(ok: false,
        texture: fr ? 'Limono-argileux acide' : 'Acidic clay-loam',
        clay:  '25-35%',   soc:  '20-35 g/kg',
        ph:    '5.5-6.5',  bdod: '1.15 g/cm3',
        depth: fr ? 'Estimation montagne' : 'Mountain estimate');
    }
    return SoilData(ok: false,
      texture: fr ? 'Limono-argileux'        : 'Clay-loam',
      clay:  '~22%',     soc:  '~15 g/kg',
      ph:    '~7.0',     bdod: '~1.25 g/cm3',
      depth: fr ? 'Estimation generale France' : 'General France estimate');
  }

  static SoilData _fallback(String lang) {
    final rng = Random();
    final textures = ['Argilo-limoneux', 'Sablo-limoneux', 'Limono-argileux'];
    return SoilData(
      ok: false,
      texture: textures[rng.nextInt(3)],
      clay:  '~${15 + rng.nextInt(25)}%',
      soc:   '~${(8 + rng.nextDouble() * 20).toStringAsFixed(1)} g/kg',
      ph:    '~${(5.5 + rng.nextDouble() * 2).toStringAsFixed(1)}',
      bdod:  '~${(1.2 + rng.nextDouble() * 0.4).toStringAsFixed(2)} g/cm3',
      depth: lang == 'fr' ? 'Estimation' : 'Estimate',
    );
  }
}

/// ══════════════════════════════════════════
/// SERVICE TOPOGRAPHIE (Open-Elevation)
/// CORS natif — fonctionne sur web
/// ══════════════════════════════════════════
class TopoService {
  static Future<TopoData> fetch(double lat, double lng, {String lang = 'fr'}) async {
    print('[TopoService] fetch → lat=$lat lng=$lng kIsWeb=$kIsWeb');
    try {
      const delta = 0.001;
      final url = Uri.parse(
        '${AppConfig.ignAltiUrl}?locations='
        '${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}'
        '|${lat.toStringAsFixed(6)},${(lng + delta).toStringAsFixed(6)}'
        '|${(lat + delta).toStringAsFixed(6)},${lng.toStringAsFixed(6)}',
      );
      print('[TopoService] GET $url');
      final r = await http.get(url).timeout(AppConfig.apiTimeout);
      print('[TopoService] HTTP ${r.statusCode} — body len=${r.body.length}');
      if (r.statusCode != 200) throw Exception('Open-Elevation HTTP ${r.statusCode}');
      final d = jsonDecode(r.body);
      final results = d['results'] as List;
      if (results.length < 3) throw Exception('Open-Elevation: ${results.length} résultats insuffisants');

      final elev = (results[0]['elevation'] as num).toDouble();
      final e2   = (results[1]['elevation'] as num).toDouble();
      final e3   = (results[2]['elevation'] as num).toDouble();

      final dx = (e2 - elev).abs();
      final dy = (e3 - elev).abs();
      const dist = delta * 111000;
      final slopePct = (sqrt(dx * dx + dy * dy) / dist * 100).round();

      String aspect;
      if (dx > dy) {
        aspect = e2 > elev
            ? (lang == 'fr' ? 'Ouest' : 'West')
            : (lang == 'fr' ? 'Est' : 'East');
      } else {
        aspect = e3 > elev
            ? (lang == 'fr' ? 'Sud' : 'South')
            : (lang == 'fr' ? 'Nord' : 'North');
      }

      final data = TopoData(ok: true, elev: '${elev.round()} m', slope: '$slopePct%', aspect: aspect);
      print('[TopoService] ✅ real data: elev=${data.elev} slope=${data.slope} aspect=${data.aspect}');
      return data;
    } catch (e) {
      print('[TopoService] ❌ error: $e → fallback');
      return _fallback(lang);
    }
  }

  static TopoData _fallback(String lang) {
    final rng = Random();
    final data = TopoData(
      ok: false,
      elev: '~${80 + rng.nextInt(400)} m',
      slope: '~${1 + rng.nextInt(8)}%',
      aspect: '—',
    );
    print('[TopoService] fallback → elev=${data.elev}');
    return data;
  }
}

/// ══════════════════════════════════════════
/// ORCHESTRATEUR — Fetch parallèle toutes APIs
/// ══════════════════════════════════════════
class EnvService {
  static Future<EnvData> fetchAll(double lat, double lng, {String lang = 'fr'}) async {
    print('[EnvService] fetchAll → lat=$lat lng=$lng lang=$lang');
    final results = await Future.wait([
      ClimateService.fetch(lat, lng, lang: lang),
      SoilService.fetch(lat, lng, lang: lang),
      TopoService.fetch(lat, lng, lang: lang),
    ]);
    final env = EnvData(
      climate: results[0] as ClimateData,
      soil: results[1] as SoilData,
      topo: results[2] as TopoData,
    );
    print('[EnvService] fetchAll done: climate.ok=${env.climate?.ok} soil.ok=${env.soil?.ok} topo.ok=${env.topo?.ok}');
    return env;
  }

  static Future<EnvData> fallbackAll(double lat, double lng, {String lang = 'fr'}) async {
    print('[EnvService] fallbackAll → lat=$lat lng=$lng');
    return EnvData(
      climate: ClimateService._fallback(lat, lang),
      soil:    SoilService._estimateFromLocation(lat, lng, lang),
      topo:    TopoService._fallback(lang),
    );
  }
}
