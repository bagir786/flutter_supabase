class Transaction {
  final int? id;
  final String name;
  final int amount;
  final DateTime date;
  final String category;

  Transaction({
    this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.category,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      name: json['name'] ?? '',
      amount: json['amount'] ?? 0,
      date: DateTime.parse(json['date']),
      category: json['category'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'amount': amount,
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD
      'category': category,
    };
  }
}
