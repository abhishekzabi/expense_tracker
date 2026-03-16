import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/transaction_repository.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionRepository repository;

  TransactionBloc({required this.repository}) : super(TransactionInitial()) {
    on<TransactionLoadAll>(_onLoadAll);
    on<TransactionLoadRecent>(_onLoadRecent);
    on<TransactionAdd>(_onAdd);
    on<TransactionDelete>(_onDelete);
    on<TransactionLoadTotals>(_onLoadTotals);
  }

  Future<void> _onLoadAll(
      TransactionLoadAll event, Emitter<TransactionState> emit) async {
    emit(TransactionLoading());
    try {
      final transactions = await repository.getAllTransactions();
      final totalExpense = await repository.getTotalExpense();
      final totalIncome = await repository.getTotalIncome();
      final monthlyExpense = await repository.getMonthlyExpense();
      emit(TransactionLoaded(
        transactions: transactions,
        totalExpense: totalExpense,
        totalIncome: totalIncome,
        monthlyExpense: monthlyExpense,
      ));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onLoadRecent(
      TransactionLoadRecent event, Emitter<TransactionState> emit) async {
    emit(TransactionLoading());
    try {
      final transactions = await repository.getRecentTransactions();
      final totalExpense = await repository.getTotalExpense();
      final totalIncome = await repository.getTotalIncome();
      final monthlyExpense = await repository.getMonthlyExpense();
      emit(TransactionLoaded(
        transactions: transactions,
        totalExpense: totalExpense,
        totalIncome: totalIncome,
        monthlyExpense: monthlyExpense,
      ));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onAdd(
      TransactionAdd event, Emitter<TransactionState> emit) async {
    try {
      await repository.addTransaction(event.transaction);
      // Reload to get updated list
      final transactions = await repository.getRecentTransactions();
      final totalExpense = await repository.getTotalExpense();
      final totalIncome = await repository.getTotalIncome();
      final monthlyExpense = await repository.getMonthlyExpense();
      emit(TransactionLoaded(
        transactions: transactions,
        totalExpense: totalExpense,
        totalIncome: totalIncome,
        monthlyExpense: monthlyExpense,
      ));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onDelete(
      TransactionDelete event, Emitter<TransactionState> emit) async {
    try {
      await repository.deleteTransaction(event.id);
      // Reload to get updated list (deleted items filtered out)
      final transactions = await repository.getRecentTransactions();
      final totalExpense = await repository.getTotalExpense();
      final totalIncome = await repository.getTotalIncome();
      final monthlyExpense = await repository.getMonthlyExpense();
      emit(TransactionLoaded(
        transactions: transactions,
        totalExpense: totalExpense,
        totalIncome: totalIncome,
        monthlyExpense: monthlyExpense,
      ));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onLoadTotals(
      TransactionLoadTotals event, Emitter<TransactionState> emit) async {
    try {
      final totalExpense = await repository.getTotalExpense();
      final totalIncome = await repository.getTotalIncome();
      final monthlyExpense = await repository.getMonthlyExpense();
      if (state is TransactionLoaded) {
        final currentState = state as TransactionLoaded;
        emit(TransactionLoaded(
          transactions: currentState.transactions,
          totalExpense: totalExpense,
          totalIncome: totalIncome,
          monthlyExpense: monthlyExpense,
        ));
      }
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }
}

