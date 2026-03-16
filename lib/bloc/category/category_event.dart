import 'package:equatable/equatable.dart';
import '../../data/models/category_model.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class CategoryLoadAll extends CategoryEvent {}

class CategoryAdd extends CategoryEvent {
  final CategoryModel category;

  const CategoryAdd(this.category);

  @override
  List<Object> get props => [category];
}

class CategoryDelete extends CategoryEvent {
  final String id;

  const CategoryDelete(this.id);

  @override
  List<Object> get props => [id];
}

