import 'package:flutter/material.dart';
import '../models/transaction_item.dart';

class TransactionCard extends StatelessWidget {
  final TransactionItem transaction;
  final VoidCallback? onDelete;

  const TransactionCard({Key? key, required this.transaction, this.onDelete})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: ListTile(
        title: Text(transaction.title),
        subtitle: Text(
            'Amount: \$${transaction.amount.toStringAsFixed(2)}\nDate: ${transaction.date.day}/${transaction.date.month}/${transaction.date.year}'),
        trailing: IconButton(
          icon: Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
