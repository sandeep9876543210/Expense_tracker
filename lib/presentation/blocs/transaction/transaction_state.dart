import '../../../data/models/transaction_model.dart';
import 'package:equatable/equatable.dart';

class TransactionState extends Equatable {
  final List<TransactionModel> allTransactions;
  final List<TransactionModel> transactions;
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final int selectedMonth;
  final int selectedYear;

   TransactionState({
    this.allTransactions = const [],
    this.transactions = const [],
    this.totalIncome = 0.0,
    this.totalExpense = 0.0,
    this.balance = 0.0,
    int? selectedMonth,
    int? selectedYear,
  })  : selectedMonth = selectedMonth ?? DateTime.now().month,
        selectedYear = selectedYear ?? DateTime.now().year;

  TransactionState copyWith({
    List<TransactionModel>? allTransactions,
    List<TransactionModel>? transactions,
    double? totalIncome,
    double? totalExpense,
    double? balance,
    int? selectedMonth,
    int? selectedYear,
  }) {
    return TransactionState(
      allTransactions: allTransactions ?? this.allTransactions,
      transactions: transactions ?? this.transactions,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      balance: balance ?? this.balance,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
    );
  }

  @override
  List<Object?> get props =>
      [allTransactions, transactions, totalIncome, totalExpense, balance, selectedMonth, selectedYear];
}
