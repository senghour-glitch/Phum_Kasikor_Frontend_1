import 'dart:math';

import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/model/location/place_suggestion.dart';

class LocationRepository {
  static String newSessionToken() {
    final random = Random.secure();
    final values = List<int>.generate(32, (_) => random.nextInt(16));
    values[12] = 4;
    values[16] = (values[16] & 0x3) | 0x8;
    final hex = values.map((value) => value.toRadixString(16)).join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  Future<List<PlaceSuggestion>> searchPlaces(
    String query, {
    required String language,
    required String sessionToken,
  }) async {
    final response = await ApiClient.post('location/search', {
      'query': query,
      'language': language,
      'session_token': sessionToken,
    });
    final suggestions = response is Map ? response['suggestions'] : null;
    if (suggestions is! List) {
      throw const FormatException(
        'Location search returned an invalid result.',
      );
    }

    return suggestions
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (item) => PlaceSuggestion.fromJson(Map<String, dynamic>.from(item)),
        )
        .where((item) => item.placeId.isNotEmpty && item.fullText.isNotEmpty)
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> getPlaceDetails({
    required String placeId,
    required String sessionToken,
  }) async {
    final response = await ApiClient.post('location/place-details', {
      'place_id': placeId,
      'session_token': sessionToken,
    });
    final place = response is Map ? response['place'] : null;
    if (place is! Map) {
      throw const FormatException('Selected place returned no coordinates.');
    }

    return Map<String, dynamic>.from(place);
  }

  Future<dynamic> reverseGeocode(double latitude, double longitude) =>
      ApiClient.post('location/reverse-geocode', {
        'latitude': latitude,
        'longitude': longitude,
      });
}
