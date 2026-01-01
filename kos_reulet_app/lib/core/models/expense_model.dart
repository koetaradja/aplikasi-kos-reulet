class ExpenseModel {
  final int id;
  final String title;
  final double amount;
  final String date;
  final String category;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date,
      'category': category,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] ?? 0,
      title: map['title'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      date: map['date'] ?? '',
      category: map['category'] ?? '',
    );
  }

  static List<ExpenseModel> dummyData = [
    ExpenseModel(
      id: 1,
      title: 'Maintenance Air',
      amount: 350000,
      date: '2024-06-05',
      category: 'Perbaikan',
    ),
    ExpenseModel(
      id: 2,
      title: 'Token Listrik Utama',
      amount: 500000,
      date: '2024-06-10',
      category: 'Listrik',
    ),
  ];
}
