import 'package:flutter/material.dart';
import 'models/room_model.dart';
import 'models/expense_model.dart';
import 'models/history_model.dart';
import 'services/firestore_service.dart';

class AppProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();

  List<RoomModel> _rooms = [];
  List<ExpenseModel> _expenses = [];
  List<HistoryModel> _history = [];
  bool _isDarkMode = true;
  bool _isLoading = true;
  int _activeFloor = 1;

  List<RoomModel> get rooms => _rooms;
  List<ExpenseModel> get expenses => _expenses;
  List<HistoryModel> get history => _history;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  int get activeFloor => _activeFloor;

  AppProvider() {
    _initData();
  }

  void _initData() {
    _firestore.seedInitialData(); // Optional: Seed if empty

    // Subscribe to Rooms
    _firestore.getRooms().listen((roomsData) {
      _rooms = roomsData;
      _isLoading = false;
      notifyListeners();
    });

    // Subscribe to Expenses
    _firestore.getExpenses().listen((expensesData) {
      _expenses = expensesData;
      notifyListeners();
    });

    // Subscribe to History
    _firestore.getHistory().listen((historyData) {
      _history = historyData;
      notifyListeners();
    });
  }

  void setFloor(int floor) {
    _activeFloor = floor;
    // Do NOT notifyListeners() here if only used for persistence,
    // but if UI depends on it (which it does), we MUST notify.
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  Future<void> endLease(int roomId) async {
    final room = _rooms.firstWhere((r) => r.id == roomId);

    // Create History Record
    final history = HistoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      roomId: room.id,
      roomNumber: room.number,
      tenantName: room.tenant,
      phone: room.phone,
      startDate: room.startDate,
      endDate: DateTime.now().toIso8601String().split('T')[0],
      totalPaid: room.paid,
      proofs: room.paymentProofs,
      emergencyContact: room.emergencyContact,
      emergencyContactPhone: room.emergencyContactPhone,
      tenantType: room.tenantType,
      tenantDetail: room.tenantDetail,
    );

    // reset room
    final resetRoom = RoomModel(
      id: room.id,
      number: room.number,
      floor: room.floor,
      type: room.type,
      price: room.price,
      roomImage: room.roomImage,
      status: 'empty',
      // Reset tenant fields
      tenant: '',
      phone: '',
      emergencyContact: '',
      emergencyContactPhone: '',
      paid: 0,
      startDate: '',
      paidUntil: '',
      leaseEndDate: '',
      tenantType: '',
      tenantDetail: '',
      paymentProofs: [],
    );

    await _firestore.addHistory(history);
    await _firestore.updateRoom(resetRoom);
  }

  Future<void> deleteHistory(String id) async {
    await _firestore.deleteHistory(id);
  }

  Future<void> updateRoom(RoomModel updatedRoom) async {
    // Logic from React: handleRoomUpdate
    double finalPrice = updatedRoom.price;
    if (updatedRoom.type == 'ac') {
      finalPrice = 10000000;
    } else {
      finalPrice = 8000000;
    }

    // Auto-update status based on tenant
    String newStatus = updatedRoom.tenant.isNotEmpty ? 'occupied' : 'empty';

    final roomToSave = RoomModel(
      id: updatedRoom.id,
      number: updatedRoom.number,
      floor: updatedRoom.floor,
      type: updatedRoom.type,
      price: finalPrice,
      roomImage: updatedRoom.roomImage,
      status: newStatus,
      tenant: updatedRoom.tenant,
      phone: updatedRoom.phone,
      emergencyContact: updatedRoom.emergencyContact,
      emergencyContactPhone: updatedRoom.emergencyContactPhone,
      paid: updatedRoom.paid,
      startDate: updatedRoom.startDate,
      paidUntil: updatedRoom.paidUntil,
      leaseEndDate: updatedRoom.leaseEndDate,
      tenantType: updatedRoom.tenantType,
      tenantDetail: updatedRoom.tenantDetail,
      paymentProofs: updatedRoom.paymentProofs,
    );

    await _firestore.updateRoom(roomToSave);
  }

  Future<void> addExpense(ExpenseModel expense) async {
    await _firestore.addExpense(expense);
  }

  Future<void> deleteExpense(String id) async {
    await _firestore.deleteExpense(id);
  }

  // Statistics
  double get totalPotentialIncome => _rooms.fold(0, (sum, r) => sum + r.price);
  double get totalReceivedIncome =>
      _rooms.fold(0.0, (sum, r) => sum + r.paid) +
      _history.fold(0.0, (sum, h) => sum + h.totalPaid);
  double get totalExpenses => _expenses.fold(0, (sum, e) => sum + e.amount);

  double getExpensesByPeriod(String period) {
    final now = DateTime.now();
    DateTime start;

    if (period == 'Mingguan') {
      start = now.subtract(const Duration(days: 7));
    } else if (period == 'Tahunan') {
      start = DateTime(now.year, 1, 1);
    } else {
      // Default Bulanan
      start = DateTime(now.year, now.month, 1);
    }

    return _expenses.where((e) {
      try {
        final date = DateTime.parse(e.date);
        return date.isAfter(start) || date.isAtSameMomentAs(start);
      } catch (_) {
        return false;
      }
    }).fold(0, (sum, e) => sum + e.amount);
  }

  int get occupiedCount => _rooms.where((r) => r.status == 'occupied').length;
  int get emptyCount => _rooms.where((r) => r.status == 'empty').length;
  int get acCount => _rooms.where((r) => r.type == 'ac').length;
  int get nonAcCount => _rooms.where((r) => r.type == 'non-ac').length;
}
