import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import '../core/app_provider.dart';
import '../core/theme.dart';
import 'prediction_screen.dart';
import 'income_detail_screen.dart';
import 'pending_detail_screen.dart';
import 'expense_screen.dart';
import '../core/models/history_model.dart';
import '../core/services/auth_service.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  String _financePeriod = 'Bulanan';
  // Removed _forecastDate as it's no longer used

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);

    // Stats
    final totalIncome = appProvider.totalReceivedIncome;
    final totalExpense = appProvider.getExpensesByPeriod(_financePeriod);
    final totalPending = appProvider.totalPotentialIncome - totalIncome;

    final acRooms = appProvider.rooms.where((r) => r.type == 'ac').toList();
    final nonAcRooms =
        appProvider.rooms.where((r) => r.type == 'non-ac').toList();
    final acOccupied = acRooms.where((r) => r.status == 'occupied').length;
    final nonAcOccupied =
        nonAcRooms.where((r) => r.status == 'occupied').length;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 60, 20, 100),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Keuangan & Statistik',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20, // Slightly reduced font size
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 0,
                    ),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: DropdownButton<String>(
                      value: _financePeriod,
                      icon: const Icon(Icons.filter_list, size: 14),
                      elevation: 16,
                      style: theme.textTheme.bodySmall,
                      underline: Container(height: 0),
                      onChanged: (String? newValue) {
                        setState(() {
                          _financePeriod = newValue!;
                        });
                      },
                      items: <String>['Mingguan', 'Bulanan', 'Tahunan']
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Balance Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1C1C1E), Color(0xFF3A3A3C)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Dana Masuk',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const IncomeDetailScreen()),
                    ),
                    child: Text(
                      NumberFormat.currency(
                        locale: 'id_ID',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      ).format(totalIncome),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ExpenseScreen()),
                          ),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.build_circle,
                                      size: 16,
                                      color: Color(0xFFFCA5A5),
                                    ), // Rose-300
                                    SizedBox(width: 6),
                                    Text(
                                      'Keluar',
                                      style: TextStyle(
                                        color: Color(0xFFFCA5A5),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  NumberFormat.compact(
                                    locale: 'id',
                                  ).format(totalExpense),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PendingDetailScreen()),
                          ),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.schedule,
                                      size: 16,
                                      color: Color(0xFFFDBA74),
                                    ), // Orange-300
                                    SizedBox(width: 6),
                                    Text(
                                      'Tertunda',
                                      style: TextStyle(
                                        color: Color(0xFFFDBA74),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  NumberFormat.compact(
                                    locale: 'id',
                                  ).format(totalPending),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Occupancy Chart
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Status Okupansi',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Icon(Icons.bar_chart, color: Colors.grey),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 15,
                            height: 15,
                            color: AppTheme.success,
                          ),
                          const SizedBox(height: 4),
                          const Text('Terisi',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 12)),
                          Text(
                            '${acOccupied + nonAcOccupied}',
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            width: 15,
                            height: 15,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 4),
                          const Text('Kosong',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 12)),
                          Text(
                            '${(acRooms.length + nonAcRooms.length) - (acOccupied + nonAcOccupied)}',
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Chart with Center Text
                  Center(
                    child: SizedBox(
                      height: 200,
                      width: 200,
                      child: Stack(
                        children: [
                          CustomPaint(
                            size: const Size(200, 200),
                            painter: DonutChartPainter(
                              occupied: acOccupied + nonAcOccupied,
                              empty: (acRooms.length + nonAcRooms.length) -
                                  (acOccupied + nonAcOccupied),
                              occupiedColor: AppTheme.success,
                              emptyColor: Colors.grey,
                            ),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${((acOccupied + nonAcOccupied) / (acRooms.length + nonAcRooms.length) * 100).toStringAsFixed(0)}%',
                                  style:
                                      theme.textTheme.headlineLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 32,
                                  ),
                                ),
                                Text(
                                  'Terisi',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Horizontal Bar for Room Types
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tipe Kamar',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildHorizontalBarChart(
                      acRooms.length, nonAcRooms.length, theme),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Forecasting
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PredictionScreen()),
              ),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border:
                      Border.all(color: theme.dividerColor.withOpacity(0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.history_toggle_off, color: AppTheme.accent),
                        const SizedBox(width: 8),
                        Text(
                          'Prediksi Ketersediaan',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.dividerColor.withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Kamar Kosong Terdekat',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            'Sekarang',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.dividerColor.withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Lihat Ketersediaan Kamar Terdekat',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios,
                              size: 14, color: AppTheme.accent),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.history, color: AppTheme.accent),
                const SizedBox(width: 8),
                Text(
                  'Riwayat Keuangan',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildHistoryList(appProvider, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalBarChart(
      int acCount, int nonAcCount, ThemeData theme) {
    if (acCount == 0 && nonAcCount == 0) {
      return Container(
        height: 20,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(10),
        ),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 30,
            child: Row(
              children: [
                if (acCount > 0)
                  Expanded(
                    flex: acCount,
                    child: Container(
                      color: const Color(0xFF0A84FF),
                      alignment: Alignment.center,
                      child: Text(
                        '$acCount AC',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                if (nonAcCount > 0)
                  Expanded(
                    flex: nonAcCount,
                    child: Container(
                      color: const Color(0xFF30D158),
                      alignment: Alignment.center,
                      child: Text(
                        '$nonAcCount Non-AC',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  color: const Color(0xFF0A84FF),
                ),
                const SizedBox(width: 4),
                const Text('AC', style: TextStyle(fontSize: 12)),
              ],
            ),
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  color: const Color(0xFF30D158),
                ),
                const SizedBox(width: 4),
                const Text('Non-AC', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHistoryList(AppProvider provider, ThemeData theme) {
    if (provider.history.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: Text('Belum ada riwayat sewa.')),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.history.length,
      itemBuilder: (context, index) {
        final item = provider.history[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
          ),
          child: InkWell(
            onTap: () => _showHistoryDetail(context, item),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.history, color: Colors.blue),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kamar ${item.roomNumber} - ${item.tenantName}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Selesai: ${item.endDate}',
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _handleDeleteHistory(context, item),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showHistoryDetail(BuildContext context, HistoryModel item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Riwayat'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Kamar', item.roomNumber),
              _detailRow('Penyewa', item.tenantName),
              _detailRow('No. HP', item.phone),
              const Divider(),
              _detailRow('Kontak Darurat', item.emergencyContact),
              _detailRow('Telp Darurat', item.emergencyContactPhone),
              _detailRow('Tipe', item.tenantType),
              _detailRow('Detail', item.tenantDetail),
              const Divider(),
              _detailRow('Mulai Sewa', item.startDate),
              _detailRow('Selesai Sewa', item.endDate),
              _detailRow(
                  'Total Bayar',
                  NumberFormat.currency(
                          locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                      .format(item.totalPaid)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value.isNotEmpty ? value : '-',
              style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Future<void> _handleDeleteHistory(
      BuildContext context, HistoryModel item) async {
    final passwordController = TextEditingController();
    final authService = AuthService(); // Or use Provider if available
    final provider = Provider.of<AppProvider>(context, listen: false);

    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Masukkan password untuk menghapus riwayat ini secara permanen.'),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Basic check, ideally pass logic to secure handler
              if (passwordController.text.isEmpty) return;

              // Check password
              String? error =
                  await authService.checkPassword(passwordController.text);
              if (error == null) {
                // Success
                Navigator.pop(context, true);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error)),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await provider.deleteHistory(item.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Riwayat dihapus')),
      );
    }
  }
}

class DonutChartPainter extends CustomPainter {
  final int occupied;
  final int empty;
  final Color occupiedColor;
  final Color emptyColor;

  DonutChartPainter({
    required this.occupied,
    required this.empty,
    required this.occupiedColor,
    required this.emptyColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = 25.0; // Thicker stroke

    // Draw Background Ring
    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = emptyColor.withOpacity(0.15); // Softer background
    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    final total = occupied + empty;
    if (total == 0) return;

    final occupiedSweep = 2 * pi * (occupied / total);
    final rect =
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    // Draw Occupied Arc
    final paintOccupied = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round // Rounded caps
      ..color = occupiedColor;

    // Rotate -90 degrees to start from top
    canvas.drawArc(rect, -pi / 2, occupiedSweep, false, paintOccupied);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
