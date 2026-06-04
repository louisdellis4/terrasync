import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../providers/diagnostic_provider.dart';
import '../../widgets/widgets.dart';

class ParcelDetailScreen extends StatelessWidget {
  const ParcelDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final parcelP = context.watch<ParcelProvider>();
    final parcel = parcelP.current;

    if (parcel == null) {
      return Scaffold(
        appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18), onPressed: () => Navigator.of(context).pop())),
        body: const Center(child: Text('Parcelle introuvable')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          // ── App bar ──
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.green,
            foregroundColor: AppColors.white,
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18), onPressed: () => Navigator.of(context).pop()),
            title: Text(parcel.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                child: Text(parcel.statusLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.white)),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Map ──
                SizedBox(
                  height: 200,
                  child: FlutterMap(
                    options: MapOptions(initialCenter: LatLng(parcel.lat, parcel.lng), initialZoom: 14, interactionOptions: const InteractionOptions(flags: InteractiveFlag.all)),
                    children: [
                      TileLayer(urlTemplate: parcelP.isSatellite ? AppConfig.satTileUrl : AppConfig.osmTileUrl),
                      MarkerLayer(markers: [Marker(point: LatLng(parcel.lat, parcel.lng), width: 30, height: 40, child: const PinMarker())]),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Info ──
                      AppCard(child: Column(children: [
                        AppDataRow(label: l == 'fr' ? 'Localisation' : 'Location', value: parcel.locationName.isNotEmpty ? parcel.locationName : parcel.coords),
                        AppDataRow(label: l == 'fr' ? 'Coordonnées' : 'Coordinates', value: parcel.coords),
                        AppDataRow(label: l == 'fr' ? 'Surface' : 'Area', value: '${parcel.areaHa.toStringAsFixed(1)} ha'),
                        AppDataRow(label: l == 'fr' ? 'Diagnostics' : 'Diagnostics', value: '${parcel.diagnostics.length}'),
                      ])),

                      // ── Env data ──
                      SectionLabel('🌡️ ${l == 'fr' ? 'DONNÉES ENVIRONNEMENTALES' : 'ENVIRONMENTAL DATA'}'),
                      if (parcelP.isEnvLoading)
                        ...List.generate(3, (_) => const ShimmerCard(height: 100))
                      else if (parcel.envData == null)
                        Column(children: [
                          InfoBox(l == 'fr' ? 'Les données environnementales n\'ont pas encore été chargées.' : 'Environmental data not loaded yet.'),
                          AppButton(
                            label: l == 'fr' ? '🌡️ Charger les données' : '🌡️ Load data',
                            primary: true, full: true,
                            onPressed: () => context.read<ParcelProvider>().loadEnvData(parcel.id, parcel.lat, parcel.lng, lang: l),
                          ),
                        ])
                      else
                        EnvDataCards(env: parcel.envData!, climateStatus: parcelP.climateStatus, soilStatus: parcelP.soilStatus, topoStatus: parcelP.topoStatus, lang: l),

                      // ── Diagnostics ──
                      SectionLabel('🔬 ${l == 'fr' ? 'DIAGNOSTICS' : 'DIAGNOSTICS'}'),
                      if (parcel.diagnostics.isEmpty)
                        InfoBox(l == 'fr' ? 'Aucun diagnostic réalisé sur cette parcelle.' : 'No diagnostics on this parcel yet.')
                      else
                        ...parcel.diagnostics.map((d) => DiagnosticCard(diag: d, onTap: () {})),

                      // ── Launch diagnostic ──
                      AppButton(
                        label: l == 'fr' ? '▸ Lancer un nouveau diagnostic' : '▸ Start new diagnostic',
                        gold: true, full: true,
                        onPressed: () => _launchDiagnostic(context, l),
                      ),
                      const SizedBox(height: 16),

                      // ── Delete ──
                      Center(
                        child: TextButton(
                          onPressed: () => _confirmDelete(context, l),
                          child: Text(l == 'fr' ? '🗑️ Supprimer cette parcelle' : '🗑️ Delete this parcel', style: const TextStyle(color: AppColors.error, fontSize: 13)),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _launchDiagnostic(BuildContext context, String l) {
    final parcel = context.read<ParcelProvider>().current;
    if (parcel == null) return;
    context.read<DiagnosticProvider>().init(parcel, l);
    Navigator.of(context).pushNamed(Routes.diagnostic);
  }

  void _confirmDelete(BuildContext context, String l) async {
    final parcel = context.read<ParcelProvider>().current;
    if (parcel == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l == 'fr' ? 'Supprimer "${parcel.name}" ?' : 'Delete "${parcel.name}"?'),
        content: Text(l == 'fr' ? 'Cette action est irréversible.' : 'This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l == 'fr' ? 'Annuler' : 'Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), onPressed: () => Navigator.pop(c, true), child: const Text('Supprimer', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<ParcelProvider>().deleteParcel(parcel.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}
