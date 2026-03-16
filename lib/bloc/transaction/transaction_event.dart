import 'package:equatable/equatable.dart';
import '../../data/models/transaction_model.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class TransactionLoadAll extends TransactionEvent {}

class TransactionLoadRecent extends TransactionEvent {}

class TransactionAdd extends TransactionEvent {
  final TransactionModel transaction;

  const TransactionAdd(this.transaction);

  @override
  List<Object> get props => [transaction];
}

class TransactionDelete extends TransactionEvent {
  final String id;

  const TransactionDelete(this.id);

  @override
  List<Object> get props => [id];
}

class TransactionLoadTotals extends TransactionEvent {}

