import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../data/models/transaction_model.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_event.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = "General";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text(
          _selectedType == TransactionType.income
              ? "Add Income"
              : "Add Expense",
          style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Amount",
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter amount";
                  }
                  if (double.tryParse(value) == null) {
                    return "Enter valid number";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: "Category",
                ),
                items: ["General", "Food", "Shopping", "Salary", "Bills"]
                    .map((cat) => DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                ))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedCategory = val ?? "General";
                  });
                },
              ),
              const SizedBox(height: 16),


              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: "Description",
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Date: ${DateFormat('dd MMM yyyy').format(_selectedDate)}",
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          _selectedDate = picked;
                        });
                      }
                    },
                  )
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: RadioListTile<TransactionType>(
                      value: TransactionType.income,
                      groupValue: _selectedType,
                      title: const Text("Income"),
                      onChanged: (val) {
                        setState(() => _selectedType = val!);
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<TransactionType>(
                      value: TransactionType.expense,
                      groupValue: _selectedType,
                      title: const Text("Expense"),
                      onChanged: (val) {
                        setState(() => _selectedType = val!);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final tx = TransactionModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: _titleController.text.isEmpty
                          ? _selectedCategory
                          : _titleController.text,
                      category: _selectedCategory,
                      amount: double.parse(_amountController.text),
                      date: _selectedDate,
                      type: _selectedType,
                    );

                    context
                        .read<TransactionBloc>()
                        .add(AddTransaction(tx));

                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("Save Transaction"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
