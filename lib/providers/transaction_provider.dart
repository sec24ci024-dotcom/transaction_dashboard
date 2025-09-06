import 'package:flutter/material.dart';
import '../models/transaction_item.dart';

class TransactionProvider with ChangeNotifier {
  final List<TransactionItem> _transactions = [
    TransactionItem(
      id: '1',
      name: 'Grocery',
      amount: 50.0,
      date: '2025-09-05',
      status: 'pending',
    ),
    TransactionItem(
      id: '2',
      name: 'Electricity Bill',
      amount: 100.0,
      date: '2025-09-03',
      status: 'completed',
    ),
    TransactionItem(
      id: '3',
      name: 'Internet Bill',
      amount: 60.0,
      date: '2025-09-04',
      status: 'flagged',
    ),
  ];

  List<TransactionItem> get transactions => _transactions;

  /// Add a new transaction
  void addTransaction(TransactionItem transaction) {
    _transactions.add(transaction);
    notifyListeners();
  }

  /// Get transactions filtered by status
  List<TransactionItem> getByStatus(String status) {
    return _transactions.where((tx) => tx.status == status).toList();
  }
}
