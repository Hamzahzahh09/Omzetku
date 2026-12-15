/// One recorded revenue (omzet) entry. Amounts are integer rupiah.
class RevenueTransaction {
  const RevenueTransaction({
    required this.id,
    required this.date,
    required this.amount,
    this.note,
  });

  /// Smallest accepted amount: Rp1.
  static const int minAmount = 1;

  /// Largest accepted amount: Rp999.999.999.999 (decision 8 of stage 0).
  static const int maxAmount = 999999999999;

  /// Whether [amount] is inside the accepted range.
  static bool isValidAmount(int amount) =>
      amount >= minAmount && amount <= maxAmount;

  final int id;

  /// Calendar date of the revenue, without time of day.
  final DateTime date;

  final int amount;

  /// Optional short note. Null when empty.
  final String? note;

  RevenueTransaction copyWith({
    DateTime? date,
    int? amount,
    String? Function()? note,
  }) {
    return RevenueTransaction(
      id: id,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      note: note != null ? note() : this.note,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RevenueTransaction &&
      other.id == id &&
      other.date == date &&
      other.amount == amount &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, date, amount, note);

  @override
  String toString() => 'RevenueTransaction($id, $date, $amount, $note)';
}
