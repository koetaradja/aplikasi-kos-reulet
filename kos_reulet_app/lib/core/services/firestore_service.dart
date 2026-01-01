import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';
import '../models/expense_model.dart';
import '../models/history_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of Rooms
  Stream<List<RoomModel>> getRooms() {
    return _db.collection('rooms').orderBy('id').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => RoomModel.fromMap(doc.data())).toList();
    });
  }

  // Stream of Expenses
  Stream<List<ExpenseModel>> getExpenses() {
    return _db
        .collection('expenses')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ExpenseModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Update Room
  Future<void> updateRoom(RoomModel room) async {
    // We use 'id' as the document ID for simplicity in this port
    await _db.collection('rooms').doc(room.id.toString()).set(room.toMap());
  }

  // Add Expense
  Future<void> addExpense(ExpenseModel expense) async {
    await _db
        .collection('expenses')
        .doc(expense.id.toString())
        .set(expense.toMap());
  }

  // Delete Expense
  Future<void> deleteExpense(String id) async {
    await _db.collection('expenses').doc(id).delete();
  }

  // Delete History
  Future<void> deleteHistory(String id) async {
    await _db.collection('history').doc(id).delete();
  }

  // Stream of History
  Stream<List<HistoryModel>> getHistory() {
    return _db
        .collection('history')
        .orderBy('endDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => HistoryModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Add History
  Future<void> addHistory(HistoryModel history) async {
    await _db.collection('history').doc(history.id).set(history.toMap());
  }

  // Seed Data (One-time use)
  Future<void> seedInitialData() async {
    final roomsRef = _db.collection('rooms');
    final snapshot = await roomsRef.limit(1).get();

    // Only seed if empty
    if (snapshot.docs.isEmpty) {
      final initialRooms = RoomModel.generateDummyData();
      final batch = _db.batch();

      for (var room in initialRooms) {
        final docRef = roomsRef.doc(room.id.toString());
        batch.set(docRef, room.toMap());
      }

      await batch.commit();
    }
  }
}
