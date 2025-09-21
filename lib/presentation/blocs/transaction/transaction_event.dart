import 'package:equatable/equatable.dart';
import '../../../data/models/transaction_model.dart';

abstract class TransactionEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddTransaction extends TransactionEvent {
  final TransactionModel transaction;
  AddTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class LoadTransactions extends TransactionEvent {}

class FilterTransactions extends TransactionEvent {
  final int month;
  final int year;
  FilterTransactions({required this.month, required this.year});

  @override
  List<Object?> get props => [month, year];
}

class DeleteTransaction extends TransactionEvent {
  final String id;
  DeleteTransaction(this.id);
}

class UpdateTransaction extends TransactionEvent {
  final TransactionModel transaction;
  UpdateTransaction(this.transaction);
}
