import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'config/routes.dart';
import 'config/theme.dart';
import 'providers/app_state_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/parcel_provider.dart';
import 'providers/diagnostic_provider.dart';
import 'services/supabase_service.dart';
import 'screens/onboarding/splash_screen.dart';
import 'screens/onboarding/language_screen.dart';
import 'screens/onboarding/onboarding_carousel.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/home/main_shell.dart';
import 'screens/parcels/new_parcel_screen.dart';
import 'screens/parcels/parcel_detail_screen.dart';
import 'screens/home/notifications_screen.dart';
import 'screens/diagnostic/diagnostic_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  if (SupabaseService.isConfigured) {
    await SupabaseService.init();
  }
  runApp(const TerraSyncApp());
}

class TerraSyncApp extends StatelessWidget {
  const TerraSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()..init()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ParcelProvider()),
        ChangeNotifierProvider(create: (_) => DiagnosticProvider()),
      ],
      child: MaterialApp(
        title: 'TerraSync',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: Routes.splash,
        routes: {
          Routes.splash: (_) => const SplashScreen(),
          Routes.language: (_) => const LanguageScreen(),
          Routes.onboarding: (_) => const OnboardingCarousel(),
          Routes.login: (_) => const LoginScreen(),
          Routes.register: (_) => const RegisterScreen(),
          Routes.forgotPassword: (_) => const ForgotPasswordScreen(),
          Routes.home: (_) => const MainShell(),
          Routes.newParcel: (_) => const NewParcelScreen(),
          Routes.parcelDetail: (_) => const ParcelDetailScreen(),
          Routes.notifications: (_) => const NotificationsScreen(),
          Routes.diagnostic: (_) => const DiagnosticShell(),
        },
      ),
    );
  }
}
