import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_provider.dart';
import '../core/theme.dart';

class IncomeDetailScreen extends StatelessWidget {
  const IncomeDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);

    // Filter rooms that have paid > 0
    final paidRooms = provider.rooms.where((r) => r.paid > 0).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rincian Dana Masuk'),
        elevation: 0,
      ),
      body: paidRooms.isEmpty
          ? const Center(child: Text('Belum ada dana masuk.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: paidRooms.length,
              itemBuilder: (context, index) {
                final room = paidRooms[index];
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
                          color: AppTheme.success.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child:
                            Icon(Icons.arrow_downward, color: AppTheme.success),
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
                              room.tenant.isNotEmpty
                                  ? room.tenant
                                  : 'Tanpa Nama',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Rp ${formatter.format(room.paid)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.success,
                          fontSize: 16,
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
