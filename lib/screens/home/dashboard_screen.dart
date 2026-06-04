import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final parcel = context.read<ParcelProvider>();
      if (auth.user != null && parcel.parcels.isEmpty) {
        parcel.loadParcels(auth.user!.id);
        parcel.loadActivities();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final auth = context.watch<AuthProvider>();
    final parcelP = context.watch<ParcelProvider>();
    final user = auth.user;
    final parcels = parcelP.parcels;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.green,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${Tr.get('hello', l)}, ${user?.firstName ?? 'Agriculteur'} 👋',
                              style: const TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w700),
                            ),
                            if (user?.farmName?.isNotEmpty == true)
                              Text(user!.farmName!, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 13)),
                          ],
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).pushNamed(Routes.notifications),
                              child: Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle),
                                child: const Icon(Icons.notifications_outlined, color: AppColors.white, size: 20),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              child: UserAvatar(initials: user?.initials ?? '?', size: 38),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Stats row
                    Row(
                      children: [
                        StatCounter(label: l == 'fr' ? 'Parcelles' : 'Parcels', value: '${parcels.length}', icon: '🌾'),
                        const SizedBox(width: 10),
                        StatCounter(label: l == 'fr' ? 'Surface (ha)' : 'Area (ha)', value: parcelP.totalAreaHa.toStringAsFixed(1), icon: '📐'),
                        const SizedBox(width: 10),
                        StatCounter(label: 'CO₂ pot.', value: parcels.isEmpty ? '—' : '~${(parcelP.totalAreaHa * 1.0).toStringAsFixed(0)}t', icon: '🌍'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Parcelles ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(Tr.get('myParcels', l), style: AppTheme.title.copyWith(fontSize: 20)),
                        TextButton(
                          onPressed: () {},
                          child: Text('${Tr.get('seeAll', l)} →', style: const TextStyle(color: AppColors.greenAccent, fontSize: 13)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (parcels.isEmpty)
                      _EmptyParcelBanner(l: l)
                    else
                      SizedBox(
                        height: 160,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            ...parcels.take(5).map((p) => ParcelCard(
                              parcel: p, compact: true,
                              onTap: () {
                                context.read<ParcelProvider>().setCurrent(p);
                                Navigator.of(context).pushNamed(Routes.parcelDetail);
                              },
                            )),
                            _AddParcelCard(l: l),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),

                    // ── Actions rapides ──
                    SectionLabel('⚡ ${l == 'fr' ? 'ACTIONS RAPIDES' : 'QUICK ACTIONS'}'),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.2,
                      children: [
                        _ActionTile(emoji: '🌳', label: Tr.get('newDiag', l), onTap: () => Navigator.of(context).pushNamed(Routes.newParcel)),
                        _ActionTile(emoji: '📄', label: Tr.get('myReports', l), onTap: () {}),
                        _ActionTile(emoji: '💰', label: Tr.get('funding', l), onTap: () {}),
                        _ActionTile(emoji: '📞', label: Tr.get('usefulContacts', l), onTap: () => _showContacts(context, l)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Activité récente ──
                    SectionLabel('📋 ${l == 'fr' ? 'ACTIVITÉ RÉCENTE' : 'RECENT ACTIVITY'}'),
                    if (parcelP.activities.isEmpty)
                      InfoBox(l == 'fr' ? 'Aucune activité récente.' : 'No recent activity yet.')
                    else
                      ...parcelP.activities.take(3).map((a) => ActivityTile(activity: a, lang: l)),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContacts(BuildContext context, String l) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l == 'fr' ? 'Contacts utiles' : 'Useful contacts', style: AppTheme.title.copyWith(fontSize: 20)),
            const SizedBox(height: 16),
            const AppDataRow(label: '☎️ Chambre d\'Agriculture', value: 'Conseil technique'),
            const AppDataRow(label: '📋 DDT', value: 'Réglementaire'),
            const AppDataRow(label: '🌳 AFAF', value: 'Réseau agroforesterie'),
            const AppDataRow(label: '🗺️ Plani\'Foresterie', value: 'Lucas Bothorel'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _EmptyParcelBanner extends StatelessWidget {
  final String l;
  const _EmptyParcelBanner({required this.l});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderLight, width: 1.5)),
      child: Row(
        children: [
          const Text('🌾', style: TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l == 'fr' ? 'Aucune parcelle' : 'No parcels yet', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text(l == 'fr' ? 'Ajoutez votre première parcelle' : 'Add your first parcel', style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).pushNamed(Routes.newParcel),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(12)),
              child: const Text('+', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddParcelCard extends StatelessWidget {
  final String l;
  const _AddParcelCard({required this.l});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(Routes.newParcel),
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.greenPale,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.greenAccent.withValues(alpha: 0.3), width: 1.5, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.green, shape: BoxShape.circle), child: const Icon(Icons.add, color: AppColors.white, size: 22)),
            const SizedBox(height: 8),
            Text(l == 'fr' ? 'Nouvelle\nparcelle' : 'New\nparcel', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.green)),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String emoji, label;
  final VoidCallback onTap;
  const _ActionTile({required this.emoji, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderLight, width: 1.5)),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), maxLines: 2)),
          ],
        ),
      ),
    );
  }
}
