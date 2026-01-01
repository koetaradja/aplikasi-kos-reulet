import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_provider.dart';

import '../core/theme.dart';

class PredictionScreen extends StatelessWidget {
  const PredictionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);

    // Filter occupied rooms and sort by end date
    // Priority: leaseEndDate -> paidUntil
    final occupiedRooms =
        provider.rooms.where((r) => r.status == 'occupied').toList();

    occupiedRooms.sort((a, b) {
      DateTime dateA =
          DateTime.now().add(const Duration(days: 3650)); // Far future default
      DateTime dateB = DateTime.now().add(const Duration(days: 3650));

      if (a.leaseEndDate.isNotEmpty) {
        dateA = DateTime.tryParse(a.leaseEndDate) ?? dateA;
      } else if (a.paidUntil.isNotEmpty)
        dateA = DateTime.tryParse(a.paidUntil) ?? dateA;

      if (b.leaseEndDate.isNotEmpty) {
        dateB = DateTime.tryParse(b.leaseEndDate) ?? dateB;
      } else if (b.paidUntil.isNotEmpty)
        dateB = DateTime.tryParse(b.paidUntil) ?? dateB;

      return dateA.compareTo(dateB);
    });

    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prediksi Ketersediaan'),
        elevation: 0,
      ),
      body: occupiedRooms.isEmpty
          ? const Center(child: Text('Tidak ada kamar terisi.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: occupiedRooms.length,
              itemBuilder: (context, index) {
                final room = occupiedRooms[index];

                DateTime? endDate;
                if (room.leaseEndDate.isNotEmpty) {
                  endDate = DateTime.tryParse(room.leaseEndDate);
                } else if (room.paidUntil.isNotEmpty) {
                  endDate = DateTime.tryParse(room.paidUntil);
                }

                String timeText = 'Tanggal tidak valid';
                Color timeColor = Colors.grey;
                int daysLeft = 0;

                if (endDate != null) {
                  daysLeft = endDate.difference(now).inDays;
                  if (daysLeft < 0) {
                    timeText = 'Lewat ${-daysLeft} hari';
                    timeColor = AppTheme.danger;
                  } else if (daysLeft == 0) {
                    timeText = 'Hari ini';
                    timeColor = AppTheme.warning;
                  } else {
                    timeText = '$daysLeft hari lagi';
                    timeColor = AppTheme.success;
                  }
                }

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
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            room.number,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room.tenant,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Berakhir: ${endDate != null ? DateFormat('d MMM yyyy').format(endDate) : '-'}',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: timeColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          timeText,
                          style: TextStyle(
                            color: timeColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
