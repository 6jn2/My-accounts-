class Account {
  final int? id;
  final String name;
  final DateTime createdAt;

  Account({
    this.id,
    required this.name,
    required this.createdAt,
  });

  // Convert Account to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Create Account from Map
  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as int?,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Create a copy with modified fields
  Account copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Account{id: $id, name: $name, createdAt: $createdAt}';
  }
}
