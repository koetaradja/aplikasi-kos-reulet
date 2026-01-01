class PaymentProof {
  final String id;
  final String name;
  final String date;
  final String url; // In real app, this would be a URL or local path

  PaymentProof({
    required this.id,
    required this.name,
    required this.date,
    required this.url,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'date': date, 'url': url};
  }

  factory PaymentProof.fromMap(Map<String, dynamic> map) {
    return PaymentProof(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      date: map['date'] ?? '',
      url: map['url'] ?? '',
    );
  }
}

class RoomModel {
  final int id;
  final String number;
  final int floor; // 1 or 2
  final String type; // 'ac' or 'non-ac'
  final double price;
  final String? roomImage;

  // Tenant Info
  String status; // 'occupied', 'empty'
  String tenant;
  String phone;
  String emergencyContact; // Ayah/Ibu etc
  String emergencyContactPhone; // 08xxx
  double paid;
  String startDate;
  String paidUntil;
  String leaseEndDate;
  String tenantType; // 'mahasiswa', 'karyawan'
  String tenantDetail;
  List<PaymentProof> paymentProofs;

  RoomModel({
    required this.id,
    required this.number,
    required this.floor,
    required this.type,
    required this.price,
    this.roomImage,
    this.status = 'empty',
    this.tenant = '',
    this.phone = '',
    this.emergencyContact = '',
    this.emergencyContactPhone = '',
    this.paid = 0,
    this.startDate = '',
    this.paidUntil = '',
    this.leaseEndDate = '',
    this.tenantType = '',
    this.tenantDetail = '',
    this.paymentProofs = const [],
  });

  // Calculate Months Late logic from React:
  // Math.ceil(Math.abs(now - paidUntil) / (30 days))
  int get calculatedMonthsLate {
    if (startDate.isEmpty) return 0;
    try {
      final start = DateTime.parse(startDate);
      final paidUntilDt =
          paidUntil.isNotEmpty ? DateTime.parse(paidUntil) : start;
      final now = DateTime.now();

      if (paidUntilDt.isAfter(now)) return 0;

      final diff = now.difference(paidUntilDt).abs();
      return (diff.inDays / 30).ceil();
    } catch (e) {
      return 0;
    }
  }

  bool get isFullyPaid => paid >= price;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'floor': floor,
      'type': type,
      'price': price,
      'roomImage': roomImage,
      'status': status,
      'tenant': tenant,
      'phone': phone,
      'emergencyContact': emergencyContact,
      'emergencyContactPhone': emergencyContactPhone,
      'paid': paid,
      'startDate': startDate,
      'paidUntil': paidUntil,
      'leaseEndDate': leaseEndDate,
      'tenantType': tenantType,
      'tenantDetail': tenantDetail,
      'paymentProofs': paymentProofs.map((p) => p.toMap()).toList(),
    };
  }

  factory RoomModel.fromMap(Map<String, dynamic> map) {
    return RoomModel(
      id: map['id'] ?? 0,
      number: map['number'] ?? '',
      floor: map['floor'] ?? 1,
      type: map['type'] ?? 'non-ac',
      price: (map['price'] ?? 0).toDouble(),
      roomImage: map['roomImage'],
      status: map['status'] ?? 'empty',
      tenant: map['tenant'] ?? '',
      phone: map['phone'] ?? '',
      emergencyContact: map['emergencyContact'] ?? '',
      emergencyContactPhone: map['emergencyContactPhone'] ?? '',
      paid: (map['paid'] ?? 0).toDouble(),
      startDate: map['startDate'] ?? '',
      paidUntil: map['paidUntil'] ?? '',
      leaseEndDate: map['leaseEndDate'] ?? '',
      tenantType: map['tenantType'] ?? '',
      tenantDetail: map['tenantDetail'] ?? '',
      paymentProofs: List<PaymentProof>.from(
        (map['paymentProofs'] ?? []).map((x) => PaymentProof.fromMap(x)),
      ),
    );
  }

  // Initial Data Generation (Jiplak logic)
  static List<RoomModel> generateDummyData() {
    return List.generate(20, (index) {
      final num = index + 1;
      if (num == 10) return null; // Skip 10 as per example

      final floor = num <= 9 ? 1 : 2;
      final isAc = [2, 4, 6, 12, 15, 18].contains(num);
      final price = isAc ? 10000000.0 : 8000000.0;

      // Simulate occupied
      bool isOccupied = [1, 2, 4, 6, 8, 11, 13, 15, 17, 19].contains(num);

      if (isOccupied) {
        final endDate = num % 3 == 0
            ? '2024-12-31'
            : (num % 2 == 0 ? '2024-06-30' : '2024-03-31');

        return RoomModel(
          id: num,
          number: num.toString(),
          floor: floor,
          type: isAc ? 'ac' : 'non-ac',
          price: price,
          status: 'occupied',
          tenant: 'Penyewa Unit $num',
          phone: '0812345678$num',
          emergencyContact: 'Ayah',
          emergencyContactPhone: '0811998877$num',
          paid: num % 3 == 0
              ? price
              : (num % 2 == 0 ? price / 2 : price - 500000),
          startDate: '2024-01-01',
          paidUntil: endDate,
          leaseEndDate: endDate,
          tenantType: num % 2 != 0 ? 'mahasiswa' : 'karyawan',
          tenantDetail:
              num % 2 != 0 ? 'Informatika 2022' : 'PT. Teknologi Maju',
        );
      } else {
        return RoomModel(
          id: num,
          number: num.toString(),
          floor: floor,
          type: isAc ? 'ac' : 'non-ac',
          price: price,
          status: 'empty',
        );
      }
    }).whereType<RoomModel>().toList();
  }
}
