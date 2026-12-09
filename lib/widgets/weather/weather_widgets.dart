import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:phum_kasikors/controller/farmer/weather_controller.dart';
import 'package:phum_kasikors/model/weather/weather_model.dart';

/// Reusable widget for displaying current weather card with gradient background
class CurrentWeatherCard extends StatelessWidget {
  final WeatherController controller;
  final VoidCallback? onTap;

  const CurrentWeatherCard({required this.controller, this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = controller.current;
      if (current == null) return const SizedBox.shrink();

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
        decoration: BoxDecoration(
          gradient: current.gradient,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: WeatherCodeHelper.accentGradient(
                current.weatherCode,
              ).colors.first.withValues(alpha: 0.3),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(32),
            child: Stack(
              children: [
                // Decorative circles
                Positioned(
                  right: -30,
                  top: -40,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: -60,
                  bottom: -80,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                current.isDay
                                    ? Icons.wb_sunny_outlined
                                    : Icons.nightlight_round,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                current.isDay ? 'Daytime' : 'Nighttime',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (controller.lastUpdatedText.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              'Updated ${controller.lastUpdatedText}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Main temperature display
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          current.weatherIcon,
                          style: const TextStyle(fontSize: 80),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    current.temperature.toStringAsFixed(0),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 68,
                                      height: 0.95,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: Text(
                                      '°C',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                current.weatherDescription,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.thermostat_rounded,
                                    color: Colors.white.withValues(alpha: 0.8),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    current.feelsLike == null
                                        ? 'Feels-like unavailable'
                                        : 'Feels like ${current.feelsLike!.toStringAsFixed(0)}°C',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Divider
                    Container(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.15),
                    ),

                    const SizedBox(height: 16),

                    // Quick metrics row
                    Row(
                      children: [
                        _WeatherMetric(
                          icon: Icons.water_drop_rounded,
                          label: 'Humidity',
                          value: current.humidity == null
                              ? 'Unavailable'
                              : '${current.humidity}%',
                          color: Colors.white,
                        ),
                        _WeatherMetric(
                          icon: Icons.air_rounded,
                          label: 'Wind',
                          value: current.windSpeed == null
                              ? 'Unavailable'
                              : '${current.windSpeed!.toStringAsFixed(0)} km/h',
                          color: Colors.white,
                          suffix: current.windDirectionText,
                        ),
                        _WeatherMetric(
                          icon: Icons.compress_rounded,
                          label: 'Pressure',
                          value: current.pressure == null
                              ? 'Unavailable'
                              : '${current.pressure!.toStringAsFixed(0)} hPa',
                          color: Colors.white,
                        ),
                        _WeatherMetric(
                          icon: Icons.visibility_rounded,
                          label: 'Visibility',
                          value: current.visibility == null
                              ? 'Unavailable'
                              : '${current.visibility!.toStringAsFixed(1)} km',
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _WeatherMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? suffix;

  const _WeatherMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color.withValues(alpha: 0.85), size: 20),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (suffix != null) ...[
                const SizedBox(width: 3),
                Text(
                  suffix!,
                  style: TextStyle(
                    color: color.withValues(alpha: 0.7),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Hourly forecast horizontal scrolling widget
class HourlyForecastWidget extends StatelessWidget {
  final WeatherController controller;
  final int hoursToShow;

  const HourlyForecastWidget({
    required this.controller,
    this.hoursToShow = 24,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hourly = controller.hourly;
      if (hourly.isEmpty) return const SizedBox.shrink();

      final now = DateTime.now();
      final filtered = hourly
          .where(
            (h) => h.dateTime.isAfter(now.subtract(const Duration(hours: 1))),
          )
          .take(hoursToShow)
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.access_time_rounded,
            title: 'Hourly Forecast',
            subtitle: 'Next ${filtered.length} hours',
            action: TextButton(
              onPressed: () => _showFullHourlyDialog(context, hourly),
              child: const Text('View All'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final hour = filtered[index];
                final isNow = index == 0;
                return _HourlyCard(hour: hour, isNow: isNow);
              },
            ),
          ),
        ],
      );
    });
  }

  void _showFullHourlyDialog(BuildContext context, List<HourlyWeather> hourly) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FullHourlySheet(hourly: hourly),
    );
  }
}

class _HourlyCard extends StatelessWidget {
  final HourlyWeather hour;
  final bool isNow;

  const _HourlyCard({required this.hour, required this.isNow});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isNow
        ? (isDark ? const Color(0xFF1E3A5F) : const Color(0xFFE8F4FD))
        : (isDark ? const Color(0xFF1E2A3A) : Colors.white);

    final borderColor = isNow
        ? const Color(0xFF3498DB)
        : (isDark ? const Color(0xFF2A3F54) : const Color(0xFFE8ECEF));

    final textColor = isNow
        ? const Color(0xFF3498DB)
        : (isDark ? Colors.white : const Color(0xFF263238));

    return Container(
      width: 76,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: isNow ? 2 : 1),
        boxShadow: !isNow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isNow ? 'Now' : hour.hourFormat,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: isNow ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          Text(hour.weatherIcon, style: const TextStyle(fontSize: 28)),
          Column(
            children: [
              Text(
                '${hour.temperature.toStringAsFixed(0)}°',
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.water_drop_rounded,
                    size: 10,
                    color: textColor.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    hour.precipitationProbability == null
                        ? '--'
                        : '${hour.precipitationProbability}%',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.7),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FullHourlySheet extends StatelessWidget {
  final List<HourlyWeather> hourly;

  const _FullHourlySheet({required this.hourly});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  '24-Hour Forecast',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF263238),
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: hourly.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final hour = hourly[index];
                return _FullHourlyRow(hour: hour, isNow: index == 0);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FullHourlyRow extends StatelessWidget {
  final HourlyWeather hour;
  final bool isNow;

  const _FullHourlyRow({required this.hour, required this.isNow});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF263238);
    final subTextColor = isDark ? Colors.white70 : const Color(0xFF78909C);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isNow
            ? const Color(0xFFE8F4FD).withValues(alpha: isDark ? 0.3 : 1.0)
            : (isDark ? const Color(0xFF1E2A3A) : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isNow
              ? const Color(0xFF3498DB)
              : (isDark ? const Color(0xFF2A3F54) : const Color(0xFFE8ECEF)),
          width: isNow ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 55,
            child: Text(
              isNow ? 'Now' : hour.hourFormat,
              style: TextStyle(
                color: isNow ? const Color(0xFF3498DB) : textColor,
                fontSize: 14,
                fontWeight: isNow ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          Text(hour.weatherIcon, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hour.weatherDescription,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.thermostat_rounded,
                      size: 13,
                      color: subTextColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${hour.temperature.toStringAsFixed(0)}°C',
                      style: TextStyle(color: subTextColor, fontSize: 12),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.water_drop_rounded,
                      size: 13,
                      color: subTextColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hour.precipitationProbability == null
                          ? 'Rain chance unavailable'
                          : '${hour.precipitationProbability}% rain',
                      style: TextStyle(color: subTextColor, fontSize: 12),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.air_rounded, size: 13, color: subTextColor),
                    const SizedBox(width: 4),
                    Text(
                      hour.windSpeed == null
                          ? 'Wind unavailable'
                          : '${hour.windSpeed!.toStringAsFixed(0)} km/h',
                      style: TextStyle(color: subTextColor, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Weekly/Daily forecast widget
class WeeklyForecastWidget extends StatelessWidget {
  final WeatherController controller;

  const WeeklyForecastWidget({required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final daily = controller.daily;
      if (daily.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.calendar_month_rounded,
            title: '7-Day Forecast',
            subtitle: 'Plan your week ahead',
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daily.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final day = daily[index];
              final isToday = index == 0;
              return _DailyForecastCard(day: day, isToday: isToday);
            },
          ),
        ],
      );
    });
  }
}

class _DailyForecastCard extends StatelessWidget {
  final DailyWeather day;
  final bool isToday;

  const _DailyForecastCard({required this.day, required this.isToday});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isToday
        ? const Color(0xFFE8F4FD).withValues(alpha: isDark ? 0.3 : 1.0)
        : (isDark ? const Color(0xFF1E2A3A) : Colors.white);
    final borderColor = isToday
        ? const Color(0xFF3498DB)
        : (isDark ? const Color(0xFF2A3F54) : const Color(0xFFE8ECEF));
    final textColor = isDark ? Colors.white : const Color(0xFF263238);
    final subTextColor = isDark ? Colors.white70 : const Color(0xFF78909C);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: isToday ? 2 : 1),
        boxShadow: !isToday
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Day info
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isToday ? 'Today' : day.dayName,
                      style: TextStyle(
                        color: isToday ? const Color(0xFF3498DB) : textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3498DB),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'TODAY',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  day.formattedDate,
                  style: TextStyle(color: subTextColor, fontSize: 11),
                ),
              ],
            ),
          ),
          // Weather icon
          Text(day.weatherIcon, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 12),
          // Rain probability
          Column(
            children: [
              Row(
                children: [
                  Icon(Icons.water_drop_rounded, size: 14, color: subTextColor),
                  const SizedBox(width: 4),
                  Text(
                    day.precipitationProbabilityMax == null
                        ? '--'
                        : '${day.precipitationProbabilityMax}%',
                    style: TextStyle(
                      color: subTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                day.weatherDescription,
                style: TextStyle(color: subTextColor, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Temperatures
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${day.maxTemperature.toStringAsFixed(0)}°',
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${day.minTemperature.toStringAsFixed(0)}°',
                style: TextStyle(
                  color: subTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Weather details grid widget
class WeatherDetailsWidget extends StatelessWidget {
  final WeatherController controller;

  const WeatherDetailsWidget({required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = controller.current;
      final today = controller.daily.isNotEmpty ? controller.daily.first : null;
      if (current == null) return const SizedBox.shrink();

      final isDark = Theme.of(context).brightness == Brightness.dark;
      final cardColor = isDark ? const Color(0xFF1E2A3A) : Colors.white;
      final borderColor = isDark
          ? const Color(0xFF2A3F54)
          : const Color(0xFFE8ECEF);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.dashboard_rounded,
            title: 'Weather Details',
            subtitle: 'Comprehensive conditions',
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _DetailCard(
                icon: Icons.thermostat_rounded,
                iconColor: const Color(0xFFE65100),
                background: const Color(0xFFFFF3E0),
                title: 'Temperature',
                value: '${current.temperature.toStringAsFixed(0)}°C',
                subtitle: current.feelsLike == null
                    ? 'Feels-like unavailable'
                    : 'Feels like ${current.feelsLike!.toStringAsFixed(0)}°C',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.water_drop_rounded,
                iconColor: const Color(0xFF0277BD),
                background: const Color(0xFFE1F5FE),
                title: 'Humidity',
                value: current.humidity == null
                    ? 'Unavailable'
                    : '${current.humidity}%',
                subtitle: 'Relative humidity',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.grain_rounded,
                iconColor: const Color(0xFF0288D1),
                background: const Color(0xFFE1F5FE),
                title: 'Rainfall',
                value: current.rain == null
                    ? 'Unavailable'
                    : '${current.rain!.toStringAsFixed(1)} mm',
                subtitle: 'Current precipitation',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.cloud_rounded,
                iconColor: const Color(0xFF546E7A),
                background: const Color(0xFFECEFF1),
                title: 'Cloud cover',
                value: current.cloudCover == null
                    ? 'Unavailable'
                    : '${current.cloudCover}%',
                subtitle: 'Sky covered by clouds',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.air_rounded,
                iconColor: const Color(0xFF6A1B9A),
                background: const Color(0xFFF3E5F5),
                title: 'Wind',
                value: current.windSpeed == null
                    ? 'Unavailable'
                    : '${current.windSpeed!.toStringAsFixed(0)} km/h',
                subtitle: current.windDirection == null
                    ? current.windDirectionText
                    : '${current.windDirectionText} (${current.windDirection}°)',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.compress_rounded,
                iconColor: const Color(0xFF2E7D32),
                background: const Color(0xFFE8F5E9),
                title: 'Pressure',
                value: current.pressure == null
                    ? 'Unavailable'
                    : '${current.pressure!.toStringAsFixed(0)} hPa',
                subtitle: 'Atmospheric',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.wb_sunny_rounded,
                iconColor: const Color(0xFFF57F17),
                background: const Color(0xFFFFF8E1),
                title: 'UV Index',
                value: current.uvIndex == null
                    ? 'Unavailable'
                    : current.uvIndex!.toStringAsFixed(1),
                subtitle: current.uvIndex == null
                    ? 'Not included in current data'
                    : _uvDescription(current.uvIndex!),
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.visibility_rounded,
                iconColor: const Color(0xFF455A64),
                background: const Color(0xFFECEFF1),
                title: 'Visibility',
                value: current.visibility == null
                    ? 'Unavailable'
                    : '${current.visibility!.toStringAsFixed(1)} km',
                subtitle: 'Clear visibility',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.wb_twilight_rounded,
                iconColor: const Color(0xFF5C6BC0),
                background: const Color(0xFFE8EAF6),
                title: 'Sunrise',
                value: today?.sunriseTime ?? '--:--',
                subtitle: 'Today',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              _DetailCard(
                icon: Icons.nights_stay_rounded,
                iconColor: const Color(0xFF7B1FA2),
                background: const Color(0xFFF3E5F5),
                title: 'Sunset',
                value: today?.sunsetTime ?? '--:--',
                subtitle: 'Today',
                cardColor: cardColor,
                borderColor: borderColor,
              ),
            ],
          ),
        ],
      );
    });
  }

  String _uvDescription(double uvIndex) {
    if (uvIndex < 3) return 'Low';
    if (uvIndex < 6) return 'Moderate';
    if (uvIndex < 8) return 'High';
    if (uvIndex < 11) return 'Very High';
    return 'Extreme';
  }
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color background;
  final String title;
  final String value;
  final String subtitle;
  final Color cardColor;
  final Color borderColor;

  const _DetailCard({
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.cardColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const Spacer(),
            ],
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              color: iconColor.withValues(alpha: 0.8),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: iconColor.withValues(alpha: 0.6),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

/// Temperature chart widget using fl_chart
class TemperatureChartWidget extends StatelessWidget {
  final WeatherController controller;
  final bool showHourly;

  const TemperatureChartWidget({
    required this.controller,
    this.showHourly = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (showHourly && controller.hourly.isNotEmpty) {
        return _HourlyTemperatureChart(
          hourly: controller.hourly.take(24).toList(),
        );
      } else if (controller.daily.isNotEmpty) {
        return _DailyTemperatureChart(daily: controller.daily);
      }
      return const SizedBox.shrink();
    });
  }
}

class _HourlyTemperatureChart extends StatelessWidget {
  final List<HourlyWeather> hourly;

  const _HourlyTemperatureChart({required this.hourly});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gridColor = isDark ? Colors.white12 : Colors.black12;
    final textColor = isDark ? Colors.white70 : const Color(0xFF78909C);
    final primaryColor = const Color(0xFF16A34A);

    final spots = hourly.asMap().entries.map((entry) {
      final index = entry.key.toDouble();
      final temp = entry.value.temperature;
      return FlSpot(index, temp);
    }).toList();

    final minTemp = hourly
        .map((h) => h.temperature)
        .reduce((a, b) => a < b ? a : b);
    final maxTemp = hourly
        .map((h) => h.temperature)
        .reduce((a, b) => a > b ? a : b);
    final range = maxTemp - minTemp;
    final padding = range > 0 ? range * 0.15 : 2.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.show_chart_rounded,
          title: 'Temperature Trend',
          subtitle: 'Next 24 hours',
        ),
        const SizedBox(height: 12),
        Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2A3A) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: gridColor),
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: (maxTemp - minTemp) / 4,
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: gridColor, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 3,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 &&
                          index < hourly.length &&
                          index % 3 == 0) {
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            hourly[index].hourFormat,
                            style: TextStyle(color: textColor, fontSize: 10),
                          ),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: (maxTemp - minTemp) / 4,
                    getTitlesWidget: (value, meta) {
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          '${value.toStringAsFixed(0)}°',
                          style: TextStyle(color: textColor, fontSize: 10),
                        ),
                      );
                    },
                    reservedSize: 36,
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (hourly.length - 1).toDouble(),
              minY: minTemp - padding,
              maxY: maxTemp + padding,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  gradient: LinearGradient(
                    colors: [primaryColor, primaryColor.withValues(alpha: 0.6)],
                  ),
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: primaryColor,
                        strokeWidth: 2,
                        strokeColor: isDark
                            ? const Color(0xFF1A1A2E)
                            : Colors.white,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        primaryColor.withValues(alpha: 0.2),
                        primaryColor.withValues(alpha: 0.02),
                      ],
                    ),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (spot) => primaryColor,
                  getTooltipItems: (spots) {
                    return spots
                        .map((spot) {
                          final index = spot.x.toInt();
                          if (index >= 0 && index < hourly.length) {
                            final hour = hourly[index];
                            return LineTooltipItem(
                              '${hour.hourFormat}\n${hour.temperature.toStringAsFixed(1)}°C',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }
                          return null;
                        })
                        .whereType<LineTooltipItem>()
                        .toList();
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyTemperatureChart extends StatelessWidget {
  final List<DailyWeather> daily;

  const _DailyTemperatureChart({required this.daily});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gridColor = isDark ? Colors.white12 : Colors.black12;
    final textColor = isDark ? Colors.white70 : const Color(0xFF78909C);
    final primaryColor = const Color(0xFF16A34A);
    final secondaryColor = const Color(0xFF3498DB);

    final maxSpots = daily.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.maxTemperature);
    }).toList();

    final minSpots = daily.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.minTemperature);
    }).toList();

    final allTemps = [
      ...daily.map((d) => d.maxTemperature),
      ...daily.map((d) => d.minTemperature),
    ];
    final minTemp = allTemps.reduce((a, b) => a < b ? a : b);
    final maxTemp = allTemps.reduce((a, b) => a > b ? a : b);
    final range = maxTemp - minTemp;
    final padding = range > 0 ? range * 0.15 : 2.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.show_chart_rounded,
          title: 'Temperature Trend',
          subtitle: '7-day high/low',
        ),
        const SizedBox(height: 12),
        Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2A3A) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: gridColor),
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: (maxTemp - minTemp) / 4,
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: gridColor, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < daily.length) {
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            index == 0 ? 'Today' : daily[index].dayName,
                            style: TextStyle(color: textColor, fontSize: 10),
                          ),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: (maxTemp - minTemp) / 4,
                    getTitlesWidget: (value, meta) {
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          '${value.toStringAsFixed(0)}°',
                          style: TextStyle(color: textColor, fontSize: 10),
                        ),
                      );
                    },
                    reservedSize: 36,
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (daily.length - 1).toDouble(),
              minY: minTemp - padding,
              maxY: maxTemp + padding,
              lineBarsData: [
                // Max temperature line
                LineChartBarData(
                  spots: maxSpots,
                  isCurved: true,
                  color: primaryColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: primaryColor,
                        strokeWidth: 2,
                        strokeColor: isDark
                            ? const Color(0xFF1A1A2E)
                            : Colors.white,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        primaryColor.withValues(alpha: 0.15),
                        primaryColor.withValues(alpha: 0.02),
                      ],
                    ),
                  ),
                ),
                // Min temperature line
                LineChartBarData(
                  spots: minSpots,
                  isCurved: true,
                  color: secondaryColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: secondaryColor,
                        strokeWidth: 2,
                        strokeColor: isDark
                            ? const Color(0xFF1A1A2E)
                            : Colors.white,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        secondaryColor.withValues(alpha: 0.1),
                        secondaryColor.withValues(alpha: 0.02),
                      ],
                    ),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (spot) => primaryColor,
                  getTooltipItems: (spots) {
                    return spots
                        .map((spot) {
                          final index = spot.x.toInt();
                          if (index >= 0 && index < daily.length) {
                            final day = daily[index];
                            return LineTooltipItem(
                              '${index == 0 ? 'Today' : day.dayName}\nHigh: ${day.maxTemperature.toStringAsFixed(1)}°C\nLow: ${day.minTemperature.toStringAsFixed(1)}°C',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }
                          return null;
                        })
                        .whereType<LineTooltipItem>()
                        .toList();
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ChartLegend(color: primaryColor, label: 'High'),
            const SizedBox(width: 24),
            _ChartLegend(color: secondaryColor, label: 'Low'),
          ],
        ),
      ],
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Weather search widget for city/province search
class WeatherSearchWidget extends StatelessWidget {
  final WeatherController controller;
  final TextEditingController? textController;
  final VoidCallback? onClear;

  const WeatherSearchWidget({
    required this.controller,
    this.textController,
    this.onClear,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final searchController = textController ?? TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E2A3A) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF2A3F54)
        : const Color(0xFFE8ECEF);

    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search city or province...',
              hintStyle: TextStyle(
                color: isDark ? Colors.white38 : const Color(0xFF90A4AE),
                fontSize: 14,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: isDark ? Colors.white38 : const Color(0xFF90A4AE),
              ),
              suffixIcon: controller.isSearching.value
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: const Color(0xFF16A34A),
                      ),
                    )
                  : searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear_rounded,
                        color: isDark
                            ? Colors.white38
                            : const Color(0xFF90A4AE),
                      ),
                      onPressed: () {
                        searchController.clear();
                        controller.searchResults.clear();
                        controller.hasSearched.value = false;
                        onClear?.call();
                      },
                    )
                  : null,
              filled: true,
              fillColor: cardColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFF16A34A),
                  width: 2,
                ),
              ),
            ),
            onChanged: (value) {
              controller.searchLocations(value);
            },
            onSubmitted: (value) {
              if (controller.searchResults.isNotEmpty) {
                controller.selectLocation(controller.searchResults.first);
              }
            },
          ),
          if (controller.hasSearched.value &&
              controller.searchResults.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              constraints: const BoxConstraints(maxHeight: 300),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: controller.searchResults.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: borderColor,
                  indent: 16,
                  endIndent: 16,
                ),
                itemBuilder: (context, index) {
                  final result = controller.searchResults[index];
                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFF16A34A),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      result.name,
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF263238),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      result.shortDisplayName,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white60
                            : const Color(0xFF78909C),
                        fontSize: 12,
                      ),
                    ),
                    onTap: () => controller.selectLocation(result),
                  );
                },
              ),
            ),
          ],
          if (controller.searchErrorMessage.value.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEF9A9A)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Color(0xFFE53935),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      controller.searchErrorMessage.value,
                      style: const TextStyle(
                        color: Color(0xFFE53935),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Displays recommendations calculated from observed and forecast weather.
class FarmingAdviceWidget extends StatelessWidget {
  final WeatherController controller;

  const FarmingAdviceWidget({required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final recommendations =
          controller.weather.value?.recommendations ?? const [];
      if (controller.current == null || recommendations.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Farming Insight',
            subtitle: 'Weather guidance, not a guarantee',
          ),
          const SizedBox(height: 12),
          ...recommendations.map((recommendation) {
            final basis = recommendation.basis.toLowerCase();
            final isForecast = basis == 'forecast';
            final color = isForecast
                ? const Color(0xFF0277BD)
                : const Color(0xFF2E7D32);
            final background = isForecast
                ? const Color(0xFFE1F5FE)
                : const Color(0xFFE8F5E9);
            final icon = recommendation.title.toLowerCase().contains('rain')
                ? Icons.umbrella_rounded
                : recommendation.title.toLowerCase().contains('heat')
                ? Icons.wb_sunny_rounded
                : recommendation.title.toLowerCase().contains('wind')
                ? Icons.air_rounded
                : recommendation.title.toLowerCase().contains('humidity')
                ? Icons.water_drop_rounded
                : Icons.eco_rounded;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: color.withValues(alpha: 0.15)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recommendation.title,
                          style: TextStyle(
                            color: color,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          recommendation.message,
                          style: TextStyle(
                            color: color.withValues(alpha: 0.85),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Based on ${recommendation.basis}',
                          style: TextStyle(
                            color: color.withValues(alpha: 0.75),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      );
    });
  }
}

/// Section header widget
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF173B1A);
    final subTextColor = isDark ? Colors.white60 : const Color(0xFF78909C);

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFF16A34A).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: const Color(0xFF16A34A), size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(color: subTextColor, fontSize: 11.5),
              ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

/// Weather legend widget
class WeatherLegendWidget extends StatelessWidget {
  const WeatherLegendWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E2A3A) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF2A3F54)
        : const Color(0xFFE0E8E0);
    final textColor = isDark ? Colors.white70 : const Color(0xFF607D63);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: textColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Weather data from Open-Meteo. Updated automatically based on your location.',
              style: TextStyle(color: textColor, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Loading widget
class WeatherLoadingWidget extends StatelessWidget {
  const WeatherLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF16A34A);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor, primaryColor.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.cloud_rounded,
              color: Colors.white,
              size: 44,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Fetching Live Weather...',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF263238),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Getting current conditions for your location',
            style: TextStyle(
              color: isDark ? Colors.white60 : const Color(0xFF78909C),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Color(0xFF16A34A),
            ),
          ),
        ],
      ),
    );
  }
}

/// Error widget
class WeatherErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onUseGps;

  const WeatherErrorWidget({
    required this.message,
    required this.onRetry,
    this.onUseGps,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF263238);
    final subTextColor = isDark ? Colors.white60 : const Color(0xFF78909C);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: Color(0xFFE65100),
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Weather Unavailable',
              style: TextStyle(
                color: textColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: subTextColor, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onUseGps != null) ...[
                  OutlinedButton.icon(
                    onPressed: onUseGps,
                    icon: const Icon(Icons.my_location_rounded),
                    label: const Text('Use GPS'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF16A34A),
                      side: const BorderSide(color: Color(0xFF16A34A)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// GPS permission denied widget
class GpsPermissionWidget extends StatelessWidget {
  final VoidCallback onOpenSettings;
  final VoidCallback onRetry;

  const GpsPermissionWidget({
    required this.onOpenSettings,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF263238);
    final subTextColor = isDark ? Colors.white60 : const Color(0xFF78909C);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.location_off_rounded,
                color: Color(0xFFE65100),
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Location Permission Required',
              style: TextStyle(
                color: textColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Please enable location permission to automatically detect your weather.',
              textAlign: TextAlign.center,
              style: TextStyle(color: subTextColor, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Search City'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF16A34A),
                    side: const BorderSide(color: Color(0xFF16A34A)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: onOpenSettings,
                  icon: const Icon(Icons.settings_rounded),
                  label: const Text('Open Settings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// GPS disabled widget
class GpsDisabledWidget extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback? onSearchCity;

  const GpsDisabledWidget({
    required this.onRetry,
    this.onSearchCity,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF263238);
    final subTextColor = isDark ? Colors.white60 : const Color(0xFF78909C);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.gps_off_rounded,
                color: Color(0xFFE65100),
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Location Services Disabled',
              style: TextStyle(
                color: textColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Please enable GPS in your device settings to automatically detect your weather.',
              textAlign: TextAlign.center,
              style: TextStyle(color: subTextColor, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onSearchCity != null) ...[
                  OutlinedButton.icon(
                    onPressed: onSearchCity,
                    icon: const Icon(Icons.search_rounded),
                    label: const Text('Search City'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF16A34A),
                      side: const BorderSide(color: Color(0xFF16A34A)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry GPS'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Offline mode widget
class WeatherOfflineWidget extends StatelessWidget {
  final WeatherController controller;

  const WeatherOfflineWidget({required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final weather = controller.weather.value;
      if (weather == null || !weather.fromCache) return const SizedBox.shrink();

      final isDark = Theme.of(context).brightness == Brightness.dark;
      // ignore: unused_local_variable
      final cardColor = isDark ? const Color(0xFF1E2A3A) : Colors.white;
      // ignore: unused_local_variable
      final borderColor = isDark
          ? const Color(0xFF2A3F54)
          : const Color(0xFFFFEB3B).withValues(alpha: 0.5);
      // ignore: unused_local_variable
      final textColor = isDark ? Colors.white : const Color(0xFF263238);
      // ignore: unused_local_variable
      final subTextColor = isDark ? Colors.white60 : const Color(0xFF78909C);

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFEB3B)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEB3B).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                color: Color(0xFFF57F17),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Offline Mode - Cached Data',
                    style: TextStyle(
                      color: const Color(0xFFF57F17),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Showing last updated ${controller.lastUpdatedText}. Pull to refresh when online.',
                    style: TextStyle(
                      color: const Color(0xFFF57F17).withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
