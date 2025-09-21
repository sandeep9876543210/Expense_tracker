import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../data/models/transaction_model.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_event.dart';
import '../blocs/transaction/transaction_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Expense Tracker",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
        centerTitle: true,
        actions: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20)
                ),
                child: IconButton(
                  icon: const Icon(Icons.bar_chart,color:Colors.deepPurple,size: 25,),
                  onPressed: () => Navigator.pushNamed(context, "/summary"),
                ),
              ),
              SizedBox(width: 15,)
            ],
          ),
        ],
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state.transactions.isEmpty) {
            return const Center(
              child: Text("No transactions yet"),
            );
          }

          final grouped = <String, List<TransactionModel>>{};
          for (var tx in state.transactions) {
            final dateKey = DateFormat('yyyy-MM-dd').format(tx.date);
            grouped.putIfAbsent(dateKey, () => []).add(tx);
          }

          return Column(
            children: [
              SizedBox(height: 15,),
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryCard("Income", state.totalIncome),
                    _summaryCard("Expense", state.totalExpense),
                    _summaryCard("Balance", state.balance),
                  ],
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      DateFormat('MMM yyyy').format(DateTime(state.selectedYear, state.selectedMonth)),
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime(state.selectedYear, state.selectedMonth),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        context.read<TransactionBloc>().add(
                          FilterTransactions(
                            month: picked.month,
                            year: picked.year,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),

              Expanded(
                child: ListView(
                  children: grouped.entries.map((entry) {
                    final date = entry.key;
                    final txs = entry.value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          color: Colors.grey.shade200,
                          width: double.infinity,
                          child: Text(
                            DateFormat('dd MMM yyyy').format(DateTime.parse(date)),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        ...txs.map((tx) => ListTile(
                          leading: CircleAvatar(
                            backgroundColor: tx.type == TransactionType.income
                                ? Colors.green
                                : Colors.red,
                            child: Icon(
                              CategoryIcons.getIcon(tx.category),
                              color: Colors.white,
                            ),
                          ),
                          title: Text(tx.title),
                          subtitle: Text(
                              "${tx.category} • ${DateFormat('hh:mm a').format(tx.date)}"),
                          trailing: Text(
                            (tx.type == TransactionType.income ? "+" : "-") +
                                tx.amount.toStringAsFixed(2),
                            style: TextStyle(
                              color: tx.type == TransactionType.income
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, "/addTransaction");
        },
        child: const Icon(Icons.add),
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
}

class CategoryIcons {
  static const Map<String, IconData> icons = {
    "Food": Icons.restaurant,
    "Shopping": Icons.shopping_cart,
    "Salary": Icons.work,
    "Bills": Icons.receipt,
    "Travel": Icons.directions_car,
    "General": Icons.category,
  };

  static IconData getIcon(String category) {
    return icons[category] ?? Icons.category;
  }
}
