import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStateProvider extends ChangeNotifier {
  String _lang = 'fr';
  bool _langSelected = false;
  bool _onboardingDone = false;
  bool _initialized = false;

  String get lang => _lang;
  bool get langSelected => _langSelected;
  bool get onboardingDone => _onboardingDone;
  bool get initialized => _initialized;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _lang = prefs.getString('lang') ?? 'fr';
    _langSelected = prefs.getBool('lang_selected') ?? false;
    _onboardingDone = prefs.getBool('onboarding_done') ?? false;
    _initialized = true;
    notifyListeners();
  }

  Future<void> setLang(String l) async {
    _lang = l;
    _langSelected = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', l);
    await prefs.setBool('lang_selected', true);
  }

  Future<void> markOnboardingDone() async {
    _onboardingDone = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
  }
}
