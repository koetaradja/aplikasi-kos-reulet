import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../core/app_provider.dart';
import '../core/models/room_model.dart';
import '../core/theme.dart';
import 'detail_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // _activeFloor is now in AppProvider
  String _searchQuery = '';
  bool _isSearchVisible = false;

  @override
  void initState() {
    super.initState();
    // Check for notifications after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkNotifications();
    });
  }

  void _checkNotifications() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final upcomingExpirations = provider.rooms.where((r) {
      if (r.status != 'occupied' || r.leaseEndDate.isEmpty) return false;
      try {
        final end = DateTime.parse(r.leaseEndDate);
        final now = DateTime.now();
        final diff = end.difference(now).inDays;
        return diff >= 0 && diff <= 14; // Notify if expiring in 2 weeks
      } catch (_) {
        return false;
      }
    }).toList();

    if (upcomingExpirations.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.notifications_active, color: Colors.amber),
              SizedBox(width: 8),
              Text('Pemberitahuan'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Masa sewa kamar berikut akan segera habis:'),
              const SizedBox(height: 8),
              ...upcomingExpirations.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• Kamar ${r.number} (${r.tenant})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final rooms = appProvider.rooms;
    final theme = Theme.of(context);

    // Filter Logic
    final filteredRooms = rooms.where((room) {
      final matchesFloor = room.floor == appProvider.activeFloor;
      final matchesSearch = room.number.contains(_searchQuery) ||
          room.tenant.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFloor && matchesSearch;
    }).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header & Search
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang, Admin',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'KOS Kita Reulet',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isSearchVisible = !_isSearchVisible;
                            if (!_isSearchVisible) _searchQuery = '';
                          });
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: theme.dividerColor.withOpacity(0.1)),
                          ),
                          child: Icon(
                              _isSearchVisible ? Icons.close : Icons.search,
                              color: AppTheme.accent),
                        ),
                      ),
                    ],
                  ),

                  // Collapsible Search Bar
                  if (_isSearchVisible)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark
                            ? AppTheme.darkCard
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.dividerColor.withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              autofocus: true,
                              onChanged: (val) =>
                                  setState(() => _searchQuery = val),
                              decoration: const InputDecoration(
                                hintText: 'Cari kamar atau penyewa...',
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Floor Tabs
          SliverToBoxAdapter(
            child: Container(
              height: 40,
              margin: const EdgeInsets.only(bottom: 24),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildFloorTab(1, appProvider),
                  const SizedBox(width: 12),
                  _buildFloorTab(2, appProvider),
                ],
              ),
            ),
          ),

          // Room Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.0, // Square as requested
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final room = filteredRooms[index];
                return _buildRoomCard(context, room);
              }, childCount: filteredRooms.length),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ), // Bottom padding
        ],
      ),
    );
  }

  Widget _buildFloorTab(int floor, AppProvider provider) {
    bool isActive = provider.activeFloor == floor;
    return GestureDetector(
      onTap: () => provider.setFloor(floor),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppTheme.accent : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Center(
          child: Text(
            'Lantai $floor',
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomCard(BuildContext context, RoomModel room) {
    final theme = Theme.of(context);
    bool isOccupied = room.status == 'occupied';
    bool isFullyPaid = room.isFullyPaid;
    int monthsLate = room.calculatedMonthsLate;
    bool isLate = isOccupied && !isFullyPaid && monthsLate > 2;

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => DetailScreen(roomId: room.id),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Container(
                color: isOccupied
                    ? Colors.grey[200]
                    : Colors.grey[100], // Consistent Base
                child: room.roomImage != null
                    ? (room.roomImage!.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: room.roomImage!,
                            fit: BoxFit.cover,
                            fadeInDuration: const Duration(
                                milliseconds: 100), // Faster fade
                            placeholder: (context, url) => Container(
                                color: isOccupied
                                    ? Colors.grey[200]
                                    : Colors.grey[100]),
                            errorWidget: (context, url, error) => Icon(
                              Icons.error,
                              color: Colors.grey[400],
                            ),
                          )
                        : Image.file(
                            File(room.roomImage!),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: isOccupied
                                    ? Colors.grey[200]
                                    : Colors.grey[100],
                                child:
                                    Icon(Icons.error, color: Colors.grey[400]),
                              );
                            },
                          ))
                    : Container(
                        color: isOccupied ? Colors.grey[300] : Colors.grey[200],
                        child:
                            Icon(Icons.home, size: 40, color: Colors.grey[400]),
                      ),
              ),
            ),

            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black54, Colors.transparent],
                  ),
                ),
              ),
            ),

            // Status Badge & AC Badge (Top Left)
            Positioned(
              top: 12,
              left: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isOccupied
                          ? (isFullyPaid ? Colors.blue : AppTheme.danger)
                          : AppTheme.success,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isOccupied
                          ? (isFullyPaid ? 'LUNAS' : 'BELUM')
                          : 'TERSEDIA',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      room.type == 'ac' ? 'AC' : 'Non-AC',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Warning Icon (Top Right - Late Payment)
            if (isLate)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.danger,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Icon(
                    Icons.warning,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),

            // Large Number Overlay (Bottom Right) & Tenant Name
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      isOccupied ? room.tenant : 'Siap Huni',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    room.number,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        const Shadow(color: Colors.black, blurRadius: 10)
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
