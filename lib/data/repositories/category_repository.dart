import '../../core/api/api_service.dart';
import '../datasources/category_local_datasource.dart';
import '../models/category_model.dart';

// Repository handles both local and remote data operations
// Implements offline-first approach - save locally, sync later
class CategoryRepository {
  final CategoryLocalDataSource localDataSource;
  final ApiService apiService;

  CategoryRepository({
    required this.localDataSource,
    required this.apiService,
  });

  Future<List<CategoryModel>> getAllCategories() async {
    return await localDataSource.getAllCategories();
  }

  Future<void> addCategory(CategoryModel category) async {
    // Save to local DB first (works offline)
    // Mark as not synced so we can upload it later
    await localDataSource.insertCategory(
      category.copyWith(isSynced: false),
    );
  }

  Future<void> deleteCategory(String id) async {
    // Soft delete - mark as deleted but don't remove from DB yet
    // Will be permanently deleted after syncing with server
    await localDataSource.deleteCategory(id);
  }

  Future<void> syncCategories() async {
    // Upload categories that haven't been synced yet
    final unsynced = await localDataSource.getUnsyncedCategories();
    if (unsynced.isEmpty) return;

    final syncedIds = await apiService.addCategories(unsynced);
    
    // Mark uploaded categories as synced
    await localDataSource.markAsSynced(syncedIds);
  }

  Future<void> syncDeletedCategories() async {
    // Delete categories from server that were marked deleted locally
    final deleted = await localDataSource.getDeletedCategories();
    if (deleted.isEmpty) return;

    final deletedIds = await apiService.deleteCategories(
      deleted.map((c) => c.id).toList(),
    );

    // Now we can permanently remove them from local DB
    await localDataSource.permanentlyDeleteCategories(deletedIds);
  }

  Future<void> fetchCategoriesFromApi() async {
    // Pull categories from server and add any new ones to local DB
    final apiCategories = await apiService.getCategories();
    
    for (final category in apiCategories) {
      final localCategory = await localDataSource.getCategoryById(category.id);
      if (localCategory == null) {
        // This category doesn't exist locally, add it
        await localDataSource.insertCategory(
          category.copyWith(isSynced: true),
        );
      }
    }
  }
}

