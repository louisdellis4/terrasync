import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../models/app_data.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/widgets.dart';

class Step6Funding extends StatelessWidget {
  const Step6Funding({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Tr.get('fundTitle', l), style: AppTheme.title),
          const SizedBox(height: 6),
          Text(Tr.get('fundSub', l), style: AppTheme.subtitle),
          const SizedBox(height: 20),

          ...AppData.fundingPrograms.map((f) => AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('📋 ${f.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                    AppTag.gold(f.type),
                  ]),
                  const SizedBox(height: 8),
                  Text(f.desc(l), style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.55)),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(Tr.get('elig', l), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    Text('${f.eligible}/${f.total} ${Tr.get('critMet', l)}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.greenAccent)),
                  ]),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: f.eligible / f.total,
                      minHeight: 8,
                      backgroundColor: AppColors.borderLight,
                      valueColor: const AlwaysStoppedAnimation(AppColors.greenAccent),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('${Tr.get('maxFund', l)}: ${f.maxFund}',
                      style: const TextStyle(fontSize: 12, color: AppColors.goldDark, fontWeight: FontWeight.w600)),
                ]),
              )),

          const SizedBox(height: 8),
          SectionLabel('📞 ${Tr.get('contacts', l)}'),
          const AppCard(
            child: Column(children: [
              AppDataRow(label: '☎️ Chambre d\'Agriculture', value: 'Conseil technique'),
              AppDataRow(label: '📋 DDT', value: 'Réglementaire'),
              AppDataRow(label: '🌳 AFAF', value: 'Réseau agroforesterie'),
              AppDataRow(label: '🗺️ Plani\'Foresterie', value: 'Lucas Bothorel'),
            ]),
          ),
        ],
      ),
    );
  }
}
