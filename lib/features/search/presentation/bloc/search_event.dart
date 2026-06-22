import 'package:equatable/equatable.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

class SearchQueryChanged extends SearchEvent {
  final String query;
  const SearchQueryChanged({required this.query});

  @override
  List<Object?> get props => [query];
}

class SearchSubmitted extends SearchEvent {
  final String query;
  const SearchSubmitted({required this.query});

  @override
  List<Object?> get props => [query];
}

class SearchCleared extends SearchEvent {
  const SearchCleared();
}

class RecentSearchesCleared extends SearchEvent {
  const RecentSearchesCleared();
}
class LoadRecentSearches extends SearchEvent {
  const LoadRecentSearches();

  @override
  List<Object?> get props => [];
}

class RecentSearchTapped extends SearchEvent {
  final String query;
  const RecentSearchTapped({required this.query});

  @override
  List<Object?> get props => [query];
}