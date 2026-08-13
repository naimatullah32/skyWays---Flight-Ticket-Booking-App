import '../../Data/Response/search_response.dart';
import '../../Models/filter_meta_model.dart';
import '../../Models/flight_filter_model.dart';
import '../../Models/flight_model.dart';
import '../../Models/search_query_model.dart';

abstract class FlightRepository {
  Future<SearchResponse> searchFlights({
    required SearchQueryModel query,
    FlightFilterModel filter = FlightFilterModel.empty,
    int page = 1,
  });

  Future<FilterMetaModel> getFilterMeta(SearchQueryModel query);

  Future<FlightModel> getFlightById(String id);
}