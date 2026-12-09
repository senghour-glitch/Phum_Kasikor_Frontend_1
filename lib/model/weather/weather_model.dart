import 'package:flutter/material.dart';

/// Main weather model containing current, hourly, and daily weather data
class WeatherModel {
  final WeatherLocation location;
  final CurrentWeather current;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;
  final List<WeatherRecommendation> recommendations;
  final DateTime lastUpdated;
  final bool fromCache;

  WeatherModel({
    required this.location,
    required this.current,
    required this.hourly,
    required this.daily,
    this.recommendations = const [],
    required this.lastUpdated,
    this.fromCache = false,
  });

  factory WeatherModel.fromOpenMeteo(
    Map<String, dynamic> json,
    WeatherLocation location,
  ) {
    return WeatherModel.fromBackend(json, location);
  }

  factory WeatherModel.fromBackend(
    Map<String, dynamic> json,
    WeatherLocation location,
  ) {
    final currentJson = json['current'] as Map<String, dynamic>?;
    final hourlyJson = json['hourly'] as Map<String, dynamic>?;
    final dailyJson = json['daily'] as Map<String, dynamic>?;
    final currentUnits = json['current_units'] as Map<String, dynamic>?;
    final hourlyUnits = json['hourly_units'] as Map<String, dynamic>?;
    final dailyUnits = json['daily_units'] as Map<String, dynamic>?;

    final current = CurrentWeather.fromJson(
      currentJson ?? {},
      currentUnits ?? {},
    );

    final hourly = _parseHourly(hourlyJson ?? {}, hourlyUnits ?? {});
    final daily = _parseDaily(dailyJson ?? {}, dailyUnits ?? {});

    return WeatherModel(
      location: location,
      current: current,
      hourly: hourly,
      daily: daily,
      recommendations: (json['recommendations'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(WeatherRecommendation.fromJson)
          .toList(),
      lastUpdated:
          DateTime.tryParse(json['fetched_at']?.toString() ?? '') ??
          DateTime.now(),
      fromCache: json['is_cached'] == true || json['is_stale'] == true,
    );
  }

  static List<HourlyWeather> _parseHourly(
    Map<String, dynamic> json,
    Map<String, dynamic> units,
  ) {
    final times = _toStringList(json['time']);
    if (times.isEmpty) return [];

    final count = times.length;
    final temps = _toNullableDoubleList(json['temperature_2m']);
    final weatherCodes = _toNullableIntList(json['weather_code']);
    final descriptions = _toStringList(json['weather_description']);
    final precipProbs = _toNullableIntList(json['precipitation_probability']);
    final rain = _toNullableDoubleList(json['rain']);
    final windSpeeds = _toNullableDoubleList(json['wind_speed_10m']);
    final windDirs = _toNullableIntList(json['wind_direction_10m']);
    final uvIndex = _toNullableDoubleList(json['uv_index']);
    final humidity = _toNullableIntList(json['relative_humidity_2m']);
    final visibility = _toNullableDoubleList(json['visibility']);

    final forecasts = <HourlyWeather>[];
    for (var index = 0; index < count; index++) {
      final temperature = _at(temps, index);
      final weatherCode = _at(weatherCodes, index);
      if (temperature == null ||
          weatherCode == null ||
          DateTime.tryParse(times[index]) == null) {
        continue;
      }

      forecasts.add(
        HourlyWeather(
          time: times[index],
          temperature: temperature,
          weatherCode: weatherCode,
          description: index < descriptions.length ? descriptions[index] : '',
          precipitationProbability: _at(precipProbs, index),
          rain: _at(rain, index),
          windSpeed: _at(windSpeeds, index),
          windDirection: _at(windDirs, index),
          uvIndex: _at(uvIndex, index),
          humidity: _at(humidity, index),
          visibility: _at(visibility, index),
        ),
      );
    }

    return forecasts;
  }

  static List<DailyWeather> _parseDaily(
    Map<String, dynamic> json,
    Map<String, dynamic> units,
  ) {
    final times = _toStringList(json['time']);
    if (times.isEmpty) return [];

    final count = times.length;
    final weatherCodes = _toIntList(json['weather_code']);
    final descriptions = _toStringList(json['weather_description']);
    final maxTemps = _toNullableDoubleList(json['temperature_2m_max']);
    final minTemps = _toNullableDoubleList(json['temperature_2m_min']);
    final precipSums = _toNullableDoubleList(json['precipitation_sum']);
    final rainSums = _toNullableDoubleList(json['rain_sum']);
    final precipProbs = _toNullableIntList(
      json['precipitation_probability_max'],
    );
    final maxWinds = _toNullableDoubleList(json['wind_speed_10m_max']);
    final dominantWindDirs = _toNullableIntList(
      json['wind_direction_10m_dominant'],
    );
    final uvIndexMax = _toNullableDoubleList(json['uv_index_max']);
    final sunrises = _toStringList(json['sunrise']);
    final sunsets = _toStringList(json['sunset']);
    final visibilityMax = _toNullableDoubleList(json['visibility_max']);

    final forecasts = <DailyWeather>[];
    for (var index = 0; index < count; index++) {
      final weatherCode = _at(weatherCodes, index);
      final maxTemperature = _at(maxTemps, index);
      final minTemperature = _at(minTemps, index);
      if (weatherCode == null ||
          maxTemperature == null ||
          minTemperature == null ||
          DateTime.tryParse(times[index]) == null) {
        continue;
      }

      forecasts.add(
        DailyWeather(
          date: times[index],
          weatherCode: weatherCode,
          description: index < descriptions.length ? descriptions[index] : '',
          maxTemperature: maxTemperature,
          minTemperature: minTemperature,
          precipitationSum: _at(precipSums, index),
          rainSum: _at(rainSums, index),
          precipitationProbabilityMax: _at(precipProbs, index),
          maxWindSpeed: _at(maxWinds, index),
          dominantWindDirection: _at(dominantWindDirs, index),
          uvIndexMax: _at(uvIndexMax, index),
          sunrise: index < sunrises.length ? sunrises[index] : '',
          sunset: index < sunsets.length ? sunsets[index] : '',
          visibilityMax: _at(visibilityMax, index),
        ),
      );
    }

    return forecasts;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is! List) return <String>[];
    return value.map((item) => item?.toString() ?? '').toList();
  }

  static List<int> _toIntList(dynamic value) {
    if (value is! List) return <int>[];
    return value.map((item) {
      if (item is num) return item.toInt();
      return int.tryParse(item?.toString() ?? '') ?? 0;
    }).toList();
  }

  static List<double?> _toNullableDoubleList(dynamic value) {
    if (value is! List) return <double?>[];
    return value.map((item) {
      if (item is num) return item.toDouble();
      return double.tryParse(item?.toString() ?? '');
    }).toList();
  }

  static List<int?> _toNullableIntList(dynamic value) {
    if (value is! List) return <int?>[];
    return value.map((item) {
      if (item is num) return item.toInt();
      return int.tryParse(item?.toString() ?? '');
    }).toList();
  }

  static T? _at<T>(List<T?> values, int index) {
    return index < values.length ? values[index] : null;
  }

  /// Creates a copy with updated lastUpdated timestamp
  WeatherModel copyWith({
    WeatherLocation? location,
    CurrentWeather? current,
    List<HourlyWeather>? hourly,
    List<DailyWeather>? daily,
    List<WeatherRecommendation>? recommendations,
    DateTime? lastUpdated,
    bool? fromCache,
  }) {
    return WeatherModel(
      location: location ?? this.location,
      current: current ?? this.current,
      hourly: hourly ?? this.hourly,
      daily: daily ?? this.daily,
      recommendations: recommendations ?? this.recommendations,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      fromCache: fromCache ?? this.fromCache,
    );
  }
}

/// Location information for weather
class WeatherLocation {
  final double latitude;
  final double longitude;
  final String name;
  final String? province;
  final String? district;
  final String? commune;
  final String? village;
  final String country;
  final String countryCode;
  final String timezone;
  final int elevation;

  WeatherLocation({
    required this.latitude,
    required this.longitude,
    required this.name,
    this.province,
    this.district,
    this.commune,
    this.village,
    required this.country,
    required this.countryCode,
    required this.timezone,
    required this.elevation,
  });

  factory WeatherLocation.fromSearchResult(LocationSearchResult result) {
    return WeatherLocation(
      latitude: result.latitude,
      longitude: result.longitude,
      name: result.name,
      province: result.admin1,
      district: result.admin2,
      commune: result.admin3,
      village: result.admin4,
      country: result.country,
      countryCode: result.countryCode,
      timezone: result.timezone,
      elevation: result.elevation,
    );
  }

  factory WeatherLocation.fromFarm(dynamic farm) {
    if (farm is Map) {
      final map = Map<String, dynamic>.from(farm);
      return WeatherLocation(
        latitude: (map['latitude'] as num?)?.toDouble() ?? 11.56245,
        longitude: (map['longitude'] as num?)?.toDouble() ?? 104.91601,
        name: map['name']?.toString() ?? 'My Farm',
        province: map['province']?.toString(),
        district: map['district']?.toString(),
        commune: map['commune']?.toString(),
        village: map['village']?.toString(),
        country: 'Cambodia',
        countryCode: 'KH',
        timezone: 'Asia/Phnom_Penh',
        elevation: 0,
      );
    }
    // Default to Phnom Penh
    return WeatherLocation(
      latitude: 11.56245,
      longitude: 104.91601,
      name: 'Phnom Penh',
      province: 'Phnom Penh',
      country: 'Cambodia',
      countryCode: 'KH',
      timezone: 'Asia/Phnom_Penh',
      elevation: 10,
    );
  }

  String get displayName {
    final parts = <String>[
      name,
      if (province?.isNotEmpty == true) province!,
      if (district?.isNotEmpty == true) district!,
      country,
    ];
    return parts.join(', ');
  }

  String get shortName {
    return name;
  }
}

/// Current weather conditions
class CurrentWeather {
  final DateTime time;
  final double temperature;
  final double? feelsLike;
  final int weatherCode;
  final int? humidity;
  final int? cloudCover;
  final double? windSpeed;
  final int? windDirection;
  final String? windDirectionLabel;
  final double? pressure;
  final double? surfacePressure;
  final double? visibility;
  final double? uvIndex;
  final double? precipitation;
  final double? rain;
  final bool isDay;
  final String description;

  CurrentWeather({
    required this.time,
    required this.temperature,
    required this.feelsLike,
    required this.weatherCode,
    required this.humidity,
    this.cloudCover = 0,
    required this.windSpeed,
    required this.windDirection,
    this.windDirectionLabel,
    required this.pressure,
    required this.surfacePressure,
    required this.visibility,
    required this.uvIndex,
    required this.precipitation,
    required this.rain,
    required this.isDay,
    this.description = '',
  });

  factory CurrentWeather.fromJson(
    Map<String, dynamic> json,
    Map<String, dynamic> units,
  ) {
    final isDay = json['is_day'];

    return CurrentWeather(
      time: DateTime.tryParse(json['time']?.toString() ?? '') ?? DateTime.now(),
      temperature: _toDouble(json['temperature_2m']),
      feelsLike: _toNullableDouble(json['apparent_temperature']),
      weatherCode: _toInt(json['weather_code']),
      humidity: _toNullableInt(json['relative_humidity_2m']),
      cloudCover: _toNullableInt(json['cloud_cover']),
      windSpeed: _toNullableDouble(json['wind_speed_10m']),
      windDirection: _toNullableInt(json['wind_direction_10m']),
      windDirectionLabel: json['wind_direction_text']?.toString(),
      pressure: _toNullableDouble(json['pressure_msl']),
      surfacePressure: _toNullableDouble(json['surface_pressure']),
      visibility: _toNullableDouble(json['visibility']) == null
          ? null
          : _toNullableDouble(json['visibility'])! / 1000,
      uvIndex: _toNullableDouble(json['uv_index']),
      precipitation: _toNullableDouble(json['precipitation']),
      rain: _toNullableDouble(json['rain']),
      isDay: isDay is bool ? isDay : (isDay as num?)?.toInt() == 1,
      description: json['weather_description']?.toString() ?? '',
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double? _toNullableDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static int? _toNullableInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  String get windDirectionText {
    if (windDirectionLabel?.isNotEmpty == true) return windDirectionLabel!;
    if (windDirection == null) return 'Unavailable';
    const directions = [
      'N',
      'NNE',
      'NE',
      'ENE',
      'E',
      'ESE',
      'SE',
      'SSE',
      'S',
      'SSW',
      'SW',
      'WSW',
      'W',
      'WNW',
      'NW',
      'NNW',
    ];
    final direction = windDirection!;
    final index = ((direction + 11.25) / 22.5).floor() % 16;
    return directions[index];
  }

  String get weatherDescription {
    return description.isNotEmpty
        ? description
        : WeatherCodeHelper.description(weatherCode);
  }

  String get weatherIcon {
    return WeatherCodeHelper.icon(weatherCode);
  }

  IconData get materialIcon {
    return WeatherCodeHelper.materialIcon(weatherCode);
  }

  LinearGradient get gradient {
    return WeatherCodeHelper.gradient(weatherCode, isDay);
  }
}

/// Hourly weather forecast
class HourlyWeather {
  final String time;
  final double temperature;
  final int weatherCode;
  final String description;
  final int? precipitationProbability;
  final double? rain;
  final double? windSpeed;
  final int? windDirection;
  final double? uvIndex;
  final int? humidity;
  final double? visibility;

  HourlyWeather({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    this.description = '',
    required this.precipitationProbability,
    required this.rain,
    required this.windSpeed,
    required this.windDirection,
    required this.uvIndex,
    required this.humidity,
    required this.visibility,
  });

  DateTime get dateTime {
    return DateTime.tryParse(time) ?? DateTime.now();
  }

  String get hourFormat {
    final dt = dateTime;
    return '${dt.hour.toString().padLeft(2, '0')}:00';
  }

  String get weatherIcon {
    return WeatherCodeHelper.icon(weatherCode);
  }

  String get weatherDescription {
    return description.isNotEmpty
        ? description
        : WeatherCodeHelper.description(weatherCode);
  }
}

/// Daily weather forecast
class DailyWeather {
  final String date;
  final int weatherCode;
  final String description;
  final double maxTemperature;
  final double minTemperature;
  final double? precipitationSum;
  final double? rainSum;
  final int? precipitationProbabilityMax;
  final double? maxWindSpeed;
  final int? dominantWindDirection;
  final double? uvIndexMax;
  final String sunrise;
  final String sunset;
  final double? visibilityMax;

  DailyWeather({
    required this.date,
    required this.weatherCode,
    this.description = '',
    required this.maxTemperature,
    required this.minTemperature,
    required this.precipitationSum,
    required this.rainSum,
    required this.precipitationProbabilityMax,
    required this.maxWindSpeed,
    required this.dominantWindDirection,
    required this.uvIndexMax,
    required this.sunrise,
    required this.sunset,
    required this.visibilityMax,
  });

  DateTime get dateTime {
    return DateTime.tryParse(date) ?? DateTime.now();
  }

  String get dayName {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[dateTime.weekday - 1];
  }

  String get formattedDate {
    return '${dateTime.day}/${dateTime.month}';
  }

  String get weatherIcon {
    return WeatherCodeHelper.icon(weatherCode);
  }

  String get weatherDescription {
    return description.isNotEmpty
        ? description
        : WeatherCodeHelper.description(weatherCode);
  }

  String get sunriseTime {
    if (sunrise.isEmpty) return '--:--';
    try {
      final dt = DateTime.parse(sunrise);
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '--:--';
    }
  }

  String get sunsetTime {
    if (sunset.isEmpty) return '--:--';
    try {
      final dt = DateTime.parse(sunset);
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '--:--';
    }
  }

  String get windDirectionText {
    if (dominantWindDirection == null) return 'Unavailable';
    const directions = [
      'N',
      'NNE',
      'NE',
      'ENE',
      'E',
      'ESE',
      'SE',
      'SSE',
      'S',
      'SSW',
      'SW',
      'WSW',
      'W',
      'WNW',
      'NW',
      'NNW',
    ];
    final direction = dominantWindDirection!;
    final index = ((direction + 11.25) / 22.5).floor() % 16;
    return directions[index];
  }
}

class WeatherRecommendation {
  final String title;
  final String message;
  final String basis;

  const WeatherRecommendation({
    required this.title,
    required this.message,
    required this.basis,
  });

  factory WeatherRecommendation.fromJson(Map<String, dynamic> json) {
    return WeatherRecommendation(
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      basis: json['basis']?.toString() ?? '',
    );
  }
}

/// Helper class for weather code mappings
class WeatherCodeHelper {
  static String description(int code) {
    if (code == 0) return 'Clear sky';
    if (code <= 2) return 'Partly cloudy';
    if (code == 3) return 'Overcast';
    if (code <= 48) return 'Fog';
    if (code <= 57) return 'Drizzle';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain showers';
    if (code <= 86) return 'Snow showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  static String icon(int code) {
    if (code == 0) return '☀️';
    if (code <= 2) return '🌤️';
    if (code == 3) return '☁️';
    if (code <= 48) return '🌫️';
    if (code <= 57) return '🌦️';
    if (code <= 67) return '🌧️';
    if (code <= 77) return '❄️';
    if (code <= 82) return '🌧️';
    if (code <= 86) return '🌨️';
    if (code <= 99) return '⛈️';
    return '🌤️';
  }

  static IconData materialIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 2) return Icons.cloud_queue_rounded;
    if (code == 3) return Icons.cloud_rounded;
    if (code <= 48) return Icons.foggy;
    if (code <= 57) return Icons.grain_rounded;
    if (code <= 67) return Icons.water_drop_rounded;
    if (code <= 77) return Icons.ac_unit_rounded;
    if (code <= 82) return Icons.thunderstorm_rounded;
    if (code <= 86) return Icons.ac_unit_rounded;
    if (code <= 99) return Icons.flash_on_rounded;
    return Icons.cloud_rounded;
  }

  static LinearGradient gradient(int code, bool isDay) {
    if (!isDay) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
      );
    }

    if (code >= 95) {
      // Thunderstorm
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2C3E50), Color(0xFF4A4E69), Color(0xFF22223B)],
      );
    }

    if (code >= 61) {
      // Rain
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1E3C72), Color(0xFF2A5298), Color(0xFF0F2027)],
      );
    }

    if (code >= 51) {
      // Drizzle
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4A90D9), Color(0xFF5DADE2), Color(0xFF85C1E9)],
      );
    }

    if (code >= 45) {
      // Fog
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF757F9A), Color(0xFFD7DDE8), Color(0xFFB0BEC5)],
      );
    }

    if (code >= 1) {
      // Partly cloudy
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4A90D9), Color(0xFF5DADE2), Color(0xFF85C1E9)],
      );
    }

    // Clear sky
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF16A34A), Color(0xFF22C55E), Color(0xFF4ADE80)],
    );
  }

  static LinearGradient accentGradient(int code) {
    if (code >= 95) {
      return const LinearGradient(
        colors: [Color(0xFF6B48FF), Color(0xFF9B59B6)],
      );
    }
    if (code >= 61) {
      return const LinearGradient(
        colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
      );
    }
    if (code >= 51) {
      return const LinearGradient(
        colors: [Color(0xFF5DADE2), Color(0xFF3498DB)],
      );
    }
    if (code >= 45) {
      return const LinearGradient(
        colors: [Color(0xFF90A4AE), Color(0xFF78909C)],
      );
    }
    if (code >= 1) {
      return const LinearGradient(
        colors: [Color(0xFF42A5F5), Color(0xFF26A69A)],
      );
    }
    return const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF43A047)]);
  }
}

/// Location search result from geocoding API
class LocationSearchResult {
  final int id;
  final String? placeId;
  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String countryCode;
  final String? admin1; // Province/State
  final String? admin2; // District
  final String? admin3; // Commune
  final String? admin4; // Village
  final String timezone;
  final int population;
  final int elevation;
  final String featureCode;

  LocationSearchResult({
    required this.id,
    this.placeId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.country,
    required this.countryCode,
    this.admin1,
    this.admin2,
    this.admin3,
    this.admin4,
    required this.timezone,
    required this.population,
    required this.elevation,
    required this.featureCode,
  });

  factory LocationSearchResult.fromJson(Map<String, dynamic> json) {
    return LocationSearchResult(
      id: (json['id'] as num?)?.toInt() ?? 0,
      placeId: json['place_id']?.toString(),
      name:
          json['name']?.toString() ??
          json['primary_text']?.toString() ??
          json['formatted_address']?.toString() ??
          '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      country: json['country']?.toString() ?? 'Cambodia',
      countryCode: json['country_code']?.toString() ?? 'KH',
      admin1: json['admin1']?.toString() ?? json['province']?.toString(),
      admin2: json['admin2']?.toString() ?? json['district']?.toString(),
      admin3: json['admin3']?.toString() ?? json['commune']?.toString(),
      admin4: json['admin4']?.toString() ?? json['village']?.toString(),
      timezone: json['timezone']?.toString() ?? 'Asia/Phnom_Penh',
      population: (json['population'] as num?)?.toInt() ?? 0,
      elevation: (json['elevation'] as num?)?.toInt() ?? 0,
      featureCode: json['feature_code']?.toString() ?? '',
    );
  }

  String get displayName {
    final parts = <String>[
      name,
      if (admin4?.isNotEmpty == true) admin4!,
      if (admin3?.isNotEmpty == true) admin3!,
      if (admin2?.isNotEmpty == true) admin2!,
      if (admin1?.isNotEmpty == true) admin1!,
      country,
    ];
    return parts.join(', ');
  }

  String get shortDisplayName {
    final parts = <String>[
      name,
      if (admin1?.isNotEmpty == true) admin1!,
      country,
    ];
    return parts.join(', ');
  }
}

/// Request model for location-based weather
class LocationWeatherRequest {
  final double latitude;
  final double longitude;
  final String? name;

  LocationWeatherRequest({
    required this.latitude,
    required this.longitude,
    this.name,
  });
}
