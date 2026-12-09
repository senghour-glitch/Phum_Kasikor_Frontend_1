import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:phum_kasikors/controller/auth/location_setup_controller.dart';
import 'package:phum_kasikors/model/location/place_suggestion.dart';
import 'package:phum_kasikors/repositories/location/location_repository.dart';

void main() {
  group('LocationSetupController place search', () {
    test(
      'searches Khmer and English names without narrowing Cambodia to one city',
      () async {
        final repository = _FakeLocationRepository();
        final controller = LocationSetupController(
          locationRepository: repository,
        );

        await controller.searchPlaces('បាត់ដំបង');
        await Future<void>.delayed(const Duration(milliseconds: 550));
        await controller.searchPlaces('Battambang');
        await Future<void>.delayed(const Duration(milliseconds: 550));

        expect(repository.queries, ['បាត់ដំបង', 'Battambang']);
        expect(repository.languages, ['km', 'en']);
        expect(controller.searchResults, hasLength(1));
        controller.onClose();
      },
    );

    test(
      'selects a search result, updates the map coordinate and reverse geocodes',
      () async {
        final repository = _FakeLocationRepository();
        final controller = LocationSetupController(
          locationRepository: repository,
          reverseGeocodeRequest: (_, _) async => {
            'location': {
              'province': 'Battambang',
              'district': 'Banan',
              'commune': 'Kantueu',
              'village': 'Kantueu Village',
              'formatted_address': 'Kantueu, Battambang, Cambodia',
            },
          },
        );

        await controller.searchPlaces('Banan District');
        await Future<void>.delayed(const Duration(milliseconds: 550));
        await controller.selectPlace(repository.suggestion);
        await Future<void>.delayed(const Duration(milliseconds: 1050));

        expect(
          controller.pickedLocation.value,
          const LatLng(13.0957, 103.2022),
        );
        expect(controller.selectedProvince.value, 'Battambang');
        expect(controller.selectedVillage.value, 'Kantueu Village');
        expect(controller.canConfirmLocation, isTrue);
        controller.onClose();
      },
    );

    test(
      'accepts valid coordinate search and rejects out-of-range coordinates',
      () async {
        final controller = LocationSetupController(
          reverseGeocodeRequest: (_, _) async => {
            'location': {'province': 'Kampong Cham'},
          },
        );

        await controller.searchPlaces('12.0001, 104.0002');
        expect(
          controller.pickedLocation.value,
          const LatLng(12.0001, 104.0002),
        );

        await controller.searchPlaces('91, 181');
        expect(controller.searchErrorMessage.value, isNotNull);
        expect(controller.searchResults, isEmpty);
        controller.onClose();
      },
    );
  });
}

class _FakeLocationRepository extends LocationRepository {
  final queries = <String>[];
  final languages = <String>[];

  final suggestion = const PlaceSuggestion(
    placeId: 'battambang-place',
    primaryText: 'Banan District',
    secondaryText: 'Battambang, Cambodia',
    fullText: 'Banan District, Battambang, Cambodia',
  );

  @override
  Future<List<PlaceSuggestion>> searchPlaces(
    String query, {
    required String language,
    required String sessionToken,
  }) async {
    queries.add(query);
    languages.add(language);
    return [suggestion];
  }

  @override
  Future<Map<String, dynamic>> getPlaceDetails({
    required String placeId,
    required String sessionToken,
  }) async => {'place_id': placeId, 'latitude': 13.0957, 'longitude': 103.2022};
}
