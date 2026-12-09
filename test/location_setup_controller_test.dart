import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:phum_kasikors/controller/auth/location_setup_controller.dart';

void main() {
  group('LocationSetupController', () {
    test('debounces repeated pin movement to the latest coordinate', () async {
      final requests = <LatLng>[];
      final controller = LocationSetupController(
        reverseGeocodeRequest: (latitude, longitude) async {
          requests.add(LatLng(latitude, longitude));
          return _locationResponse('Latest Province');
        },
      );

      await controller.selectLocation(const LatLng(11.1, 104.1));
      await controller.selectLocation(const LatLng(11.2, 104.2));
      await controller.selectLocation(const LatLng(11.3, 104.3));
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      expect(requests, [const LatLng(11.3, 104.3)]);
      expect(controller.selectedProvince.value, 'Latest Province');
      expect(controller.latitude.value, 11.3);
      expect(controller.longitude.value, 104.3);
      expect(controller.canConfirmLocation, isTrue);
      controller.onClose();
    });

    test(
      'ignores an older request that finishes after the latest pin',
      () async {
        final firstResponse = Completer<dynamic>();
        final controller = LocationSetupController(
          reverseGeocodeRequest: (latitude, _) async {
            if (latitude == 11.1) {
              return firstResponse.future;
            }
            return _locationResponse('Latest Province');
          },
        );

        await controller.selectLocation(const LatLng(11.1, 104.1));
      await Future<void>.delayed(const Duration(milliseconds: 1050));
        await controller.selectLocation(const LatLng(11.2, 104.2));
      await Future<void>.delayed(const Duration(milliseconds: 1050));

        expect(controller.selectedProvince.value, 'Latest Province');

        firstResponse.complete(_locationResponse('Outdated Province'));
        await Future<void>.delayed(Duration.zero);

        expect(controller.selectedProvince.value, 'Latest Province');
        expect(controller.latitude.value, 11.2);
        controller.onClose();
      },
    );

    test(
      'shows lookup failure and retry updates the selected address',
      () async {
        var shouldFail = true;
        final controller = LocationSetupController(
          reverseGeocodeRequest: (_, _) async {
            if (shouldFail) {
              throw Exception('network unavailable');
            }
            return _locationResponse('Retry Province');
          },
        );

        await controller.selectLocation(const LatLng(12.1, 105.1));
      await Future<void>.delayed(const Duration(milliseconds: 1100));

        expect(controller.errorMessage.value, isNotEmpty);
        expect(controller.canConfirmLocation, isFalse);

        shouldFail = false;
        await controller.retryAddressDetection();

        expect(controller.errorMessage.value, isNull);
        expect(controller.selectedProvince.value, 'Retry Province');
        expect(controller.canConfirmLocation, isTrue);
        controller.onClose();
      },
    );

    test(
      'keeps missing components empty instead of inventing address values',
      () async {
        final controller = LocationSetupController(
          reverseGeocodeRequest: (_, _) async => {
            'location': {'province': null, 'district': null, 'commune': null},
          },
        );

        await controller.selectLocation(const LatLng(12.1, 105.1));
      await Future<void>.delayed(const Duration(milliseconds: 1100));

        expect(controller.selectedProvince.value, isEmpty);
        expect(controller.selectedDistrict.value, isEmpty);
        expect(controller.selectedCommune.value, isEmpty);
        expect(controller.errorMessage.value, isNotEmpty);
        expect(controller.canConfirmLocation, isFalse);
        controller.onClose();
      },
    );
  });
}

Map<String, dynamic> _locationResponse(String province) => {
  'success': true,
  'location': {
    'province': province,
    'district': 'District',
    'commune': 'Commune',
    'formatted_address': '$province, Cambodia',
  },
};
