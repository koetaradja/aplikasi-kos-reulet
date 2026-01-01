import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_provider.dart';
import '../core/theme.dart';

class PendingDetailScreen extends StatelessWidget {
  const PendingDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);

    // Filter occupied rooms where paid < price
    final pendingRooms = provider.rooms
        .where((r) => r.status == 'occupied' && r.paid < r.price)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rincian Pembayaran Tertunda'),
        elevation: 0,
      ),
      body: pendingRooms.isEmpty
          ? const Center(child: Text('Tidak ada pembayaran tertunda.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: pendingRooms.length,
              itemBuilder: (context, index) {
                final room = pendingRooms[index];
                final pendingAmount = room.price - room.paid;
                final formatter = NumberFormat("#,###", "id_ID");

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: theme.dividerColor.withOpacity(0.1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.warning.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.access_time_filled,
                            color: AppTheme.warning),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kamar ${room.number}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              room.tenant,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rp ${formatter.format(pendingAmount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.warning,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Kurang',
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
