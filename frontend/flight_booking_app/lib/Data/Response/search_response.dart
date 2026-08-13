import '../../Models/flight_model.dart';

class SearchResponse {
  final List<FlightModel> flights;
  final int total;
  final int page;
  final int totalPages;

  const SearchResponse({
    required this.flights,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return SearchResponse(
      flights: (data['flights'] as List)
          .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      total: (data['total'] as num?)?.toInt() ?? 0,
      page: (data['page'] as num?)?.toInt() ?? 1,
      totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
    );
  }

  bool get hasMore => page < totalPages;
}