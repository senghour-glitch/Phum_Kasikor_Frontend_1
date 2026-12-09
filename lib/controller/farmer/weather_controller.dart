import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:geolocator/geolocator.dart';
// ignore: unused_import
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';

import 'package:phum_kasikors/core/network/api_exception.dart';
import 'package:phum_kasikors/core/service/weather/weather_service.dart';
import 'package:phum_kasikors/model/weather/weather_model.dart';

class WeatherController extends GetxController {
  static const String _cacheKey = 'weather_cache';
  static const String _cacheTimestampKey = 'weather_cache_timestamp';
  static const String _lastLocationKey = 'weather_last_location';
  static const int _cacheValidityMinutes = 30;
  static const int _autoRefreshMinutes = 15;

  final WeatherService _weatherService;
  final GetStorage _storage = GetStorage();

  WeatherController({WeatherService? weatherService})
    : _weatherService = weatherService ?? WeatherService();

  Timer? _autoRefreshTimer;
  Future<void>? _loadInProgress;
  WeatherLocation? _currentLocation;

  // Reactive state
  final Rxn<WeatherModel> weather = Rxn<WeatherModel>();
  final isLoading = false.obs;
  final isSearching = false.obs;
  final errorMessage = ''.obs;
  final searchErrorMessage = ''.obs;
  final searchResults = <LocationSearchResult>[].obs;
  final hasSearched = false.obs;
  final isUsingGps = false.obs;
  final gpsPermissionDenied = false.obs;
  final gpsDisabled = false.obs;

  // Current location display
  final currentLocationName = ''.obs;
  final currentLocationCoords = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCachedWeather();
    _startAutoRefresh();
    _loadLastLocation();
  }

  @override
  void onClose() {
    _autoRefreshTimer?.cancel();
    super.onClose();
  }

  // ============================================================
  // CACHING
  // ============================================================

  Future<void> _loadCachedWeather() async {
    try {
      final cachedData = _storage.read(_cacheKey);
      final timestamp = _storage.read(_cacheTimestampKey);

      if (cachedData != null && timestamp != null) {
        final cachedTime = DateTime.parse(timestamp as String);
        final age = DateTime.now().difference(cachedTime).inMinutes;

        if (age < _cacheValidityMinutes) {
          final json = Map<String, dynamic>.from(cachedData as Map);
          final locationJson = json['location'] as Map<String, dynamic>;
          final location = WeatherLocation(
            latitude: (locationJson['latitude'] as num).toDouble(),
            longitude: (locationJson['longitude'] as num).toDouble(),
            name: locationJson['name'] as String,
            province: locationJson['province'] as String?,
            district: locationJson['district'] as String?,
            commune: locationJson['commune'] as String?,
            village: locationJson['village'] as String?,
            country: locationJson['country'] as String,
            countryCode: locationJson['countryCode'] as String,
            timezone: locationJson['timezone'] as String,
            elevation: (locationJson['elevation'] as num).toInt(),
          );

          _currentLocation = location;
          weather.value = WeatherModel.fromBackend(json, location);
          weather.value = weather.value!.copyWith(
            fromCache: true,
            lastUpdated: cachedTime,
          );

          _updateLocationDisplay(location);
          if (kDebugMode) {
            debugPrint(
              '[WeatherController] Loaded cached weather (age: ${age}min)',
            );
          }
        } else {
          await _clearCache();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WeatherController] Cache load error: $e');
      }
      await _clearCache();
    }
  }

  Future<void> _saveWeatherToCache(WeatherModel model) async {
    try {
      final json = {
        'location': {
          'latitude': model.location.latitude,
          'longitude': model.location.longitude,
          'name': model.location.name,
          'province': model.location.province,
          'district': model.location.district,
          'commune': model.location.commune,
          'village': model.location.village,
          'country': model.location.country,
          'countryCode': model.location.countryCode,
          'timezone': model.location.timezone,
          'elevation': model.location.elevation,
        },
        'current': {
          'time': model.current.time.toIso8601String(),
          'temperature_2m': model.current.temperature,
          'apparent_temperature': model.current.feelsLike,
          'weather_code': model.current.weatherCode,
          'weather_description': model.current.description,
          'relative_humidity_2m': model.current.humidity,
          'cloud_cover': model.current.cloudCover,
          'wind_speed_10m': model.current.windSpeed,
          'wind_direction_10m': model.current.windDirection,
          'wind_direction_text': model.current.windDirectionLabel,
          'pressure_msl': model.current.pressure,
          'surface_pressure': model.current.surfacePressure,
          'visibility': model.current.visibility == null
              ? null
              : model.current.visibility! * 1000,
          'uv_index': model.current.uvIndex,
          'precipitation': model.current.precipitation,
          'rain': model.current.rain,
          'is_day': model.current.isDay ? 1 : 0,
        },
        'hourly': {
          'time': model.hourly.map((h) => h.time).toList(),
          'temperature_2m': model.hourly.map((h) => h.temperature).toList(),
          'weather_code': model.hourly.map((h) => h.weatherCode).toList(),
          'weather_description': model.hourly
              .map((h) => h.description)
              .toList(),
          'precipitation_probability': model.hourly
              .map((h) => h.precipitationProbability)
              .toList(),
          'rain': model.hourly.map((h) => h.rain).toList(),
          'wind_speed_10m': model.hourly.map((h) => h.windSpeed).toList(),
          'wind_direction_10m': model.hourly
              .map((h) => h.windDirection)
              .toList(),
          'uv_index': model.hourly.map((h) => h.uvIndex).toList(),
          'relative_humidity_2m': model.hourly.map((h) => h.humidity).toList(),
          'visibility': model.hourly.map((h) => h.visibility).toList(),
        },
        'daily': {
          'time': model.daily.map((d) => d.date).toList(),
          'weather_code': model.daily.map((d) => d.weatherCode).toList(),
          'weather_description': model.daily.map((d) => d.description).toList(),
          'temperature_2m_max': model.daily
              .map((d) => d.maxTemperature)
              .toList(),
          'temperature_2m_min': model.daily
              .map((d) => d.minTemperature)
              .toList(),
          'precipitation_sum': model.daily
              .map((d) => d.precipitationSum)
              .toList(),
          'rain_sum': model.daily.map((d) => d.rainSum).toList(),
          'precipitation_probability_max': model.daily
              .map((d) => d.precipitationProbabilityMax)
              .toList(),
          'wind_speed_10m_max': model.daily.map((d) => d.maxWindSpeed).toList(),
          'wind_direction_10m_dominant': model.daily
              .map((d) => d.dominantWindDirection)
              .toList(),
          'uv_index_max': model.daily.map((d) => d.uvIndexMax).toList(),
          'sunrise': model.daily.map((d) => d.sunrise).toList(),
          'sunset': model.daily.map((d) => d.sunset).toList(),
          'visibility_max': model.daily.map((d) => d.visibilityMax).toList(),
        },
        'recommendations': model.recommendations
            .map(
              (recommendation) => {
                'title': recommendation.title,
                'message': recommendation.message,
                'basis': recommendation.basis,
              },
            )
            .toList(),
        'fetched_at': model.lastUpdated.toIso8601String(),
      };

      await _storage.write(_cacheKey, json);
      await _storage.write(
        _cacheTimestampKey,
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WeatherController] Cache save error: $e');
      }
    }
  }

  Future<void> _clearCache() async {
    await _storage.remove(_cacheKey);
    await _storage.remove(_cacheTimestampKey);
  }

  Future<void> _saveLastLocation(WeatherLocation location) async {
    try {
      final json = {
        'latitude': location.latitude,
        'longitude': location.longitude,
        'name': location.name,
        'province': location.province,
        'district': location.district,
        'commune': location.commune,
        'village': location.village,
        'country': location.country,
        'countryCode': location.countryCode,
        'timezone': location.timezone,
        'elevation': location.elevation,
      };
      await _storage.write(_lastLocationKey, json);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WeatherController] Save last location error: $e');
      }
    }
  }

  Future<void> _loadLastLocation() async {
    try {
      final json = _storage.read(_lastLocationKey);
      if (json != null) {
        final map = Map<String, dynamic>.from(json as Map);
        _currentLocation = WeatherLocation(
          latitude: (map['latitude'] as num).toDouble(),
          longitude: (map['longitude'] as num).toDouble(),
          name: map['name'] as String,
          province: map['province'] as String?,
          district: map['district'] as String?,
          commune: map['commune'] as String?,
          village: map['village'] as String?,
          country: map['country'] as String,
          countryCode: map['countryCode'] as String,
          timezone: map['timezone'] as String,
          elevation: (map['elevation'] as num).toInt(),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WeatherController] Load last location error: $e');
      }
    }
  }

  void _updateLocationDisplay(WeatherLocation location) {
    currentLocationName.value = location.displayName;
    currentLocationCoords.value =
        '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}';
  }

  // ============================================================
  // AUTO REFRESH
  // ============================================================

  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(Duration(minutes: _autoRefreshMinutes), (
      _,
    ) {
      if (!isLoading.value && _currentLocation != null) {
        loadWeather(forceRefresh: true);
      }
    });
  }

  // ============================================================
  // GPS LOCATION
  // ============================================================

  Future<void> loadWeatherFromGps() async {
    gpsPermissionDenied.value = false;
    gpsDisabled.value = false;
    isUsingGps.value = true;

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        gpsDisabled.value = true;
        errorMessage.value =
            'Location services are disabled. Please enable GPS in settings.';
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        gpsPermissionDenied.value = true;
        errorMessage.value =
            'Location permission was denied. Please grant permission to use GPS.';
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        gpsPermissionDenied.value = true;
        errorMessage.value =
            'Location permission permanently denied. Please enable it in app settings.';
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      await _loadWeatherForCoordinates(position.latitude, position.longitude);
    } catch (e) {
      errorMessage.value =
          'Unable to get your current location. Please try again.';
      if (kDebugMode) {
        debugPrint('[WeatherController] GPS error: $e');
      }
    }
  }

  Future<void> _loadWeatherForCoordinates(
    double latitude,
    double longitude, {
    String? customName,
  }) async {
    final activeLoad = _loadInProgress;
    if (activeLoad != null) {
      await activeLoad;
      return;
    }

    final request = _fetchWeatherForCoordinates(
      latitude,
      longitude,
      customName: customName,
    );
    final trackedRequest = request.whenComplete(() {
      _loadInProgress = null;
    });
    _loadInProgress = trackedRequest;
    await trackedRequest;
  }

  Future<void> _fetchWeatherForCoordinates(
    double latitude,
    double longitude, {
    String? customName,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      searchErrorMessage.value = '';

      // Try to get location name from reverse geocoding
      LocationSearchResult? locationResult;
      if (customName == null) {
        locationResult = await _weatherService.reverseGeocode(
          latitude: latitude,
          longitude: longitude,
        );
      }

      final location = WeatherLocation(
        latitude: latitude,
        longitude: longitude,
        name: customName ?? locationResult?.name ?? 'Current Location',
        province: locationResult?.admin1,
        district: locationResult?.admin2,
        commune: locationResult?.admin3,
        village: locationResult?.admin4,
        country: locationResult?.country ?? 'Cambodia',
        countryCode: locationResult?.countryCode ?? 'KH',
        timezone: locationResult?.timezone ?? 'Asia/Phnom_Penh',
        elevation: locationResult?.elevation ?? 0,
      );

      _currentLocation = location;
      await _saveLastLocation(location);

      final response = await _weatherService.fetchWeather(
        latitude: latitude,
        longitude: longitude,
        timezone: location.timezone,
        name: location.name,
      );

      final model = WeatherModel.fromBackend(response, location);
      weather.value = model;
      await _saveWeatherToCache(model);

      _updateLocationDisplay(location);
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // CITY SEARCH
  // ============================================================

  Future<void> searchLocations(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.length < 2) {
      searchResults.clear();
      hasSearched.value = false;
      searchErrorMessage.value = '';
      return;
    }

    isSearching.value = true;
    hasSearched.value = false;
    searchErrorMessage.value = '';

    try {
      final results = await _weatherService.searchLocations(
        query: trimmedQuery,
      );
      searchResults.assignAll(results);
      hasSearched.value = true;
    } catch (e) {
      searchErrorMessage.value =
          'Search failed. Check your connection and try again.';
      if (kDebugMode) {
        debugPrint('[WeatherController] Search error: $e');
      }
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> selectLocation(LocationSearchResult result) async {
    isUsingGps.value = false;
    try {
      final selectedLocation = await _weatherService.getPlaceDetails(result);
      await _loadWeatherForCoordinates(
        selectedLocation.latitude,
        selectedLocation.longitude,
        customName: selectedLocation.name,
      );
    } catch (error) {
      errorMessage.value = _getErrorMessage(error);
    } finally {
      searchResults.clear();
      hasSearched.value = false;
    }
  }

  // ============================================================
  // MAIN LOAD METHODS
  // ============================================================

  Future<void> loadWeather({bool forceRefresh = false}) async {
    if (_currentLocation == null) {
      await loadWeatherForFarm(cambodiaLocations.first);
      return;
    }

    if (!forceRefresh && weather.value != null && !weather.value!.fromCache) {
      final age = DateTime.now()
          .difference(weather.value!.lastUpdated)
          .inMinutes;
      if (age < 5) {
        // Data is fresh enough
        return;
      }
    }

    await _loadWeatherForCoordinates(
      _currentLocation!.latitude,
      _currentLocation!.longitude,
    );
  }

  Future<void> refreshWeather() async {
    await loadWeather(forceRefresh: true);
  }

  Future<void> loadWeatherForFarm(WeatherLocation farmLocation) async {
    isUsingGps.value = false;
    await _loadWeatherForCoordinates(
      farmLocation.latitude,
      farmLocation.longitude,
      customName: farmLocation.name,
    );
  }

  // ============================================================
  // PRESET CAMBODIA LOCATIONS
  // ============================================================

  static final List<WeatherLocation> cambodiaLocations = [
    WeatherLocation(
      latitude: 11.56245,
      longitude: 104.91601,
      name: 'Phnom Penh',
      province: 'Phnom Penh',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 10,
    ),
    WeatherLocation(
      latitude: 13.3618,
      longitude: 103.8594,
      name: 'Siem Reap',
      province: 'Siem Reap',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 40,
    ),
    WeatherLocation(
      latitude: 13.1027,
      longitude: 103.1981,
      name: 'Battambang',
      province: 'Battambang',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 18,
    ),
    WeatherLocation(
      latitude: 10.6104,
      longitude: 104.1815,
      name: 'Kampot',
      province: 'Kampot',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 12,
    ),
    WeatherLocation(
      latitude: 11.8251,
      longitude: 105.4622,
      name: 'Kampong Cham',
      province: 'Kampong Cham',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 15,
    ),
    WeatherLocation(
      latitude: 11.5683,
      longitude: 104.9212,
      name: 'Kandal',
      province: 'Kandal',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 8,
    ),
    WeatherLocation(
      latitude: 12.4889,
      longitude: 104.9022,
      name: 'Kampong Thom',
      province: 'Kampong Thom',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 20,
    ),
    WeatherLocation(
      latitude: 13.4585,
      longitude: 105.3194,
      name: 'Preah Vihear',
      province: 'Preah Vihear',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 120,
    ),
    WeatherLocation(
      latitude: 11.6167,
      longitude: 102.9833,
      name: 'Sihanoukville',
      province: 'Preah Sihanouk',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 5,
    ),
    WeatherLocation(
      latitude: 11.9933,
      longitude: 105.4636,
      name: 'Kampong Speu',
      province: 'Kampong Speu',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 40,
    ),
    WeatherLocation(
      latitude: 10.9908,
      longitude: 104.7849,
      name: 'Takeo',
      province: 'Takeo',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 10,
    ),
    WeatherLocation(
      latitude: 11.4868,
      longitude: 105.3253,
      name: 'Prey Veng',
      province: 'Prey Veng',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 10,
    ),
  ];

  Future<void> loadPresetLocation(int index) async {
    if (index >= 0 && index < cambodiaLocations.length) {
      isUsingGps.value = false;
      await loadWeatherForFarm(cambodiaLocations[index]);
    }
  }

  // ============================================================
  // HELPERS
  // ============================================================

  String _getErrorMessage(dynamic error) {
    if (error is ApiException) {
      return error.message;
    }

    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'The server took too long to respond. Please try again.';
        case DioExceptionType.connectionError:
          return 'Unable to connect to the weather service. Check your internet connection.';
        case DioExceptionType.cancel:
          return 'The request was cancelled.';
        default:
          return 'Unable to load weather data. Please try again.';
      }
    }
    return 'An error occurred: ${error.toString()}';
  }

  bool get hasWeather => weather.value != null;
  bool get isFreshData => weather.value?.fromCache != true;
  String get lastUpdatedText {
    if (weather.value == null) return '';
    final diff = DateTime.now().difference(weather.value!.lastUpdated);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) {
      return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    }
    return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
  }

  CurrentWeather? get current => weather.value?.current;
  List<HourlyWeather> get hourly => weather.value?.hourly ?? [];
  List<DailyWeather> get daily => weather.value?.daily ?? [];
  WeatherLocation? get location => _currentLocation;

  // ============================================================
  // WEATHER HELPERS (for backward compatibility)
  // ============================================================

  String get weatherDescription => current?.weatherDescription ?? 'Unknown';
  String get weatherIcon => current?.weatherIcon ?? '🌤️';
  IconData get weatherMaterialIcon =>
      current?.materialIcon ?? Icons.cloud_rounded;
  LinearGradient get weatherGradient =>
      current?.gradient ?? WeatherCodeHelper.gradient(0, true);
}
