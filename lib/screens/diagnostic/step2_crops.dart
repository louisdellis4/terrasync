import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../models/app_data.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/diagnostic_provider.dart';
import '../../widgets/widgets.dart';

class Step2Crops extends StatelessWidget {
  const Step2Crops({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final diagP = context.watch<DiagnosticProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Tr.get('cropsTitle', l), style: AppTheme.title),
          const SizedBox(height: 6),
          Text(Tr.get('cropsSub', l), style: AppTheme.subtitle),
          const SizedBox(height: 20),

          if (diagP.crops.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(Tr.get('selectOneCrop', l),
                  style: const TextStyle(fontSize: 12, color: AppColors.warning)),
            ),

          ...AppData.cropCategories.map((cat) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel(cat.label),
                  ...cat.crops.map((c) => SelectionTile(
                        title: c.name(l),
                        subtitle: c.sub(l),
                        selected: diagP.crops.contains(c.id),
                        onTap: () => context.read<DiagnosticProvider>().toggleCrop(c.id),
                      )),
                  const SizedBox(height: 8),
                ],
              )),
        ],
      ),
    );
  }
}
