import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';

class AuthProvider extends ChangeNotifier {
  UserProfile? _user;
  bool _isLoading = false;
  String? _error;

  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> checkSession() async {
    if (!SupabaseService.isConfigured) return;
    try {
      final profile = await SupabaseService.getProfile();
      if (profile != null) {
        _user = profile;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      if (!SupabaseService.isConfigured) {
        _user = UserProfile.demo();
        _isLoading = false;
        notifyListeners();
        return true;
      }
      await SupabaseService.signIn(email, password);
      final profile = await SupabaseService.getProfile();
      _user = profile ?? UserProfile(id: SupabaseService.currentUser!.id, email: email, fullName: email.split('@').first, createdAt: DateTime.now());
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(String email, String password, String fullName, {String? farmName, String? department}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      if (!SupabaseService.isConfigured) {
        _user = UserProfile(id: 'demo', email: email, fullName: fullName, farmName: farmName, department: department, createdAt: DateTime.now());
        _isLoading = false;
        notifyListeners();
        return true;
      }
      await SupabaseService.signUp(email, password, fullName);
      await SupabaseService.updateProfile(fullName: fullName, farmName: farmName, department: department);
      final profile = await SupabaseService.getProfile();
      _user = profile;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    if (SupabaseService.isConfigured) {
      try { await SupabaseService.signOut(); } catch (_) {}
    }
    _user = null;
    notifyListeners();
  }

  void loginDemo() {
    _user = UserProfile.demo();
    notifyListeners();
  }

  Future<void> updateProfile({String? fullName, String? farmName, String? department}) async {
    if (_user == null) return;
    _user = _user!.copyWith(fullName: fullName, farmName: farmName, department: department);
    notifyListeners();
    if (SupabaseService.isConfigured) {
      try { await SupabaseService.updateProfile(fullName: fullName, farmName: farmName, department: department); } catch (_) {}
    }
  }
}
