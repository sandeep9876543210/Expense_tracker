import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../data/models/transaction_model.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_state.dart';

class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Monthly Summary",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
        actions: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)
                ),
                child: IconButton(
                  icon: const Icon(Icons.calendar_today,color:Colors.deepPurple,size: 25,),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedMonth,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      initialDatePickerMode: DatePickerMode.year,
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedMonth = picked;
                      });
                    }
                  },
                ),
              ),
              SizedBox(width: 15,)
            ],
          )
        ],
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          final filtered = state.transactions.where((tx) =>
          tx.date.month == _selectedMonth.month &&
              tx.date.year == _selectedMonth.year);

          final totalIncome = filtered
              .where((t) => t.type == TransactionType.income)
              .fold(0.0, (p, e) => p + e.amount);

          final totalExpense = filtered
              .where((t) => t.type == TransactionType.expense)
              .fold(0.0, (p, e) => p + e.amount);

          final balance = totalIncome - totalExpense;

          final categoryMap = <String, double>{};
          for (var tx in filtered) {
            if (tx.type == TransactionType.expense) {
              categoryMap[tx.category] =
                  (categoryMap[tx.category] ?? 0) + tx.amount;
            }
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _summaryCard("Income", totalIncome,),
                        _summaryCard("Expense", totalExpense,),
                        _summaryCard("Balance", balance,),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: categoryMap.isEmpty
                      ? const Center(child: Text("No expenses this month"))
                      : PieChart(
                    PieChartData(
                      sections: categoryMap.entries.map((entry) {
                        final color = _getRandomColor(entry.key);
                        return PieChartSectionData(
                          value: entry.value,
                          title:
                          "${entry.key}\n${entry.value.toStringAsFixed(0)}",
                          color: color,
                          radius: 80,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                Text(
                  "Summary for ${DateFormat('MMMM yyyy').format(_selectedMonth)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _summaryCard(String title, double value) {
    return Container(
      decoration: BoxDecoration(
        color: title == 'Income'?Colors.green:title == 'Expense'?Colors.red:Colors.blue,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 5,
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold,color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              '₹ ${value.toStringAsFixed(2)}',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,fontSize: 16
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRandomColor(String input) {
    final hash = input.hashCode;
    final r = (hash & 0xFF0000) >> 16;
    final g = (hash & 0x00FF00) >> 8;
    final b = (hash & 0x0000FF);
    return Color.fromRGBO(r, g, b, 1);
  }
}
