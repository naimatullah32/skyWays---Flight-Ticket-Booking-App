import 'package:equatable/equatable.dart';

import '../../Models/filter_meta_model.dart';
import '../../Models/flight_filter_model.dart';
import '../../Models/flight_model.dart';
import '../../Models/search_query_model.dart';
import '../../Utils/Enums/enums.dart';

class SearchState extends Equatable {
  final Status status;
  final List<FlightModel> flights;
  final SearchQueryModel? query;
  final FlightFilterModel filter;
  final FilterMetaModel meta;
  final String message;

  final int page;
  final int totalPages;
  final int total;
  final bool isLoadingMore;

  const SearchState({
    this.status = Status.initial,
    this.flights = const [],
    this.query,
    this.filter = FlightFilterModel.empty,
    this.meta = FilterMetaModel.empty,
    this.message = '',
    this.page = 1,
    this.totalPages = 1,
    this.total = 0,
    this.isLoadingMore = false,
  });

  bool get isLoading => status == Status.loading;
  bool get isEmpty => status == Status.empty;
  bool get hasError => status == Status.failure;
  bool get hasMore => page < totalPages;

  SearchState copyWith({
    Status? status,
    List<FlightModel>? flights,
    SearchQueryModel? query,
    FlightFilterModel? filter,
    FilterMetaModel? meta,
    String? message,
    int? page,
    int? totalPages,
    int? total,
    bool? isLoadingMore,
  }) {
    return SearchState(
      status: status ?? this.status,
      flights: flights ?? this.flights,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      meta: meta ?? this.meta,
      message: message ?? this.message,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    status, flights, query, filter, meta, message,
    page, totalPages, total, isLoadingMore,
  ];
}