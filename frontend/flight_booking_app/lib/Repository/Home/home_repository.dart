import '../../Models/airport_model..dart';
import '../../Models/destination_model.dart';
import '../../Models/flight_model.dart';
import '../../Models/search_query_model.dart';

abstract class HomeRepository {
  Future<List<AirportModel>> getAirports();
  Future<List<DestinationModel>> getPopularDestinations();
  Future<List<FlightModel>> getRecommendedFlights();

  Future<List<SearchQueryModel>> getRecentSearches();
  Future<void> addRecentSearch(SearchQueryModel query);
  Future<void> clearRecentSearches();
}