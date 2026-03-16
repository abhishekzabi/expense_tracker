import 'package:equatable/equatable.dart';
import '../../data/models/transaction_model.dart';

abstract class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<TransactionModel> transactions;
  final double totalExpense;
  final double totalIncome;
  final double monthlyExpense;

  const TransactionLoaded({
    required this.transactions,
    this.totalExpense = 0.0,
    this.totalIncome = 0.0,
    this.monthlyExpense = 0.0,
  });

  @override
  List<Object> get props => [transactions, totalExpense, totalIncome, monthlyExpense];
}

class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);

  @override
  List<Object> get props => [message];
}

