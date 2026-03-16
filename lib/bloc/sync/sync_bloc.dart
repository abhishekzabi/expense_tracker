import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final CategoryRepository categoryRepository;
  final TransactionRepository transactionRepository;

  SyncBloc({
    required this.categoryRepository,
    required this.transactionRepository,
  }) : super(SyncInitial()) {
    on<SyncStart>(_onSyncStart);
  }

  Future<void> _onSyncStart(
      SyncStart event, Emitter<SyncState> emit) async {
    emit(const SyncInProgress('Starting sync...'));

    try {
      // First handle deletions - remove from server
      emit(const SyncInProgress('Syncing deletions...'));

      // Delete transactions first, then categories
      await transactionRepository.syncDeletedTransactions();
      await categoryRepository.syncDeletedCategories();

      // Now upload new data to server
      emit(const SyncInProgress('Syncing categories...'));
      await categoryRepository.syncCategories();

      emit(const SyncInProgress('Syncing transactions...'));
      await transactionRepository.syncTransactions();

      emit(const SyncSuccess('Sync completed successfully!'));
    } catch (e) {
      emit(SyncError('Sync failed: ${e.toString()}'));
    }
  }
}

