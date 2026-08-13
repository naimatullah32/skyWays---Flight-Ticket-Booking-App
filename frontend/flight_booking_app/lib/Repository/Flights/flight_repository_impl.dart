import '../../Data/Network/base_api_service.dart';
import '../../Data/Response/search_response.dart';
import '../../Models/filter_meta_model.dart';
import '../../Models/flight_filter_model.dart';
import '../../Models/flight_model.dart';
import '../../Models/search_query_model.dart';
import '../../Utils/AppUrls/app_urls.dart';
import 'flight_repository.dart';

class FlightRepositoryImpl implements FlightRepository {
  final BaseApiService _api;

  FlightRepositoryImpl({required BaseApiService api}) : _api = api;

  @override
  Future<SearchResponse> searchFlights({
    required SearchQueryModel query,
    FlightFilterModel filter = FlightFilterModel.empty,
    int page = 1,
  }) async {
    final params = {
      ...query.toQueryParams(),
      ...filter.toQueryParams(),
      'page': page,
      'limit': 20,
    };

    final response = await _api.get(AppUrls.searchFlights, query: params);
    return SearchResponse.fromJson(response as Map<String, dynamic>);
  }

  @override
  Future<FilterMetaModel> getFilterMeta(SearchQueryModel query) async {
    final response = await _api.get(
      AppUrls.filterMeta,
      query: {
        'from': query.from.code,
        'to': query.to.code,
        'date': query.toQueryParams()['date'],
      },
    );
    return FilterMetaModel.fromJson(
        Map<String, dynamic>.from(response['data']['meta']));
  }

  @override
  Future<FlightModel> getFlightById(String id) async {
    final response = await _api.get(AppUrls.flightDetails(id));
    return FlightModel.fromJson(
        Map<String, dynamic>.from(response['data']['flight']));
  }
}