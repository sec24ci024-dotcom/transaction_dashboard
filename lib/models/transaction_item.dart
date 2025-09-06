class TransactionItem {
  String title;
  double amount;
  DateTime date;
  String column;

  TransactionItem(
      {required this.title,
      required this.amount,
      required this.date,
      required this.column});

  Map<String, dynamic> toJson() => {
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'column': column,
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      title: json['title'],
      amount: json['amount'].toDouble(),
      date: DateTime.parse(json['date']),
      column: json['column'],
    );
  }
}
