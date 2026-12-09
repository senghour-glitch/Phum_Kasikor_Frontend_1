import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/model/weather/weather_model.dart';

/// Weather and location requests are routed through Laravel.
class WeatherService {
  Future<Map<String, dynamic>> fetchWeather({
    required double latitude,
    required double longitude,
    String timezone = 'Asia/Phnom_Penh',
    String? name,
  }) {
    return _fetchWeatherSection(
      'weather/forecast',
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
      name: name,
    );
  }

  Future<Map<String, dynamic>> fetchCurrent({
    double? latitude,
    double? longitude,
    String? placeId,
    String? name,
  }) {
    return _fetchWeatherSection(
      'weather/current',
      latitude: latitude,
      longitude: longitude,
      placeId: placeId,
      name: name,
    );
  }

  Future<Map<String, dynamic>> fetchHourly({
    double? latitude,
    double? longitude,
    String? placeId,
    String? name,
  }) {
    return _fetchWeatherSection(
      'weather/hourly',
      latitude: latitude,
      longitude: longitude,
      placeId: placeId,
      name: name,
    );
  }

  Future<Map<String, dynamic>> fetchDaily({
    double? latitude,
    double? longitude,
    String? placeId,
    String? name,
  }) {
    return _fetchWeatherSection(
      'weather/daily',
      latitude: latitude,
      longitude: longitude,
      placeId: placeId,
      name: name,
    );
  }

  Future<Map<String, dynamic>> fetchLocation() async {
    final response = await ApiClient.get('weather/location');
    return _mapData(response);
  }

  Future<Map<String, dynamic>> _fetchWeatherSection(
    String path, {
    double? latitude,
    double? longitude,
    String? placeId,
    String? timezone,
    String? name,
  }) async {
    final queryParameters = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'place_id': placeId,
      'timezone': timezone,
      'name': name?.isNotEmpty == true ? name : null,
    }..removeWhere((key, value) => value == null);
    final response = await ApiClient.get(
      path,
      queryParameters: queryParameters,
    );
    return _mapData(response);
  }

  Future<List<Map<String, dynamic>>> fetchWeatherForLocations(
    List<LocationWeatherRequest> locations,
  ) {
    final requests = locations.map(
      (location) => fetchWeather(
        latitude: location.latitude,
        longitude: location.longitude,
        name: location.name,
      ),
    );
    return Future.wait(requests);
  }

  Future<List<LocationSearchResult>> searchLocations({
    required String query,
    String language = 'en',
  }) async {
    final response = await ApiClient.post('location/search', {
      'query': query,
      'language': language,
    });

    if (response is! Map || response['suggestions'] is! List) {
      throw const FormatException('The location search response was invalid.');
    }

    return (response['suggestions'] as List)
        .whereType<Map>()
        .map(
          (suggestion) => LocationSearchResult.fromJson(
            Map<String, dynamic>.from(suggestion),
          ),
        )
        .toList();
  }

  Future<LocationSearchResult> getPlaceDetails(
    LocationSearchResult result,
  ) async {
    final placeId = result.placeId;
    if (placeId == null || placeId.isEmpty) {
      return result;
    }

    final response = await ApiClient.post('location/place-details', {
      'place_id': placeId,
    });
    final data = _mapData(response);
    final place = data['place'];
    if (place is! Map) {
      throw const FormatException('The selected location had no coordinates.');
    }

    return LocationSearchResult.fromJson(Map<String, dynamic>.from(place));
  }

  Future<LocationSearchResult?> reverseGeocode({
    required double latitude,
    required double longitude,
    String language = 'en',
  }) async {
    final response = await ApiClient.post('location/reverse-geocode', {
      'latitude': latitude,
      'longitude': longitude,
    });
    final data = _mapData(response);
    final location = data['location'];
    if (location is! Map) {
      return null;
    }

    return LocationSearchResult.fromJson(
      Map<String, dynamic>.from(location).map(
        (key, value) => MapEntry(switch (key) {
          'province' => 'admin1',
          'district' => 'admin2',
          'commune' => 'admin3',
          'village' => 'admin4',
          'country_code' => 'country_code',
          _ => key,
        }, value),
      )..addAll({
        'latitude': latitude,
        'longitude': longitude,
        'country': 'Cambodia',
        'country_code': 'KH',
        'name': location['province'] ?? 'Current Location',
        'timezone': 'Asia/Phnom_Penh',
      }),
    );
  }

  Map<String, dynamic> _mapData(dynamic response) {
    if (response is Map && response['data'] is Map) {
      return Map<String, dynamic>.from(response['data'] as Map);
    }
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    throw const FormatException('The weather service response was invalid.');
  }
}

class LocationWeatherRequest {
  final double latitude;
  final double longitude;
  final String? name;

  const LocationWeatherRequest({
    required this.latitude,
    required this.longitude,
    this.name,
  });
}
