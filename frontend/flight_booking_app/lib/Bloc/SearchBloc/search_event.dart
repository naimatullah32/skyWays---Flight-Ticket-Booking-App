import 'package:equatable/equatable.dart';

import '../../Models/flight_filter_model.dart';
import '../../Models/search_query_model.dart';
import '../../Utils/Enums/enums.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

class SearchStarted extends SearchEvent {
  final SearchQueryModel query;
  const SearchStarted(this.query);
  @override
  List<Object?> get props => [query];
}

class SearchRefreshed extends SearchEvent {
  const SearchRefreshed();
}

class SearchNextPageRequested extends SearchEvent {
  const SearchNextPageRequested();
}

class SearchFilterApplied extends SearchEvent {
  final FlightFilterModel filter;
  const SearchFilterApplied(this.filter);
  @override
  List<Object?> get props => [filter];
}

class SearchFilterCleared extends SearchEvent {
  const SearchFilterCleared();
}

class SearchSortChanged extends SearchEvent {
  final SortOption sortBy;
  const SearchSortChanged(this.sortBy);
  @override
  List<Object?> get props => [sortBy];
}

class SearchDateChanged extends SearchEvent {
  final DateTime date;
  const SearchDateChanged(this.date);
  @override
  List<Object?> get props => [date];
}