class Expense {
  final int id;
  final String title;
  final String note;
  final int amount;
  final double latitude;
  final double longitude;
  final bool isSimulated;

  Expense({
    required this.id,
    required this.title,
    this.note = '',
    required this.amount,
    required this.latitude,
    required this.longitude,
    this.isSimulated = false,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    final int parsedId = json['id'] ?? 1;
    final bool hasAmount = json.containsKey('amount') && json['amount'] != null;
    final int parsedAmount = hasAmount ? (json['amount'] as num).toInt() : parsedId * 10000;

    return Expense(
      id: parsedId,
      title: json['title'] ?? 'Tanpa Nama',
      note: json['note'] ?? json['body'] ?? '',
      amount: parsedAmount,
      latitude: (json['latitude'] as num?)?.toDouble() ?? -6.2269,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 107.0012,
      isSimulated: json['isSimulated'] ?? !hasAmount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'amount': amount,
      'latitude': latitude,
      'longitude': longitude,
      'isSimulated': isSimulated,
    };
  }
}