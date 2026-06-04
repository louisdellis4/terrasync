import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _farmCtrl;
  String? _department;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _farmCtrl = TextEditingController(text: user?.farmName ?? '');
    _department = user?.department;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _farmCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    await context.read<AuthProvider>().updateProfile(
      fullName: _nameCtrl.text.trim(),
      farmName: _farmCtrl.text.trim().isEmpty ? null : _farmCtrl.text.trim(),
      department: _department,
    );
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final auth = context.watch<AuthProvider>();
    final appState = context.watch<AppStateProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l == 'fr' ? 'Profil & Paramètres' : 'Profile & Settings', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        backgroundColor: AppColors.bg, elevation: 0,
        actions: [
          if (_editing)
            TextButton(onPressed: _saveProfile, child: Text(l == 'fr' ? 'Enregistrer' : 'Save', style: const TextStyle(color: AppColors.greenAccent, fontWeight: FontWeight.w700)))
          else
            IconButton(icon: const Icon(Icons.edit_outlined, color: AppColors.green), onPressed: () => setState(() => _editing = true)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // ── Avatar ──
          Center(
            child: Column(children: [
              UserAvatar(initials: user?.initials ?? '?', size: 72),
              const SizedBox(height: 12),
              if (!_editing) ...[
                Text(user?.fullName ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text(user?.email ?? '', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
            ]),
          ),
          const SizedBox(height: 24),

          // ── Profil ──
          SectionLabel(l == 'fr' ? '👤 PROFIL' : '👤 PROFILE'),
          if (_editing) ...[
            TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: Tr.get('name', l))),
            const SizedBox(height: 12),
            TextField(controller: _farmCtrl, decoration: InputDecoration(labelText: Tr.get('farmName', l))),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: Tr.departments.contains(_department) ? _department : null,
              decoration: InputDecoration(labelText: Tr.get('department', l)),
              items: Tr.departments.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: (v) => setState(() => _department = v),
            ),
          ] else
            AppCard(child: Column(children: [
              AppDataRow(label: l == 'fr' ? 'Nom complet' : 'Full name', value: user?.fullName ?? '—'),
              AppDataRow(label: 'Email', value: user?.email ?? '—'),
              if (user?.farmName?.isNotEmpty == true) AppDataRow(label: l == 'fr' ? 'Exploitation' : 'Farm', value: user!.farmName!),
              if (user?.department?.isNotEmpty == true) AppDataRow(label: l == 'fr' ? 'Département' : 'Department', value: user!.department!),
            ])),

          const SizedBox(height: 8),

          // ── Paramètres ──
          SectionLabel(l == 'fr' ? '⚙️ PARAMÈTRES' : '⚙️ SETTINGS'),
          AppCard(child: Column(children: [
            // Language
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [const Text('🌐', style: TextStyle(fontSize: 18)), const SizedBox(width: 12), Text(l == 'fr' ? 'Langue' : 'Language', style: const TextStyle(fontSize: 15))]),
                GestureDetector(
                  onTap: () => appState.setLang(l == 'fr' ? 'en' : 'fr'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(color: AppColors.greenPale, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.greenAccent.withValues(alpha: 0.3))),
                    child: Text(l == 'fr' ? '🇫🇷 FR → EN 🇬🇧' : '🇬🇧 EN → FR 🇫🇷', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.green)),
                  ),
                ),
              ]),
            ),
            const Divider(height: 1, color: AppColors.borderLight),
            // Notifications
            SwitchListTile(
              value: true,
              onChanged: (_) {},
              title: Row(children: [const Text('🔔', style: TextStyle(fontSize: 18)), const SizedBox(width: 12), Text(l == 'fr' ? 'Notifications' : 'Notifications', style: const TextStyle(fontSize: 15))]),
              activeColor: AppColors.greenAccent,
              contentPadding: EdgeInsets.zero,
            ),
          ])),

          // ── App info ──
          SectionLabel(l == 'fr' ? 'ℹ️ APPLICATION' : 'ℹ️ APPLICATION'),
          AppCard(child: Column(children: [
            AppDataRow(label: l == 'fr' ? 'Version' : 'Version', value: 'v${AppConfig.appVersion}'),
            AppDataRow(label: l == 'fr' ? 'Équipe' : 'Team', value: 'Joseph, Abdul, Justice, Louis'),
            AppDataRow(label: l == 'fr' ? 'Concours' : 'Contest', value: 'MakeItAgri Saison 8'),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () {},
              child: const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('📚 Sources de données API', style: TextStyle(fontSize: 14, color: AppColors.muted)),
                Icon(Icons.chevron_right, color: AppColors.muted, size: 18),
              ])),
            ),
          ])),

          const SizedBox(height: 16),

          // ── Déconnexion ──
          AppButton(
            label: l == 'fr' ? '🚪 Se déconnecter' : '🚪 Sign Out',
            danger: true, full: true,
            onPressed: () => _confirmSignOut(context, l),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, String l) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l == 'fr' ? 'Se déconnecter ?' : 'Sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l == 'fr' ? 'Annuler' : 'Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), onPressed: () => Navigator.pop(c, true), child: const Text('OK', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AuthProvider>().signOut();
      if (context.mounted) Navigator.of(context).pushReplacementNamed(Routes.login);
    }
  }
}
