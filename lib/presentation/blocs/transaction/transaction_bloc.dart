import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/transaction_model.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  TransactionBloc() : super( TransactionState()) {
    on<AddTransaction>(_onAddTransaction);
    on<LoadTransactions>(_onLoadTransactions);
    on<FilterTransactions>(_onFilterTransactions);
  }

  void _onAddTransaction(AddTransaction event, Emitter<TransactionState> emit) {
    final updatedAll = List<TransactionModel>.from(state.allTransactions)
      ..add(event.transaction);

    emit(_recalculate(updatedAll));
  }

  void _onLoadTransactions(
      LoadTransactions event, Emitter<TransactionState> emit) {
    emit(_recalculate(state.allTransactions));
  }

  void _onFilterTransactions(FilterTransactions event, Emitter<TransactionState> emit) {
    final filtered = state.transactions.where((t) =>
    t.date.month == event.month && t.date.year == event.year).toList();

    final income = filtered
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);

    final expense = filtered
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    emit(state.copyWith(
      transactions: filtered,
      totalIncome: income,
      totalExpense: expense,
      balance: income - expense,
      selectedMonth: event.month,
      selectedYear: event.year,
    ));
  }

  TransactionState _recalculate(List<TransactionModel> all,
      [List<TransactionModel>? current]) {
    final working = current ?? all;

    final income = working
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);

    final expense = working
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    return TransactionState(
      allTransactions: all,
      transactions: working,
      totalIncome: income,
      totalExpense: expense,
      balance: income - expense,
    );
  }
}


