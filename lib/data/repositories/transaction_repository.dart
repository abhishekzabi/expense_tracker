import '../../core/api/api_service.dart';
import '../datasources/transaction_local_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final TransactionLocalDataSource localDataSource;
  final ApiService apiService;

  TransactionRepository({
    required this.localDataSource,
    required this.apiService,
  });

  Future<List<TransactionModel>> getAllTransactions() async {
    return await localDataSource.getAllTransactions();
  }

  Future<List<TransactionModel>> getRecentTransactions() async {
    return await localDataSource.getRecentTransactions();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    // Insert locally with is_synced = false
    await localDataSource.insertTransaction(
      transaction.copyWith(isSynced: false),
    );
  }

  Future<void> deleteTransaction(String id) async {
    // Soft delete locally
    await localDataSource.deleteTransaction(id);
  }

  Future<void> syncTransactions() async {
    // Get unsynced transactions
    final unsynced = await localDataSource.getUnsyncedTransactions();
    if (unsynced.isEmpty) return;

    // Upload to API
    final syncedIds = await apiService.addTransactions(unsynced);
    
    // Mark as synced
    await localDataSource.markAsSynced(syncedIds);
  }

  Future<void> syncDeletedTransactions() async {
    // Get deleted transactions
    final deleted = await localDataSource.getDeletedTransactions();
    if (deleted.isEmpty) return;

    // Delete from API
    final deletedIds = await apiService.deleteTransactions(
      deleted.map((t) => t.id).toList(),
    );

    // Permanently delete from local DB
    await localDataSource.permanentlyDeleteTransactions(deletedIds);
  }

  Future<double> getTotalExpense() async {
    return await localDataSource.getTotalExpense();
  }

  Future<double> getTotalIncome() async {
    return await localDataSource.getTotalIncome();
  }

  Future<double> getMonthlyExpense() async {
    return await localDataSource.getMonthlyExpense();
  }

  Future<void> fetchTransactionsFromApi() async {
    // Fetch from API and merge with local
    final apiTransactions = await apiService.getTransactions();
    
    for (final transaction in apiTransactions) {
      // Check if exists locally
      final localTransactions = await localDataSource.getAllTransactions();
      final exists = localTransactions.any((t) => t.id == transaction.id);
      
      if (!exists) {
        // New transaction from API
        await localDataSource.insertTransaction(
          transaction.copyWith(isSynced: true),
        );
      }
    }
  }
}

