import 'package:flutter_test/flutter_test.dart';
import 'package:phum_kasikors/model/weather/weather_model.dart';

void main() {
  final location = WeatherLocation(
    latitude: 11.56245,
    longitude: 104.91601,
    name: 'Phnom Penh',
    province: 'Phnom Penh',
    country: 'Cambodia',
    countryCode: 'KH',
    timezone: 'Asia/Phnom_Penh',
    elevation: 10,
  );

  test('parses backend current, forecast and advisory data', () {
    final weather = WeatherModel.fromBackend({
      'fetched_at': '2026-12-08T16:00:00+07:00',
      'is_stale': true,
      'current': {
        'time': '2026-12-08T16:00:00',
        'temperature_2m': 31.2,
        'apparent_temperature': 34.8,
        'weather_code': 2,
        'weather_description': 'Mostly cloudy',
        'relative_humidity_2m': 70,
        'cloud_cover': 67,
        'wind_speed_10m': 7.2,
        'wind_direction_10m': 135,
        'wind_direction_text': 'SE',
        'pressure_msl': 1007,
        'uv_index': 8.5,
        'precipitation': 0,
        'rain': 0,
        'is_day': true,
      },
      'hourly': {
        'time': ['2026-12-08T16:00:00'],
        'temperature_2m': [31.2],
        'weather_code': [2],
        'weather_description': ['Mostly cloudy'],
        'precipitation_probability': [75],
        'rain': [0],
        'wind_speed_10m': [7.2],
        'wind_direction_10m': [135],
        'uv_index': [8.5],
        'relative_humidity_2m': [70],
        'visibility': [12],
      },
      'daily': {
        'time': ['2026-12-08'],
        'weather_code': [2],
        'weather_description': ['Showers in the afternoon'],
        'temperature_2m_max': [32.8],
        'temperature_2m_min': [26],
        'precipitation_sum': [4],
        'rain_sum': [4],
        'precipitation_probability_max': [70],
        'wind_speed_10m_max': [5.4],
        'wind_direction_10m_dominant': [135],
        'uv_index_max': [9],
        'sunrise': ['2026-12-08T06:07:12'],
        'sunset': ['2026-12-08T17:36:14'],
        'visibility_max': [12],
      },
      'recommendations': [
        {
          'title': 'Rain in the forecast',
          'message': 'Check field drainage.',
          'basis': 'forecast',
        },
      ],
    }, location);

    expect(weather.fromCache, isTrue);
    expect(weather.current.temperature, 31.2);
    expect(weather.current.feelsLike, 34.8);
    expect(weather.current.weatherDescription, 'Mostly cloudy');
    expect(weather.current.cloudCover, 67);
    expect(weather.current.windDirectionText, 'SE');
    expect(weather.hourly.single.precipitationProbability, 75);
    expect(weather.daily.single.weatherDescription, 'Showers in the afternoon');
    expect(weather.daily.single.sunriseTime, '06:07');
    expect(weather.recommendations.single.basis, 'forecast');
  });

  test(
    'keeps provider-omitted metrics unavailable instead of using zeroes',
    () {
      final weather = WeatherModel.fromBackend({
        'is_cached': true,
        'current': {'temperature_2m': 29, 'weather_code': 2},
        'hourly': {
          'time': ['2026-12-08T16:00:00'],
          'temperature_2m': [29],
          'weather_code': [2],
          'precipitation_probability': [null],
        },
        'daily': {
          'time': ['2026-12-08'],
          'temperature_2m_max': [31],
          'temperature_2m_min': [25],
          'weather_code': [2],
        },
      }, location);

      expect(weather.fromCache, isTrue);
      expect(weather.current.humidity, isNull);
      expect(weather.current.feelsLike, isNull);
      expect(weather.current.windSpeed, isNull);
      expect(weather.current.windDirectionText, 'Unavailable');
      expect(weather.hourly.single.precipitationProbability, isNull);
      expect(weather.daily.single.precipitationProbabilityMax, isNull);
      expect(weather.daily.single.sunriseTime, '--:--');
    },
  );
}
