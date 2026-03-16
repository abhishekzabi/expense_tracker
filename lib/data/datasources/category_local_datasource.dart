import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../models/category_model.dart';

class CategoryLocalDataSource {
  final DatabaseHelper dbHelper;

  CategoryLocalDataSource(this.dbHelper);

  Future<void> insertCategory(CategoryModel category) async {
    final db = await dbHelper.database;
    await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'categories',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<List<CategoryModel>> getUnsyncedCategories() async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'categories',
      where: 'is_synced = ? AND is_deleted = ?',
      whereArgs: [0, 0],
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<List<CategoryModel>> getDeletedCategories() async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'categories',
      where: 'is_deleted = ?',
      whereArgs: [1],
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<void> updateCategory(CategoryModel category) async {
    final db = await dbHelper.database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> markAsSynced(List<String> ids) async {
    final db = await dbHelper.database;
    for (final id in ids) {
      await db.update(
        'categories',
        {'is_synced': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> deleteCategory(String id) async {
    final db = await dbHelper.database;
    await db.update(
      'categories',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> permanentlyDeleteCategories(List<String> ids) async {
    final db = await dbHelper.database;
    await db.delete(
      'categories',
      where: 'id IN (${ids.map((_) => '?').join(',')})',
      whereArgs: ids,
    );
  }

  Future<CategoryModel?> getCategoryById(String id) async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return CategoryModel.fromMap(maps.first);
  }
}

