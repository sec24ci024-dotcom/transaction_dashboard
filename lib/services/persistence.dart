import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/transaction_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Persistence {
  static const key = 'transactions';

  static Future<List<TransactionItem>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);
    if (data != null) {
      final List<dynamic> jsonData = jsonDecode(data);
      return jsonData.map((e) => TransactionItem.fromJson(e)).toList();
    } else {
      final jsonString = await rootBundle.loadString('assets/transactions.json');
      final List<dynamic> jsonData = jsonDecode(jsonString);
      return jsonData.map((e) => TransactionItem.fromJson(e)).toList();
    }
  }

  static Future<void> saveTransactions(List<TransactionItem> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(transactions.map((t) => t.toJson()).toList());
    await prefs.setString(key, jsonString);
  }
}
