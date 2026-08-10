class TransactionType {
  static const String due = 'due';        // دين
  static const String payment = 'payment'; // دفعة
  static const String expense = 'expense'; // خرج
}

class Transaction {
  final int? id;
  final int accountId;
  final DateTime date;
  final double amount;
  final String type; // 'due' أو 'payment'
  final String? description;

  Transaction({
    this.id,
    required this.accountId,
    required this.date,
    required this.amount,
    required this.type,
    this.description,
  });

  // Convert Transaction to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'account_id': accountId,
      'date': date.toIso8601String(),
      'amount': amount,
      'type': type,
      'description': description,
    };
  }

  // Create Transaction from Map
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      accountId: map['account_id'] as int,
      date: DateTime.parse(map['date'] as String),
      amount: map['amount'] as double,
      type: map['type'] as String,
      description: map['description'] as String?,
    );
  }

  // Create a copy with modified fields
  Transaction copyWith({
    int? id,
    int? accountId,
    DateTime? date,
    double? amount,
    String? type,
    String? description,
  }) {
    return Transaction(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      description: description ?? this.description,
    );
  }

  @override
  String toString() {
    return 'Transaction{id: $id, accountId: $accountId, date: $date, amount: $amount, type: $type, description: $description}';
  }
}
