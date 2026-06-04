import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final activities = context.watch<ParcelProvider>().activities;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l == 'fr' ? 'Activité récente' : 'Recent Activity', style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: activities.isEmpty
          ? EmptyState(emoji: '🔔', message: l == 'fr' ? 'Aucune activité récente' : 'No recent activity')
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: activities.length,
              itemBuilder: (_, i) => ActivityTile(activity: activities[i], lang: l),
            ),
    );
  }
}
