class Expense {
  final DateTime date;
  final DateTime time;
  final String title;
  final double amount;
  final String notes;

  Expense({
    required this.date,
    required this.time,
    required this.title,
    required this.amount,
    required this.notes,
  });

  DateTime get dateOnly => DateTime(date.year, date.month, date.day);
}
