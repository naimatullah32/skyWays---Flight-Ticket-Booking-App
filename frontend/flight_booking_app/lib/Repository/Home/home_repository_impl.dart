import '../../Data/Network/base_api_service.dart';
import '../../Models/airport_model..dart';
import '../../Models/destination_model.dart';
import '../../Models/flight_model.dart';
import '../../Models/search_query_model.dart';
import '../../Services/Storage/storage_service.dart';
import '../../Utils/AppUrls/app_urls.dart';
import 'home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final BaseApiService _api;
  final StorageService _storage;

  static const int _maxRecent = 5;

  HomeRepositoryImpl({
    required BaseApiService api,
    required StorageService storage,
  })  : _api = api,
        _storage = storage;

  @override
  Future<List<AirportModel>> getAirports() async {
    final response = await _api.get(AppUrls.airports);
    final list = response['data']['airports'] as List;
    return list
        .map((e) => AirportModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<List<DestinationModel>> getPopularDestinations() async {
    final response = await _api.get(AppUrls.popularDestinations);
    final list = response['data']['destinations'] as List;
    return list
        .map((e) => DestinationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<List<FlightModel>> getRecommendedFlights() async {
    final response = await _api.get(AppUrls.recommendedFlights);
    final list = response['data']['flights'] as List;
    return list
        .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  // ---------- Local ----------

  @override
  Future<List<SearchQueryModel>> getRecentSearches() async {
    final raw = _storage.getRecentSearches();
    final result = <SearchQueryModel>[];
    for (final item in raw) {
      try {
        result.add(SearchQueryModel.decode(item));
      } catch (_) {
        // corrupt entry — ignore
      }
    }
    return result;
  }

  @override
  Future<void> addRecentSearch(SearchQueryModel query) async {
    final current = await getRecentSearches();

    // Duplicate route hatao
    current.removeWhere(
            (q) => q.from.code == query.from.code && q.to.code == query.to.code);

    current.insert(0, query);

    final trimmed = current.take(_maxRecent).map((q) => q.encode()).toList();
    await _storage.saveRecentSearches(trimmed);
  }

  @override
  Future<void> clearRecentSearches() => _storage.clearRecentSearches();
}