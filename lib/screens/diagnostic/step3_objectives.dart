import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../models/app_data.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/diagnostic_provider.dart';
import '../../widgets/widgets.dart';

class Step3Objectives extends StatelessWidget {
  const Step3Objectives({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final diagP = context.watch<DiagnosticProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Tr.get('objTitle', l), style: AppTheme.title),
          const SizedBox(height: 6),
          Text(Tr.get('objSub', l), style: AppTheme.subtitle),
          const SizedBox(height: 20),

          TextField(
            controller: TextEditingController(text: diagP.farmSize),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: Tr.get('farmSize', l), prefixIcon: const Icon(Icons.straighten, size: 20)),
            onChanged: (v) => context.read<DiagnosticProvider>().setFarmSize(v),
          ),
          const SizedBox(height: 20),

          SectionLabel(Tr.get('objectives', l)),
          if (diagP.objectives.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(Tr.get('selectOneObj', l),
                  style: const TextStyle(fontSize: 12, color: AppColors.warning)),
            ),
          ...AppData.objectives.map((o) => SelectionTile(
                title: o.name(l),
                emoji: o.icon,
                selected: diagP.objectives.contains(o.id),
                onTap: () => context.read<DiagnosticProvider>().toggleObjective(o.id),
              )),

          const SizedBox(height: 16),
          SectionLabel(Tr.get('constraints', l)),
          ...AppData.constraints.map((c) => SelectionTile(
                title: c.name(l),
                selected: diagP.constraints.contains(c.id),
                onTap: () => context.read<DiagnosticProvider>().toggleConstraint(c.id),
              )),
        ],
      ),
    );
  }
}
