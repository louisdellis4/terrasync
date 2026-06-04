import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../models/app_data.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/diagnostic_provider.dart';
import '../../widgets/widgets.dart';

class Step4Scenarios extends StatelessWidget {
  const Step4Scenarios({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final diagP = context.watch<DiagnosticProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Tr.get('scenTitle', l), style: AppTheme.title),
          const SizedBox(height: 6),
          Text(Tr.get('scenSub', l), style: AppTheme.subtitle),
          const SizedBox(height: 20),

          if (diagP.scenarioId == null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(Tr.get('selectOneScen', l),
                  style: const TextStyle(fontSize: 12, color: AppColors.warning)),
            ),

          ...AppData.scenarios.map((sc) {
            final score = diagP.getAdjustedScore(sc.id);
            final selected = diagP.scenarioId == sc.id;
            return AppCard(
              selected: selected,
              onTap: () => context.read<DiagnosticProvider>().selectScenario(sc.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(sc.name(l), style: AppTheme.title.copyWith(fontSize: 18))),
                    AppCheck(checked: selected, radio: true),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    AppTag.gold(sc.type(l)),
                    AppTag('${Tr.get('match', l)}: $score%',
                        bg: AppColors.greenPale, color: AppColors.greenAccent),
                    if (selected) AppTag.live(Tr.get('recommended', l)),
                  ]),
                  const SizedBox(height: 10),
                  Text(sc.desc(l), style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.6)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.alt, borderRadius: BorderRadius.circular(12)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SectionLabel(Tr.get('components', l)),
                      AppDataRow(label: l == 'fr' ? 'Essences' : 'Species', value: sc.species(l)),
                      AppDataRow(label: l == 'fr' ? 'Densité' : 'Density', value: sc.density(l)),
                      AppDataRow(label: l == 'fr' ? 'Espacement' : 'Spacing', value: sc.spacing),
                      AppDataRow(label: l == 'fr' ? 'Cultures' : 'Crops', value: sc.crops(l)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  SectionLabel(Tr.get('benefits', l)),
                  ...sc.benefits(l).map((b) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(children: [
                          const Text('✓', style: TextStyle(color: AppColors.greenAccent, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(b, style: const TextStyle(fontSize: 13))),
                        ]),
                      )),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
