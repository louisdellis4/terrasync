import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../models/app_data.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/diagnostic_provider.dart';
import '../../services/pdf_service.dart';
import '../../widgets/widgets.dart';

class Step5Design extends StatelessWidget {
  const Step5Design({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final diagP = context.watch<DiagnosticProvider>();
    final sc = AppData.getScenario(diagP.scenarioId);
    final proj = diagP.toProject();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Tr.get('designTitle', l), style: AppTheme.title),
          const SizedBox(height: 20),

          Center(child: Column(children: [
            const Text('✅', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 8),
            Text(Tr.get('ready', l), style: AppTheme.title.copyWith(fontSize: 22)),
          ])),
          const SizedBox(height: 24),

          SectionLabel(Tr.get('layout', l)),
          AppCard(
            child: Center(child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('🌳\n🌳\n🌳', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, height: 1.4)),
                const SizedBox(width: 8),
                _AlleyBox(),
                const SizedBox(width: 8),
                const Text('🌳\n🌳\n🌳', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, height: 1.4)),
                const SizedBox(width: 8),
                _AlleyBox(),
                const SizedBox(width: 8),
                const Text('🌳\n🌳\n🌳', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, height: 1.4)),
              ]),
              const SizedBox(height: 8),
              Text('5m × ${sc.spacing}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ])),
          ),

          SectionLabel(Tr.get('impacts', l)),
          ...[
            [Tr.get('carbonPot', l), '0.5–1.5', 'tCO₂/ha/yr', Tr.get('medium', l)],
            [Tr.get('yieldI', l), '-5 → +10%', '', Tr.get('variable', l)],
            [Tr.get('biodiv', l), '+30–50%', Tr.get('treesHa', l), Tr.get('positive', l)],
            [Tr.get('treeDens', l), '50', Tr.get('treesHa', l), Tr.get('medium', l)],
          ].map((r) => AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r[0], style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                  const SizedBox(height: 4),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(r[1], style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    if (r[2].isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(r[2], style: const TextStyle(fontSize: 13, color: AppColors.muted))),
                    ],
                  ]),
                  const SizedBox(height: 6),
                  AppTag(r[3]),
                ]),
              )),

          SectionLabel('📍 ${Tr.get('details', l)}'),
          AppCard(child: Column(children: [
            if (diagP.parcel != null)
              AppDataRow(label: l == 'fr' ? 'Coordonnées' : 'Coordinates', value: diagP.parcel!.coords),
            if (diagP.envData?.climate != null) AppDataRow(label: Tr.get('temp', l), value: diagP.envData!.climate!.temp),
            if (diagP.envData?.soil != null) AppDataRow(label: Tr.get('soil', l), value: '${diagP.envData!.soil!.texture} (${diagP.envData!.soil!.clay})'),
            if (diagP.envData?.topo != null) AppDataRow(label: Tr.get('elev', l), value: diagP.envData!.topo!.elev),
          ])),

          SectionLabel(Tr.get('system', l)),
          AppCard(child: Column(children: [
            AppDataRow(label: l == 'fr' ? 'Type' : 'Type', value: sc.type(l)),
            AppDataRow(label: l == 'fr' ? 'Essences' : 'Species', value: sc.species(l)),
            AppDataRow(label: l == 'fr' ? 'Densité' : 'Density', value: sc.density(l)),
          ])),

          AppButton(
            label: '📄 ${Tr.get('exportPdf', l)}',
            primary: true,
            full: true,
            onPressed: () async {
              try {
                await PdfService.generateAndShare(proj, l);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(Tr.get('pdfError', l))),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class _AlleyBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(color: AppColors.goldLight, borderRadius: BorderRadius.circular(12)),
      child: const Column(children: [
        Text('🌾🌾🌾', style: TextStyle(fontSize: 16)),
        SizedBox(height: 4),
        Text('24m', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.goldDark)),
      ]),
    );
  }
}
