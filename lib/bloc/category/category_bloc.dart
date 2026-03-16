import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/category_repository.dart';
import 'category_event.dart';
import 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryRepository repository;

  CategoryBloc({required this.repository}) : super(CategoryInitial()) {
    on<CategoryLoadAll>(_onLoadAll);
    on<CategoryAdd>(_onAdd);
    on<CategoryDelete>(_onDelete);
  }

  Future<void> _onLoadAll(
      CategoryLoadAll event, Emitter<CategoryState> emit) async {
    emit(CategoryLoading());
    try {
      final categories = await repository.getAllCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> _onAdd(CategoryAdd event, Emitter<CategoryState> emit) async {
    try {
      await repository.addCategory(event.category);
      // Reload to get updated list
      final categories = await repository.getAllCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> _onDelete(
      CategoryDelete event, Emitter<CategoryState> emit) async {
    try {
      await repository.deleteCategory(event.id);
      // Reload to get updated list (deleted items filtered out)
      final categories = await repository.getAllCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }
}

