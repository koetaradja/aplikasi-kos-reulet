import 'room_model.dart';

class HistoryModel {
  final String id;
  final int roomId;
  final String roomNumber;
  final String tenantName;
  final String phone;
  final String startDate;
  final String endDate;
  final double totalPaid;
  final List<PaymentProof> proofs;
  final String emergencyContact;
  final String emergencyContactPhone;
  final String tenantType;
  final String tenantDetail;

  HistoryModel({
    required this.id,
    required this.roomId,
    required this.roomNumber,
    required this.tenantName,
    required this.phone,
    required this.startDate,
    required this.endDate,
    required this.totalPaid,
    this.proofs = const [],
    this.emergencyContact = '',
    this.emergencyContactPhone = '',
    this.tenantType = '',
    this.tenantDetail = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomId': roomId,
      'roomNumber': roomNumber,
      'tenantName': tenantName,
      'phone': phone,
      'startDate': startDate,
      'endDate': endDate,
      'totalPaid': totalPaid,
      'proofs': proofs.map((p) => p.toMap()).toList(),
      'emergencyContact': emergencyContact,
      'emergencyContactPhone': emergencyContactPhone,
      'tenantType': tenantType,
      'tenantDetail': tenantDetail,
    };
  }

  factory HistoryModel.fromMap(Map<String, dynamic> map) {
    return HistoryModel(
      id: map['id'] ?? '',
      roomId: map['roomId'] ?? 0,
      roomNumber: map['roomNumber'] ?? '',
      tenantName: map['tenantName'] ?? '',
      phone: map['phone'] ?? '',
      startDate: map['startDate'] ?? '',
      endDate: map['endDate'] ?? '',
      totalPaid: (map['totalPaid'] ?? 0).toDouble(),
      proofs: List<PaymentProof>.from(
        (map['proofs'] ?? []).map((x) => PaymentProof.fromMap(x)),
      ),
      emergencyContact: map['emergencyContact'] ?? '',
      emergencyContactPhone: map['emergencyContactPhone'] ?? '',
      tenantType: map['tenantType'] ?? '',
      tenantDetail: map['tenantDetail'] ?? '',
    );
  }
}
