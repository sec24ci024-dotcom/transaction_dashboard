import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'widgets/kanban_column.dart';
import 'models/transaction_item.dart';

void main() {
  runApp(TransactionDashboardApp());
}

class TransactionDashboardApp extends StatefulWidget {
  @override
  _TransactionDashboardAppState createState() =>
      _TransactionDashboardAppState();
}

class _TransactionDashboardAppState extends State<TransactionDashboardApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Transaction Dashboard',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.deepPurple,
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        cardTheme: CardThemeData(
          color: Colors.grey[900],
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      themeMode: _themeMode,
      home: TransactionDashboardPage(
        onThemeToggle: toggleTheme,
      ),
    );
  }
}

class TransactionDashboardPage extends StatefulWidget {
  final VoidCallback onThemeToggle;

  const TransactionDashboardPage({Key? key, required this.onThemeToggle})
      : super(key: key);

  @override
  State<TransactionDashboardPage> createState() =>
      _TransactionDashboardPageState();
}

class _TransactionDashboardPageState extends State<TransactionDashboardPage> {
  List<TransactionItem> allTransactions = [];
  List<TransactionItem> pendingList = [];
  List<TransactionItem> completedList = [];
  List<TransactionItem> flaggedList = [];

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedData = prefs.getString('transactions');
    List<TransactionItem> transactions;

    if (savedData != null) {
      List jsonData = json.decode(savedData);
      transactions =
          jsonData.map((tx) => TransactionItem.fromJson(tx)).toList();
    } else {
      String data = await rootBundle.loadString('assets/transactions.json');
      List jsonData = json.decode(data);
      transactions =
          jsonData.map((tx) => TransactionItem.fromJson(tx)).toList();
    }

    setState(() {
      allTransactions = transactions;
      _splitColumns();
    });
  }

  void _splitColumns() {
    pendingList =
        allTransactions.where((tx) => tx.column == 'Pending').toList();
    completedList =
        allTransactions.where((tx) => tx.column == 'Completed').toList();
    flaggedList =
        allTransactions.where((tx) => tx.column == 'Flagged').toList();
  }

  void saveTransactions() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(
        'transactions',
        jsonEncode(allTransactions.map((tx) => tx.toJson()).toList()));
  }

  void _addTransaction() {
    final _formKey = GlobalKey<FormState>();
    String title = '';
    double amount = 0;
    DateTime selectedDate = DateTime.now();
    String selectedColumn = 'Pending';
    List<String> columns = ['Pending', 'Completed', 'Flagged'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.deepPurple[50],
        title:
            Text('Add Transaction', style: TextStyle(color: Colors.deepPurple)),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  decoration: InputDecoration(labelText: 'Title'),
                  validator: (value) => value!.isEmpty ? 'Enter title' : null,
                  onSaved: (value) => title = value!,
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Amount'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value!.isEmpty ? 'Enter amount' : null,
                  onSaved: (value) => amount = double.parse(value!),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                        'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                    Spacer(),
                    TextButton(
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100));
                          if (picked != null) {
                            setState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        child: Text('Select Date'))
                  ],
                ),
                DropdownButtonFormField(
                  value: selectedColumn,
                  items: columns
                      .map((col) => DropdownMenuItem(
                            value: col,
                            child: Text(col),
                          ))
                      .toList(),
                  onChanged: (value) {
                    selectedColumn = value!;
                  },
                  decoration: InputDecoration(labelText: 'Column'),
                )
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  Text('Cancel', style: TextStyle(color: Colors.deepPurple))),
          ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  TransactionItem newTx = TransactionItem(
                      title: title,
                      amount: amount,
                      date: selectedDate,
                      column: selectedColumn);
                  setState(() {
                    allTransactions.add(newTx);
                    _splitColumns();
                    saveTransactions();
                  });
                  Navigator.pop(context);
                }
              },
              child: Text('Add'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple))
        ],
      ),
    );
  }

  void _moveTransaction(TransactionItem tx, List<TransactionItem> fromList,
      List<TransactionItem> toList) {
    setState(() {
      if (fromList.contains(tx)) fromList.remove(tx);
      tx.column = toList == pendingList
          ? 'Pending'
          : toList == completedList
              ? 'Completed'
              : 'Flagged';
      toList.add(tx);
      saveTransactions();
    });
  }

  List<TransactionItem> _filter(List<TransactionItem> list) {
    if (searchQuery.isEmpty) return list;
    return list
        .where((tx) =>
            tx.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Transaction Dashboard'),
        actions: [
          IconButton(
              onPressed: widget.onThemeToggle, icon: Icon(Icons.brightness_6))
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(50),
          child: Padding(
            padding: EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                  hintText: 'Search transactions',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10))),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildColumn('Pending', Colors.blue, pendingList),
            _buildColumn('Completed', Colors.green, completedList),
            _buildColumn('Flagged', Colors.orange, flaggedList),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTransaction,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildColumn(
      String title, Color color, List<TransactionItem> transactionList) {
    return Container(
      width: 320,
      child: KanbanColumn(
        title: title,
        color: color,
        transactions: _filter(transactionList),
        onAccept: (TransactionItem tx, [bool delete = false]) {
          setState(() {
            if (delete) {
              allTransactions.remove(tx);
              _splitColumns();
              saveTransactions();
              return;
            }

            if (title == 'Pending') {
              _moveTransaction(
                  tx,
                  tx.column == 'Completed' ? completedList : flaggedList,
                  pendingList);
            } else if (title == 'Completed') {
              _moveTransaction(
                  tx,
                  tx.column == 'Pending' ? pendingList : flaggedList,
                  completedList);
            } else {
              _moveTransaction(
                  tx,
                  tx.column == 'Pending' ? pendingList : completedList,
                  flaggedList);
            }
          });
        },
      ),
    );
  }
}
