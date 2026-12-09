import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:phum_kasikors/core/network/api_exception.dart';
import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/model/location/place_suggestion.dart';
import 'package:phum_kasikors/repositories/location/location_repository.dart';

typedef ReverseGeocodeRequest =
    Future<dynamic> Function(double latitude, double longitude);

class LocationSetupController extends GetxController {
  LocationSetupController({
    this._reverseGeocodeRequest,
    LocationRepository? locationRepository,
  }) : _locationRepository = locationRepository ?? LocationRepository();

  static const _reverseGeocodeDebounce = Duration(seconds: 1);
  static const _searchDebounce = Duration(milliseconds: 500);

  final ReverseGeocodeRequest? _reverseGeocodeRequest;
  final LocationRepository _locationRepository;
  Timer? _reverseGeocodeTimer;
  Timer? _searchTimer;
  Completer<void>? _reverseGeocodeCompletion;
  int _reverseGeocodeRequestId = 0;
  int _searchRequestId = 0;
  String _placeSessionToken = '';

  // ============================================================
  // MAP
  // ============================================================

  GoogleMapController? mapController;

  // Initial map camera position only. It is never treated as a selected
  // location or shown as the user's coordinates.
  final pickedLocation = const LatLng(11.562103, 104.8903934).obs;

  // ============================================================
  // LOCATION DATA
  // ============================================================

  final latitude = RxnDouble();
  final longitude = RxnDouble();
  final hasSelectedLocation = false.obs;

  final selectedProvince = ''.obs;
  final selectedDistrict = ''.obs;
  final selectedCommune = ''.obs;
  final selectedVillage = ''.obs;

  final formattedAddress = ''.obs;
  final searchResults = <PlaceSuggestion>[].obs;

  // ============================================================
  // STATES
  // ============================================================

  final isLocating = false.obs;
  final isDetectingAddress = false.obs;
  final isSearching = false.obs;
  final isSelectingPlace = false.obs;
  final isSubmitting = false.obs;
  final hasCompletedAddressDetection = false.obs;
  final hasSearched = false.obs;

  final errorMessage = RxnString();
  final searchErrorMessage = RxnString();

  bool get canConfirmLocation =>
      !isSubmitting.value &&
      !isLocating.value &&
      !isDetectingAddress.value &&
      hasSelectedLocation.value &&
      latitude.value != null &&
      longitude.value != null &&
      selectedProvince.value.trim().isNotEmpty;

  // ============================================================
  // MAP CREATED
  // ============================================================

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  // ============================================================
  // PIN MOVED
  // ============================================================

  Future<void> onPinMoved(LatLng location) async {
    await selectLocation(location);
  }

  // ============================================================
  // SELECT LOCATION
  // ============================================================

  Future<void> selectLocation(LatLng location) async {
    if (isSubmitting.value) {
      return;
    }

    final requestId = ++_reverseGeocodeRequestId;
    _reverseGeocodeTimer?.cancel();
    _completePendingGeocode();

    errorMessage.value = null;
    pickedLocation.value = location;
    hasSelectedLocation.value = true;
    latitude.value = location.latitude;
    longitude.value = location.longitude;
    formattedAddress.value = '';
    selectedProvince.value = '';
    selectedDistrict.value = '';
    selectedCommune.value = '';
    selectedVillage.value = '';
    hasCompletedAddressDetection.value = false;
    isDetectingAddress.value = true;

    final completion = Completer<void>();
    _reverseGeocodeCompletion = completion;
    _reverseGeocodeTimer = Timer(_reverseGeocodeDebounce, () {
      _reverseGeocodeTimer = null;
      unawaited(_reverseGeocode(location, requestId, completion));
    });

    // Move camera to selected position.
    try {
      await mapController?.animateCamera(CameraUpdate.newLatLng(location));
    } catch (_) {
      // Camera animation is optional.
    }
  }

  Future<void> searchPlaces(String query) async {
    final trimmedQuery = query.trim();
    final requestId = ++_searchRequestId;
    _searchTimer?.cancel();
    searchErrorMessage.value = null;
    hasSearched.value = false;

    final coordinates = _parseCoordinateQuery(trimmedQuery);
    if (coordinates != null) {
      searchResults.clear();
      _placeSessionToken = '';
      await selectLocation(coordinates);
      return;
    }
    if (_looksLikeCoordinateQuery(trimmedQuery)) {
      searchResults.clear();
      isSearching.value = false;
      hasSearched.value = true;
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
    _searchTimer = Timer(_searchDebounce, () {
      unawaited(_fetchPlaceSuggestions(trimmedQuery, requestId));
    });
  }

  Future<void> _fetchPlaceSuggestions(String query, int requestId) async {
    try {
      final language = RegExp(r'[\u1780-\u17FF]').hasMatch(query) ? 'km' : 'en';
      final results = await _locationRepository.searchPlaces(
        query,
        language: language,
        sessionToken: _placeSessionToken,
      );
      if (requestId != _searchRequestId) {
        return;
      }

      searchResults.assignAll(results);
    } catch (error) {
      if (requestId == _searchRequestId) {
        searchResults.clear();
        searchErrorMessage.value = _searchErrorMessage(error);
      }
    } finally {
      if (requestId == _searchRequestId) {
        isSearching.value = false;
        hasSearched.value = true;
      }
    }
  }

  Future<void> selectPlace(PlaceSuggestion suggestion) async {
    if (isSelectingPlace.value || isSubmitting.value) {
      return;
    }

    isSelectingPlace.value = true;
    hasSearched.value = false;
    searchErrorMessage.value = null;
    _searchTimer?.cancel();
    _searchRequestId++;
    try {
      final place = await _locationRepository.getPlaceDetails(
        placeId: suggestion.placeId,
        sessionToken: _placeSessionToken,
      );
      final latitude = _toDouble(place['latitude']);
      final longitude = _toDouble(place['longitude']);
      if (latitude == null ||
          longitude == null ||
          latitude < -90 ||
          latitude > 90 ||
          longitude < -180 ||
          longitude > 180) {
        throw const FormatException(
          'The selected place has invalid coordinates.',
        );
      }

      searchResults.clear();
      hasSearched.value = false;
      _placeSessionToken = '';
      await selectLocation(LatLng(latitude, longitude));
    } catch (error) {
      searchErrorMessage.value = _searchErrorMessage(error);
    } finally {
      isSelectingPlace.value = false;
    }
  }

  // ============================================================
  // CURRENT LOCATION
  // ============================================================

  Future<void> useCurrentLocation() async {
    try {
      errorMessage.value = null;
      isLocating.value = true;

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        errorMessage.value =
            'Location service is disabled. Please enable GPS and try again.';
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        errorMessage.value = 'Location permission was denied.';
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        errorMessage.value =
            'Location permission is permanently denied. Please enable it in your phone settings.';
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final location = LatLng(position.latitude, position.longitude);

      await selectLocation(location);

      try {
        await mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: location, zoom: 16),
          ),
        );
      } catch (_) {}
    } catch (e) {
      errorMessage.value = 'Unable to get your current location.';
      debugPrint('LocationSetupController.useCurrentLocation error: $e');
    } finally {
      isLocating.value = false;
    }
  }

  // ============================================================
  // REVERSE GEOCODE
  // ============================================================

  Future<void> _reverseGeocode(
    LatLng location,
    int requestId,
    Completer<void> completion,
  ) async {
    try {
      final reverseGeocodeRequest = _reverseGeocodeRequest;
      final response = reverseGeocodeRequest != null
          ? await reverseGeocodeRequest(location.latitude, location.longitude)
          : await _locationRepository.reverseGeocode(
              location.latitude,
              location.longitude,
            );

      if (requestId != _reverseGeocodeRequestId) {
        return;
      }

      final locationData = response is Map ? response['location'] : null;
      if (locationData is! Map) {
        throw const FormatException('The geocoder returned no location data.');
      }

      formattedAddress.value = _stringValue(locationData['formatted_address']);
      selectedProvince.value = _stringValue(locationData['province']);
      selectedDistrict.value = _stringValue(locationData['district']);
      selectedCommune.value = _stringValue(locationData['commune']);
      selectedVillage.value = _stringValue(locationData['village']);
      hasCompletedAddressDetection.value = true;

      if (selectedProvince.value.isEmpty) {
        errorMessage.value =
            'No province was returned for this pin. Move it slightly or retry.';
      }
    } catch (error) {
      if (requestId == _reverseGeocodeRequestId) {
        hasCompletedAddressDetection.value = true;
        errorMessage.value = _geocodingErrorMessage(error);
      }
    } finally {
      if (!completion.isCompleted) {
        completion.complete();
      }
      if (requestId == _reverseGeocodeRequestId) {
        isDetectingAddress.value = false;
      }
    }
  }

  Future<void> retryAddressDetection() async {
    if (isSubmitting.value || !hasSelectedLocation.value) {
      return;
    }

    final timer = _reverseGeocodeTimer;
    if (timer != null) {
      timer.cancel();
      _reverseGeocodeTimer = null;
      final completion = _reverseGeocodeCompletion;
      if (completion != null) {
        await _reverseGeocode(
          pickedLocation.value,
          _reverseGeocodeRequestId,
          completion,
        );
      }
      return;
    }

    if (isDetectingAddress.value) {
      await _reverseGeocodeCompletion?.future;
      return;
    }

    final completion = Completer<void>();
    _reverseGeocodeCompletion = completion;
    isDetectingAddress.value = true;
    errorMessage.value = null;
    await _reverseGeocode(
      pickedLocation.value,
      _reverseGeocodeRequestId,
      completion,
    );
  }

  Future<void> retryLocationDetection() async {
    if (hasSelectedLocation.value) {
      await retryAddressDetection();
    } else {
      await useCurrentLocation();
    }
  }

  // ============================================================
  // CONFIRM LOCATION
  // ============================================================

  Future<void> setLocationAndContinue() async {
    if (isSubmitting.value || isDetectingAddress.value) {
      return;
    }

    errorMessage.value = null;
    isSubmitting.value = true;

    try {
      final lat = latitude.value;
      final lng = longitude.value;
      final province = selectedProvince.value.trim();

      if (!hasSelectedLocation.value || lat == null || lng == null) {
        errorMessage.value = 'Select a farm location on the map first.';
        return;
      }

      if (province.isEmpty) {
        errorMessage.value =
            'A province is required. Retry location detection before confirming.';
        return;
      }

      // ========================================================
      // SEND TO LARAVEL
      // ========================================================

      final requestBody = {
        'province': province,
        'district': selectedDistrict.value.trim().isEmpty
            ? null
            : selectedDistrict.value.trim(),
        'commune': selectedCommune.value.trim().isEmpty
            ? null
            : selectedCommune.value.trim(),
        'village': selectedVillage.value.trim().isEmpty
            ? null
            : selectedVillage.value.trim(),
        'latitude': lat,
        'longitude': lng,
      };

      await ApiClient.put('profile/location', requestBody);

      // ========================================================
      // SUCCESS
      // ========================================================

      Get.offAllNamed(AppRoutes.farmerHome);
    } catch (error) {
      errorMessage.value = _getReadableError(error);
    } finally {
      isSubmitting.value = false;
    }
  }

  // ============================================================
  // STRING HELPER
  // ============================================================

  String _stringValue(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString().trim();
  }

  // ============================================================
  // ERROR HELPER
  // ============================================================

  String _getReadableError(Object error) {
    final message = error.toString();

    if (message.contains('401')) {
      return 'Your session has expired. Please log in again.';
    }

    if (message.contains('422')) {
      return 'Please check the location information and try again.';
    }

    if (message.contains('500')) {
      return 'The server could not save your location. Please try again.';
    }

    if (message.isNotEmpty) {
      return message.replaceFirst('Exception: ', '').trim();
    }

    return 'Could not save your farm location. Please try again.';
  }

  LatLng? _parseCoordinateQuery(String query) {
    final match = RegExp(
      r'^\s*(-?\d+(?:\.\d+)?)\s*[, ]\s*(-?\d+(?:\.\d+)?)\s*$',
    ).firstMatch(query);
    if (match == null) {
      return null;
    }

    final latitude = double.tryParse(match.group(1)!);
    final longitude = double.tryParse(match.group(2)!);
    if (latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      searchErrorMessage.value =
          'Enter coordinates as latitude, longitude within valid ranges.';
      return null;
    }

    return LatLng(latitude, longitude);
  }

  bool _looksLikeCoordinateQuery(String query) => RegExp(
    r'^\s*-?\d+(?:\.\d+)?\s*[, ]\s*-?\d+(?:\.\d+)?\s*$',
  ).hasMatch(query);

  double? _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '');
  }

  String _searchErrorMessage(Object error) {
    if (error is ApiException && error.statusCode == 503) {
      return error.message;
    }
    if (error is ApiException && error.statusCode == 401) {
      return 'Your session expired. Please sign in again.';
    }

    return 'Location search failed. Check your connection and try again.';
  }

  String _geocodingErrorMessage(Object error) {
    if (error is ApiException && error.statusCode == 404) {
      return 'No address was found for this pin. Move it slightly or retry.';
    }
    if (error is FormatException) {
      return 'The address service returned an incomplete result. Retry detection.';
    }

    return 'Could not detect this location. Check your connection and retry.';
  }

  void _completePendingGeocode() {
    final completion = _reverseGeocodeCompletion;
    if (completion != null && !completion.isCompleted) {
      completion.complete();
    }
  }

  @override
  void onClose() {
    _reverseGeocodeRequestId++;
    _reverseGeocodeTimer?.cancel();
    _searchTimer?.cancel();
    _completePendingGeocode();
    super.onClose();
  }
}
