import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../models/app_data.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/diagnostic_provider.dart';
import '../../services/pdf_service.dart';
import '../../widgets/widgets.dart';

class Step7ActionPlan extends StatelessWidget {
  const Step7ActionPlan({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final diagP = context.watch<DiagnosticProvider>();
    final actionSteps = Tr.getList('actionSteps', l);
    final sc = AppData.getScenario(diagP.scenarioId);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Column(children: [
            const Text('🎉', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 8),
            Text(Tr.get('complete', l), style: AppTheme.title.copyWith(fontSize: 24)),
            const SizedBox(height: 4),
            Text(Tr.get('completeSub', l), style: AppTheme.subtitle, textAlign: TextAlign.center),
          ])),
          const SizedBox(height: 24),

          SectionLabel(Tr.get('summary', l)),
          AppCard(child: Column(children: [
            if (diagP.parcel != null)
              AppDataRow(label: l == 'fr' ? 'Parcelle' : 'Parcel', value: diagP.parcel!.name),
            AppDataRow(label: l == 'fr' ? 'Scénario' : 'Scenario', value: sc.name(l)),
            AppDataRow(
              label: l == 'fr' ? 'Compatibilité' : 'Compatibility',
              value: '${diagP.getAdjustedScore(sc.id)}%',
            ),
            if (diagP.farmSize.isNotEmpty)
              AppDataRow(label: l == 'fr' ? 'Surface' : 'Area', value: '${diagP.farmSize} ha'),
            if (diagP.crops.isNotEmpty)
              AppDataRow(
                label: l == 'fr' ? 'Cultures' : 'Crops',
                value: diagP.crops.take(3).join(', ') + (diagP.crops.length > 3 ? '...' : ''),
              ),
          ])),

          SectionLabel(Tr.get('actionPlanTitle', l)),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              ...actionSteps.asMap().entries.map((e) {
                final checked = e.key < diagP.actionChecks.length ? diagP.actionChecks[e.key] : false;
                return GestureDetector(
                  onTap: () => context.read<DiagnosticProvider>().toggleActionCheck(e.key),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 26, height: 26,
                        decoration: BoxDecoration(
                          color: AppColors.greenPale,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(child: Text('${e.key + 1}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.greenMid))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(e.value,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            decoration: checked ? TextDecoration.lineThrough : null,
                            color: checked ? AppColors.muted : AppColors.text,
                          ))),
                      const SizedBox(width: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                          color: checked ? AppColors.greenAccent : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: checked ? AppColors.greenAccent : AppColors.border, width: 2),
                        ),
                        child: checked ? const Icon(Icons.check, size: 14, color: AppColors.white) : null,
                      ),
                    ]),
                  ),
                );
              }),
            ]),
          ),

          const SizedBox(height: 8),

          AppButton(
            label: '📄 ${Tr.get('exportPdf', l)}',
            primary: true,
            full: true,
            onPressed: () async {
              try {
                await PdfService.generateAndShare(diagP.toProject(), l);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(Tr.get('pdfError', l))),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 10),

          AppButton(
            label: '📋 ${Tr.get('copySummary', l)}',
            full: true,
            onPressed: () {
              final summary = _buildSummary(diagP, sc, l);
              Clipboard.setData(ClipboardData(text: summary));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(Tr.get('copiedToClipboard', l))),
              );
            },
          ),
          const SizedBox(height: 20),

          const Divider(color: AppColors.borderLight),
          const SizedBox(height: 12),

          AppButton(
            label: '◂ ${Tr.get('backToParcel', l)}',
            full: true,
            onPressed: () {
              context.read<DiagnosticProvider>().complete();
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 10),

          AppButton(
            label: '🏠 ${Tr.get('backToDashboard', l)}',
            full: true,
            onPressed: () {
              context.read<DiagnosticProvider>().complete();
              Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
            },
          ),
        ],
      ),
    );
  }

  String _buildSummary(DiagnosticProvider diagP, dynamic sc, String l) {
    final lines = <String>[
      'TerraSync — ${l == 'fr' ? 'Rapport Agroforestier' : 'Agroforestry Report'}',
      '---',
      if (diagP.parcel != null) '${l == 'fr' ? 'Parcelle' : 'Parcel'}: ${diagP.parcel!.name}',
      '${l == 'fr' ? 'Scénario' : 'Scenario'}: ${sc.name(l)}',
      '${l == 'fr' ? 'Compatibilité' : 'Score'}: ${diagP.getAdjustedScore(sc.id)}%',
      if (diagP.farmSize.isNotEmpty) '${l == 'fr' ? 'Surface' : 'Area'}: ${diagP.farmSize} ha',
      if (diagP.envData?.climate != null) '${l == 'fr' ? 'Température' : 'Temp'}: ${diagP.envData!.climate!.temp}',
      if (diagP.envData?.soil != null) '${l == 'fr' ? 'Sol' : 'Soil'}: ${diagP.envData!.soil!.texture}',
    ];
    return lines.join('\n');
  }
}
