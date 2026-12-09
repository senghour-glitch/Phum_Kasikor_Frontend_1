import 'dart:async';

import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:phum_kasikors/model/location/place_suggestion.dart';
import 'package:phum_kasikors/repositories/location/location_repository.dart';

class FarmLocationController extends GetxController {
  FarmLocationController({
    this.initialLatitude,
    this.initialLongitude,
    this.initialAddress,
    LocationRepository? locationRepository,
  }) : _locationRepository = locationRepository ?? LocationRepository();

  final LocationRepository _locationRepository;
  Timer? _searchTimer;
  Timer? _reverseTimer;
  int _searchRequestId = 0;
  int _reverseRequestId = 0;
  String _placeSessionToken = '';
  String _lastSearchQuery = '';

  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialAddress;

  GoogleMapController? mapController;

  static const LatLng defaultLocation = LatLng(11.562103, 104.8903934);

  late final Rx<LatLng> pickedLocation;

  final latitude = RxnDouble();
  final longitude = RxnDouble();

  final formattedAddress = ''.obs;
  final selectedProvince = ''.obs;
  final selectedDistrict = ''.obs;
  final selectedCommune = ''.obs;
  final selectedVillage = ''.obs;
  final searchResults = <PlaceSuggestion>[].obs;

  final isDetectingAddress = false.obs;
  final isSearching = false.obs;
  final isSelectingPlace = false.obs;
  final isLocating = false.obs;
  final hasSearched = false.obs;
  final errorMessage = ''.obs;
  final searchErrorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();

    final initialLocation = initialLatitude != null && initialLongitude != null
        ? LatLng(initialLatitude!, initialLongitude!)
        : defaultLocation;

    pickedLocation = initialLocation.obs;

    latitude.value = initialLocation.latitude;

    longitude.value = initialLocation.longitude;

    formattedAddress.value = initialAddress?.trim() ?? '';

    // Detect the address from the existing
    // coordinates when opening the screen.
    if (initialLatitude != null && initialLongitude != null) {
      unawaited(selectLocation(initialLocation));
    }
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  Future<void> onPinMoved(LatLng location) async {
    await selectLocation(location);
  }

  Future<void> selectLocation(LatLng location) async {
    final requestId = ++_reverseRequestId;
    _reverseTimer?.cancel();
    errorMessage.value = '';

    pickedLocation.value = location;

    latitude.value = location.latitude;

    longitude.value = location.longitude;
    selectedProvince.value = '';
    selectedDistrict.value = '';
    selectedCommune.value = '';
    selectedVillage.value = '';
    formattedAddress.value = '';
    isDetectingAddress.value = true;
    _reverseTimer = Timer(const Duration(seconds: 1), () {
      unawaited(_reverseGeocode(location, requestId));
    });

    try {
      await mapController?.animateCamera(CameraUpdate.newLatLng(location));
    } catch (_) {}
  }

  Future<void> _reverseGeocode(LatLng location, int requestId) async {
    try {
      errorMessage.value = '';

      final response = await _locationRepository.reverseGeocode(
        location.latitude,
        location.longitude,
      );
      if (requestId != _reverseRequestId) {
        return;
      }

      if (response is Map) {
        final responseMap = Map<String, dynamic>.from(response);

        final locationData = responseMap['location'];

        if (locationData is Map) {
          final data = Map<String, dynamic>.from(locationData);

          formattedAddress.value = _stringValue(data['formatted_address']);

          selectedProvince.value = _stringValue(data['province']);

          selectedDistrict.value = _stringValue(data['district']);

          selectedCommune.value = _stringValue(data['commune']);
          selectedVillage.value = _stringValue(data['village']);
        }
      }
    } catch (e) {
      if (requestId == _reverseRequestId) {
        errorMessage.value = 'Could not detect this location. Retry detection.';
      }
    } finally {
      if (requestId == _reverseRequestId) {
        isDetectingAddress.value = false;
      }
    }
  }

  Future<void> searchPlaces(String query) async {
    final trimmedQuery = query.trim();
    _lastSearchQuery = query;
    final requestId = ++_searchRequestId;
    _searchTimer?.cancel();
    searchErrorMessage.value = '';
    hasSearched.value = false;

    final coordinates = _parseCoordinates(trimmedQuery);
    if (coordinates != null) {
      searchResults.clear();
      _placeSessionToken = '';
      await selectLocation(coordinates);
      return;
    }
    if (_looksLikeCoordinates(trimmedQuery)) {
      searchResults.clear();
      isSearching.value = false;
      hasSearched.value = true;
      searchErrorMessage.value = 'Enter valid latitude, longitude coordinates.';
      return;
    }
    if (trimmedQuery.length < 2) {
      searchResults.clear();
      isSearching.value = false;
      return;
    }

    _placeSessionToken = _placeSessionToken.isEmpty
        ? LocationRepository.newSessionToken()
        : _placeSessionToken;
    searchResults.clear();
    isSearching.value = true;
    _searchTimer = Timer(const Duration(milliseconds: 500), () {
      unawaited(_loadSuggestions(trimmedQuery, requestId));
    });
  }

  Future<void> retrySearch() => searchPlaces(_lastSearchQuery);

  Future<void> retryAddressDetection() async {
    if (latitude.value == null || longitude.value == null) {
      return;
    }

    final requestId = ++_reverseRequestId;
    _reverseTimer?.cancel();
    isDetectingAddress.value = true;
    errorMessage.value = '';
    await _reverseGeocode(pickedLocation.value, requestId);
  }

  Future<void> _loadSuggestions(String query, int requestId) async {
    try {
      final language = RegExp(r'[\u1780-\u17FF]').hasMatch(query) ? 'km' : 'en';
      final results = await _locationRepository.searchPlaces(
        query,
        language: language,
        sessionToken: _placeSessionToken,
      );
      if (requestId == _searchRequestId) {
        searchResults.assignAll(results);
      }
    } catch (_) {
      if (requestId == _searchRequestId) {
        searchErrorMessage.value =
            'Location search failed. Check your connection and retry.';
      }
    } finally {
      if (requestId == _searchRequestId) {
        isSearching.value = false;
        hasSearched.value = true;
      }
    }
  }

  Future<void> selectPlace(PlaceSuggestion suggestion) async {
    if (isSelectingPlace.value) {
      return;
    }

    isSelectingPlace.value = true;
    hasSearched.value = false;
    try {
      final place = await _locationRepository.getPlaceDetails(
        placeId: suggestion.placeId,
        sessionToken: _placeSessionToken,
      );
      final latitude = _asDouble(place['latitude']);
      final longitude = _asDouble(place['longitude']);
      if (latitude == null ||
          longitude == null ||
          latitude < -90 ||
          latitude > 90 ||
          longitude < -180 ||
          longitude > 180) {
        throw const FormatException('Invalid coordinates.');
      }

      _placeSessionToken = '';
      searchResults.clear();
      await selectLocation(LatLng(latitude, longitude));
    } catch (_) {
      searchErrorMessage.value =
          'Could not open this result. Check your connection and retry.';
    } finally {
      isSelectingPlace.value = false;
    }
  }

  Future<void> useCurrentLocation() async {
    try {
      errorMessage.value = '';
      isLocating.value = true;
      if (!await Geolocator.isLocationServiceEnabled()) {
        errorMessage.value =
            'Location services are disabled. Enable GPS and retry.';
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        errorMessage.value = 'Location permission was denied.';
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        errorMessage.value = 'Enable location permission in device settings.';
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      await selectLocation(LatLng(position.latitude, position.longitude));
      await mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 16,
          ),
        ),
      );
    } catch (_) {
      errorMessage.value = 'Unable to get your current location. Retry.';
    } finally {
      isLocating.value = false;
    }
  }

  Map<String, dynamic> get locationResult {
    final lat = latitude.value;
    final lng = longitude.value;

    return {
      'latitude': lat,
      'longitude': lng,
      'province': selectedProvince.value.trim(),
      'district': selectedDistrict.value.trim(),
      'commune': selectedCommune.value.trim(),
      'village': selectedVillage.value.trim(),
      'location': [
        selectedProvince.value,
        selectedDistrict.value,
        selectedCommune.value,
        selectedVillage.value,
      ].where((part) => part.trim().isNotEmpty).join(', '),
    };
  }

  LatLng? _parseCoordinates(String query) {
    final match = RegExp(
      r'^\s*(-?\d+(?:\.\d+)?)\s*[, ]\s*(-?\d+(?:\.\d+)?)\s*$',
    ).firstMatch(query);
    if (match == null) return null;
    final latitude = double.tryParse(match.group(1)!);
    final longitude = double.tryParse(match.group(2)!);
    if (latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }
    return LatLng(latitude, longitude);
  }

  bool _looksLikeCoordinates(String query) => RegExp(
    r'^\s*-?\d+(?:\.\d+)?\s*[, ]\s*-?\d+(?:\.\d+)?\s*$',
  ).hasMatch(query);

  double? _asDouble(dynamic value) => value is num
      ? value.toDouble()
      : double.tryParse(value?.toString() ?? '');

  String _stringValue(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString().trim();
  }

  @override
  void onClose() {
    _searchTimer?.cancel();
    _reverseTimer?.cancel();
    _searchRequestId++;
    _reverseRequestId++;
    super.onClose();
  }
}
