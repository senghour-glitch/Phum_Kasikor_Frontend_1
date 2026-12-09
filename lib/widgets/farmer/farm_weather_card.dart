import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/farmer/weather_controller.dart';
import 'package:phum_kasikors/model/weather/weather_model.dart';
import 'package:phum_kasikors/view/farmer/farmer_design.dart';

class FarmWeatherCard extends StatelessWidget {
  const FarmWeatherCard({
    required this.controller,
    required this.onTap,
    super.key,
  });

  final WeatherController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final model = controller.weather.value;
      final current = model?.current;
      final hasWeather = current?.temperature != null;
      final isLoading = controller.isLoading.value && model == null;
      final hasError = controller.errorMessage.value.isNotEmpty;
      final fromCache = model?.fromCache ?? false;

      return Container(
        margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: FarmerDesign.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: FarmerDesign.primaryLight,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Center(
                      child: isLoading
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: FarmerDesign.primary,
                              ),
                            )
                          : Icon(
                              hasWeather
                                  ? current!.materialIcon
                                  : Icons.cloud_outlined,
                              color: FarmerDesign.primary,
                              size: 25,
                            ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Farm weather',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: FarmerDesign.text,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (fromCache) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF3E0),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Cached',
                                  style: TextStyle(
                                    color: Color(0xFFF57F17),
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (isLoading)
                          const Text(
                            'Getting the latest weather...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FarmerDesign.caption,
                          )
                        else if (!hasWeather)
                          Text(
                            hasError
                                ? 'Weather could not be loaded. Tap to retry.'
                                : 'Weather is not available yet.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: FarmerDesign.caption,
                          )
                        else ...[
                          Text(
                            '${current!.temperature.toStringAsFixed(0)}°C'
                            '  ·  ${controller.weatherDescription}'
                            '${current.feelsLike == null ? '' : '  ·  Feels like ${current.feelsLike!.toStringAsFixed(0)}°C'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: FarmerDesign.secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 5),
                          _WeatherMetrics(current: current),
                          if (controller.lastUpdatedText.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Updated ${controller.lastUpdatedText}',
                              style: FarmerDesign.caption.copyWith(
                                fontSize: 10,
                                color: FarmerDesign.secondaryText.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: FarmerDesign.secondaryText,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _WeatherMetrics extends StatelessWidget {
  const _WeatherMetrics({required this.current});

  final CurrentWeather current;

  @override
  Widget build(BuildContext context) {
    final metrics = <Widget>[
      _MetricChip(
        icon: Icons.water_drop_rounded,
        label: current.humidity == null
            ? 'Humidity unavailable'
            : '${current.humidity}% humidity',
      ),
      _MetricChip(
        icon: Icons.air_rounded,
        label: current.windSpeed == null
            ? 'Wind unavailable'
            : '${current.windSpeed!.toStringAsFixed(0)} km/h ${current.windDirectionText}',
      ),
      _MetricChip(
        icon: Icons.wb_sunny_rounded,
        label: current.uvIndex == null
            ? 'UV unavailable'
            : 'UV ${current.uvIndex!.toStringAsFixed(1)}',
      ),
      _MetricChip(
        icon: Icons.visibility_rounded,
        label: current.visibility == null
            ? 'Visibility unavailable'
            : '${current.visibility!.toStringAsFixed(1)} km vis',
      ),
    ];

    if (metrics.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(spacing: 8, runSpacing: 4, children: metrics);
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: FarmerDesign.primaryLight.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: FarmerDesign.primary, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: FarmerDesign.caption.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: FarmerDesign.text,
            ),
          ),
        ],
      ),
    );
  }
}
