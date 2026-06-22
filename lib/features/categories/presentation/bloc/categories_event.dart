import 'package:equatable/equatable.dart';

abstract class CategoriesEvent extends Equatable {
  const CategoriesEvent();
  @override
  List<Object?> get props => [];
}

class CategoryNewsRequested extends CategoriesEvent {
  final String category;
  const CategoryNewsRequested({required this.category});

  @override
  List<Object?> get props => [category];
}

class CategoryNewsRefreshed extends CategoriesEvent {
  const CategoryNewsRefreshed();
}