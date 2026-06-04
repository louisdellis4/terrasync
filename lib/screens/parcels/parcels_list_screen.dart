import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/widgets.dart';

class ParcelsListScreen extends StatelessWidget {
  const ParcelsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final parcelP = context.watch<ParcelProvider>();
    final parcels = parcelP.parcels;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l == 'fr' ? 'Mes Parcelles' : 'My Parcels', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
        backgroundColor: AppColors.bg,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.green, size: 26),
            onPressed: () => Navigator.of(context).pushNamed(Routes.newParcel),
          ),
        ],
      ),
      body: parcelP.isLoading
          ? const Center(child: CircularProgressIndicator())
          : parcels.isEmpty
              ? EmptyState(
                  emoji: '🌾',
                  message: l == 'fr' ? 'Aucune parcelle pour l\'instant.\nAjoutez votre première parcelle !' : 'No parcels yet.\nAdd your first parcel!',
                  actionLabel: l == 'fr' ? '+ Nouvelle parcelle' : '+ New parcel',
                  onAction: () => Navigator.of(context).pushNamed(Routes.newParcel),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  itemCount: parcels.length,
                  itemBuilder: (ctx, i) {
                    final p = parcels[i];
                    return Dismissible(
                      key: Key(p.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.delete_outline, color: Colors.white, size: 24),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                          context: ctx,
                          builder: (c) => AlertDialog(
                            title: Text(l == 'fr' ? 'Supprimer ?' : 'Delete?'),
                            content: Text(l == 'fr' ? 'La parcelle "${p.name}" sera supprimée définitivement.' : 'Parcel "${p.name}" will be permanently deleted.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l == 'fr' ? 'Annuler' : 'Cancel')),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                onPressed: () => Navigator.pop(c, true),
                                child: Text(l == 'fr' ? 'Supprimer' : 'Delete', style: const TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) => context.read<ParcelProvider>().deleteParcel(p.id),
                      child: ParcelCard(
                        parcel: p,
                        onTap: () {
                          context.read<ParcelProvider>().setCurrent(p);
                          Navigator.of(context).pushNamed(Routes.parcelDetail);
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: parcels.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => Navigator.of(context).pushNamed(Routes.newParcel),
              backgroundColor: AppColors.green,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}
