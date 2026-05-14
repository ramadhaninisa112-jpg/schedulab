import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/empty_state.dart';

class NotificationHistoryScreen extends StatelessWidget {
  const NotificationHistoryScreen({super.key});

  static const routeName = '/notification-history';

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Notifikasi'),
            actions: [
              if (provider.notifications.isNotEmpty)
                IconButton(
                  tooltip: 'Hapus riwayat',
                  icon: const Icon(Icons.delete_sweep_rounded),
                  onPressed: () => _confirmClear(context, provider),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: provider.notifications.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'Belum ada notifikasi',
                  message: 'Riwayat pengingat jadwal akan tampil di sini.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: provider.notifications.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = provider.notifications[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.12),
                          child: Icon(
                            Icons.notifications_active_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(item.body),
                        trailing: Text(
                          _formatDate(item.createdAt),
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context, AppProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus riwayat notifikasi?'),
        content: const Text('Semua riwayat notifikasi lokal akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.clearNotificationHistory();
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute WIB';
  }
}
