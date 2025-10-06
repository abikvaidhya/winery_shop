import 'package:flutter/material.dart';

class ExpensesHistory extends StatefulWidget {
  const ExpensesHistory({super.key});

  @override
  State<ExpensesHistory> createState() => _ExpensesHistoryState();
}

class _ExpensesHistoryState extends State<ExpensesHistory> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Expenses History'), centerTitle: true),
      body: const Placeholder(),
    );
  }
}
