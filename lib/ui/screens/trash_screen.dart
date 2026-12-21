import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/crm_controller.dart';
import '../widgets/crm_widgets.dart';

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key, required this.controller});
  final CrmController controller;

  String _daysLeftLabel(DateTime? deletedAt) {
    if (deletedAt == null) return '30d retention';
    final expiry = deletedAt.add(const Duration(days: 30));
    final days = expiry.difference(DateTime.now().toUtc()).inDays;
    if (days <= 0) return 'Expires today';
    return '$days day${days == 1 ? '' : 's'} left';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final p = context.palette;
        final snap = controller.snapshot;
        final trashedClients =
            (snap?.clients ?? const []).where((c) => c.isDeleted).toList()
              ..sort(
                (a, b) => (b.deletedAt ?? b.updatedAt).compareTo(
                  a.deletedAt ?? a.updatedAt,
                ),
              );
        final trashedDeals =
            (snap?.deals ?? const []).where((d) => d.isDeleted).toList()..sort(
              (a, b) => (b.deletedAt ?? b.updatedAt).compareTo(
                a.deletedAt ?? a.updatedAt,
              ),
            );
        final clientsById = controller.clientsById;

        return Scaffold(
          appBar: AppBar(title: const Text('30-Day Trash Bin')),
          body: (trashedClients.isEmpty && trashedDeals.isEmpty)
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    EmptyStateCard(
                      icon: Icons.delete_sweep_outlined,
                      title: 'Trash is empty',
                      subtitle:
                          'Deleted clients and deals stay recoverable here for 30 days.',
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  children: [
                    if (trashedDeals.isNotEmpty) ...[
                      Text(
                        'DELETED DEALS (${trashedDeals.length})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: p.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...trashedDeals.map((deal) {
                        final client = clientsById[deal.clientId];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              title: Text(
                                deal.workTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${client?.name ?? 'Client'} · ${_daysLeftLabel(deal.deletedAt)}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: p.muted,
                                ),
                              ),
                              trailing: TextButton.icon(
                                onPressed: () => controller.restoreDeal(deal),
                                icon: const Icon(
                                  Icons.restore_rounded,
                                  size: 18,
                                ),
                                label: const Text('Restore'),
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                    ],
                    if (trashedClients.isNotEmpty) ...[
                      Text(
                        'DELETED CLIENTS (${trashedClients.length})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: p.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...trashedClients.map(
                        (client) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              title: Text(
                                client.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${client.phone} · ${_daysLeftLabel(client.deletedAt)}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: p.muted,
                                ),
                              ),
                              trailing: TextButton.icon(
                                onPressed: () =>
                                    controller.restoreClient(client),
                                icon: const Icon(
                                  Icons.restore_rounded,
                                  size: 18,
                                ),
                                label: const Text('Restore'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}
