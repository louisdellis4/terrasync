import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/diagnostic_provider.dart';
import '../../widgets/widgets.dart';

class Step1Environment extends StatelessWidget {
  const Step1Environment({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final diagP = context.watch<DiagnosticProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Tr.get('diagTitle', l), style: AppTheme.title),
          const SizedBox(height: 4),
          Text(Tr.get('diagSub', l), style: AppTheme.subtitle),
          const SizedBox(height: 20),

          if (diagP.parcel != null)
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const Text('📍', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(diagP.parcel!.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(
                    diagP.parcel!.locationName.isNotEmpty ? diagP.parcel!.locationName : diagP.parcel!.coords,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ])),
              ]),
            ),

          SectionLabel('🌡️ ${Tr.get('envData', l).toUpperCase()}'),

          if (diagP.isEnvLoading)
            ...List.generate(3, (_) => const ShimmerCard(height: 110))
          else if (diagP.envData == null)
            Column(children: [
              InfoBox(l == 'fr'
                  ? 'Les données environnementales n\'ont pas encore été chargées pour cette parcelle.'
                  : 'Environmental data has not been loaded for this parcel yet.'),
              AppButton(
                label: '🌡️ ${Tr.get('loadData', l)}',
                primary: true,
                full: true,
                onPressed: () => context.read<DiagnosticProvider>().fetchEnvData(),
              ),
            ])
          else ...[
            EnvDataCards(
              env: diagP.envData!,
              climateStatus: diagP.climateStatus,
              soilStatus: diagP.soilStatus,
              topoStatus: diagP.topoStatus,
              lang: l,
            ),
            AppButton(
              label: '🔄 ${Tr.get('refreshData', l)}',
              full: true,
              onPressed: () => context.read<DiagnosticProvider>().fetchEnvData(),
            ),
          ],
          const SizedBox(height: 8),
          InfoBox(Tr.get('dataNote', l)),
        ],
      ),
    );
  }
}
