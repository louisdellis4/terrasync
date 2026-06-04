import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import 'dashboard_screen.dart';
import 'diagnostics_list_screen.dart';
import '../parcels/parcels_list_screen.dart';
import '../profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final screens = [
      const DashboardScreen(),
      const ParcelsListScreen(),
      const DiagnosticsListScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.borderLight, width: 1.5)),
          boxShadow: [BoxShadow(color: AppColors.green.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -2))],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(children: [
              _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: l == 'fr' ? 'Accueil' : 'Home', active: _tab == 0, onTap: () => setState(() => _tab = 0)),
              _NavItem(icon: Icons.terrain_outlined, activeIcon: Icons.terrain, label: l == 'fr' ? 'Parcelles' : 'Parcels', active: _tab == 1, onTap: () => setState(() => _tab = 1)),
              _NavItem(icon: Icons.analytics_outlined, activeIcon: Icons.analytics, label: l == 'fr' ? 'Diagnostics' : 'Diagnostics', active: _tab == 2, onTap: () => setState(() => _tab = 2)),
              _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: l == 'fr' ? 'Profil' : 'Profile', active: _tab == 3, onTap: () => setState(() => _tab = 3)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? activeIcon : icon, size: 24, color: active ? AppColors.green : AppColors.muted),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w400, color: active ? AppColors.green : AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
