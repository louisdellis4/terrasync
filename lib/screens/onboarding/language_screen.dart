import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppStateProvider>();
    return Scaffold(
      backgroundColor: AppColors.green,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🌳', style: TextStyle(fontSize: 60)),
              const SizedBox(height: 16),
              Text('TerraSync', style: AppTheme.title.copyWith(color: AppColors.white, fontSize: 34)),
              const SizedBox(height: 8),
              Text('Choose your language · Choisissez votre langue',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 13)),
              const SizedBox(height: 48),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    _LangButton(
                      flag: '🇫🇷',
                      label: 'Français',
                      onTap: () async {
                        await appState.setLang('fr');
                        if (context.mounted) {
                          Navigator.of(context).pushReplacementNamed(Routes.onboarding);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _LangButton(
                      flag: '🇬🇧',
                      label: 'English',
                      onTap: () async {
                        await appState.setLang('en');
                        if (context.mounted) {
                          Navigator.of(context).pushReplacementNamed(Routes.onboarding);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              Text('Powered by science · Designed for farmers',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 11, letterSpacing: 1)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final String flag, label;
  final VoidCallback onTap;

  const _LangButton({required this.flag, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Text(label, style: const TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
