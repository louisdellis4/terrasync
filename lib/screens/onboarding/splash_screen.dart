import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _scale = Tween<double>(begin: 0.6, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.3, 1.0)));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;

    final appState = context.read<AppStateProvider>();
    final auth = context.read<AuthProvider>();

    await appState.init();

    // Check existing Supabase session
    if (SupabaseService.isConfigured) {
      await auth.checkSession();
    }

    if (!mounted) return;

    if (auth.isLoggedIn) {
      Navigator.of(context).pushReplacementNamed(Routes.home);
    } else if (!appState.langSelected) {
      Navigator.of(context).pushReplacementNamed(Routes.language);
    } else if (!appState.onboardingDone) {
      Navigator.of(context).pushReplacementNamed(Routes.onboarding);
    } else {
      Navigator.of(context).pushReplacementNamed(Routes.login);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.green,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _scale,
              child: const Text('🌳', style: TextStyle(fontSize: 72)),
            ),
            const SizedBox(height: 20),
            FadeTransition(
              opacity: _fade,
              child: Column(
                children: [
                  Text('TerraSync', style: AppTheme.title.copyWith(color: AppColors.white, fontSize: 36)),
                  const SizedBox(height: 8),
                  Text('Agroforestry Decision Tool', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14, letterSpacing: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
