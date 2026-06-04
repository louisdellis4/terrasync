import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../models/models.dart';

class SupabaseService {
  static SupabaseClient? _client;

  static bool get isConfigured =>
      AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty;

  static Future<void> init() async {
    if (!isConfigured) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  static SupabaseClient get client {
    _client ??= Supabase.instance.client;
    return _client!;
  }

  // ── Auth ──
  static User? get currentUser => _client?.auth.currentUser;
  static bool get isLoggedIn => currentUser != null;

  static Future<AuthResponse> signUp(String email, String password, String name) async {
    return await client.auth.signUp(email: email, password: password, data: {'full_name': name});
  }

  static Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> signOut() async => await client.auth.signOut();

  static Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  // ── Profile ──
  static Future<UserProfile?> getProfile() async {
    if (!isLoggedIn) return null;
    try {
      final data = await client
          .from('profiles')
          .select()
          .eq('id', currentUser!.id)
          .maybeSingle();
      if (data == null) return null;
      return UserProfile.fromJson({...data, 'email': currentUser!.email ?? ''});
    } catch (e) {
      debugPrint('getProfile error: $e');
      return null;
    }
  }

  static Future<void> updateProfile({String? fullName, String? farmName, String? department, String? lang}) async {
    if (!isLoggedIn) return;
    final update = <String, dynamic>{};
    if (fullName != null) update['full_name'] = fullName;
    if (farmName != null) update['farm_name'] = farmName;
    if (department != null) update['department'] = department;
    if (lang != null) update['lang'] = lang;
    if (update.isEmpty) return;
    await client.from('profiles').update(update).eq('id', currentUser!.id);
  }

  // ── Parcels ──
  static Future<List<Parcel>> getParcels() async {
    if (!isLoggedIn) return [];
    try {
      final data = await client
          .from('parcels')
          .select()
          .eq('user_id', currentUser!.id)
          .order('created_at', ascending: false);
      return (data as List).map((j) => Parcel.fromJson(Map<String, dynamic>.from(j))).toList();
    } catch (e) {
      debugPrint('getParcels error: $e');
      return [];
    }
  }

  static Future<Parcel?> createParcel({required String name, required double lat, required double lng, required String locationName, required String coords, double areaHa = 0}) async {
    if (!isLoggedIn) return null;
    try {
      final data = await client.from('parcels').insert({
        'user_id': currentUser!.id,
        'name': name,
        'lat': lat,
        'lng': lng,
        'location_name': locationName,
        'coords': coords,
        'area_ha': areaHa,
        'status': 'new',
      }).select().single();
      return Parcel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      debugPrint('createParcel error: $e');
      return null;
    }
  }

  static Future<void> updateParcel(Parcel parcel) async {
    if (!isLoggedIn) return;
    try {
      await client.from('parcels').update({
        'name': parcel.name,
        'area_ha': parcel.areaHa,
        'status': parcel.status,
        'env_data': parcel.envData?.toJson(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', parcel.id);
    } catch (e) {
      debugPrint('updateParcel error: $e');
    }
  }

  static Future<void> deleteParcel(String id) async {
    if (!isLoggedIn) return;
    try {
      await client.from('parcels').delete().eq('id', id);
    } catch (e) {
      debugPrint('deleteParcel error: $e');
    }
  }

  // ── Diagnostics ──
  static Future<DiagnosticSummary?> createDiagnostic(String parcelId) async {
    if (!isLoggedIn) return null;
    try {
      final data = await client.from('diagnostics').insert({
        'parcel_id': parcelId,
        'user_id': currentUser!.id,
        'status': 'in_progress',
      }).select().single();
      return DiagnosticSummary.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      debugPrint('createDiagnostic error: $e');
      return null;
    }
  }

  static Future<void> completeDiagnostic(String diagId, {required String scenarioId, required List<String> crops, required List<String> objectives, required List<String> constraints, double farmSize = 0}) async {
    if (!isLoggedIn) return;
    try {
      await client.from('diagnostics').update({
        'scenario_id': scenarioId,
        'crops': crops,
        'objectives': objectives,
        'constraints': constraints,
        'farm_size': farmSize,
        'status': 'completed',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', diagId);
    } catch (e) {
      debugPrint('completeDiagnostic error: $e');
    }
  }

  // ── Activities ──
  static Future<List<Activity>> getActivities({int limit = 20}) async {
    if (!isLoggedIn) return [];
    try {
      final data = await client
          .from('activities')
          .select()
          .eq('user_id', currentUser!.id)
          .order('created_at', ascending: false)
          .limit(limit);
      return (data as List).map((j) => Activity.fromJson(Map<String, dynamic>.from(j))).toList();
    } catch (e) {
      debugPrint('getActivities error: $e');
      return [];
    }
  }

  static Future<void> logActivity({required String type, required String messageFr, required String messageEn, String? parcelId}) async {
    if (!isLoggedIn) return;
    try {
      await client.from('activities').insert({
        'user_id': currentUser!.id,
        'type': type,
        'message_fr': messageFr,
        'message_en': messageEn,
        if (parcelId != null) 'parcel_id': parcelId,
      });
    } catch (e) {
      debugPrint('logActivity error: $e');
    }
  }

  // ── Legacy (PDF compat) ──
  static Future<void> saveProject(Project project) async {
    if (!isLoggedIn) return;
    try {
      await client.from('projects').upsert({
        'user_id': currentUser!.id,
        'name': project.locationName.isNotEmpty ? project.locationName : 'Projet ${DateTime.now().toIso8601String().substring(0, 10)}',
        'pin_lat': project.pinLat,
        'pin_lng': project.pinLng,
        'location_name': project.locationName,
        'crops': project.crops,
        'objectives': project.objectives,
        'constraints': project.constraints,
        'farm_size': double.tryParse(project.farmSize) ?? 0,
        'scenario': project.scenarioId,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('saveProject error: $e');
    }
  }
}
