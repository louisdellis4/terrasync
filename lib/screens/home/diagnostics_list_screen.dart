import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/widgets.dart';

class DiagnosticsListScreen extends StatelessWidget {
  const DiagnosticsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final parcels = context.watch<ParcelProvider>().parcels;

    final allDiags = parcels.expand((p) => p.diagnostics.map((d) => (parcel: p, diag: d))).toList();
    allDiags.sort((a, b) => b.diag.createdAt.compareTo(a.diag.createdAt));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l == 'fr' ? 'Diagnostics' : 'Diagnostics', style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.bg,
        elevation: 0,
      ),
      body: allDiags.isEmpty
          ? EmptyState(
              emoji: '🔬',
              message: l == 'fr' ? 'Aucun diagnostic réalisé.\nLancez un diagnostic depuis une parcelle.' : 'No diagnostics yet.\nStart one from a parcel.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: allDiags.length,
              separatorBuilder: (_, __) => const SizedBox.shrink(),
              itemBuilder: (_, i) {
                final item = allDiags[i];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.parcel.name, style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                    const SizedBox(height: 4),
                    DiagnosticCard(diag: item.diag, onTap: () {}),
                  ],
                );
              },
            ),
    );
  }
}
