import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:phum_kasikors/controller/farmer/weather_controller.dart';
import 'package:phum_kasikors/model/weather/weather_model.dart';
import 'package:phum_kasikors/widgets/weather/weather_widgets.dart';
// ignore: unused_import
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class FarmerWeatherScreen extends StatefulWidget {
  final WeatherLocation? initialLocation;

  const FarmerWeatherScreen({super.key, this.initialLocation});

  @override
  State<FarmerWeatherScreen> createState() => _FarmerWeatherScreenState();
}

class _FarmerWeatherScreenState extends State<FarmerWeatherScreen>
    with TickerProviderStateMixin {
  late final WeatherController controller;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<WeatherController>()
        ? Get.find<WeatherController>()
        : Get.put(WeatherController());

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeWeather();
      _fadeController.forward();
      _slideController.forward();
    });
  }

  Future<void> _initializeWeather() async {
    if (widget.initialLocation != null) {
      await controller.loadWeatherForFarm(widget.initialLocation!);
    } else {
      await controller.loadWeather();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading =
          controller.isLoading.value && controller.weather.value == null;
      final hasError = controller.errorMessage.value.isNotEmpty;
      final gpsDenied = controller.gpsPermissionDenied.value;
      final gpsDisabled = controller.gpsDisabled.value;
      final weather = controller.weather.value;

      return Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            // Animated gradient background
            _buildAnimatedBackground(),

            // Main content
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: RefreshIndicator(
                    color: const Color(0xFF16A34A),
                    onRefresh: controller.refreshWeather,
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        // App Bar
                        _buildAppBar(),

                        // Offline indicator
                        if (weather?.fromCache == true)
                          SliverToBoxAdapter(
                            child: WeatherOfflineWidget(controller: controller),
                          ),

                        // Content
                        if (isLoading)
                          SliverFillRemaining(
                            child: const WeatherLoadingWidget(),
                          )
                        else if (gpsDenied)
                          SliverFillRemaining(
                            child: GpsPermissionWidget(
                              onOpenSettings: _openAppSettings,
                              onRetry: controller.loadWeatherFromGps,
                            ),
                          )
                        else if (gpsDisabled)
                          SliverFillRemaining(
                            child: GpsDisabledWidget(
                              onRetry: controller.loadWeatherFromGps,
                              onSearchCity: () {}, // Handled by search widget
                            ),
                          )
                        else if (hasError)
                          SliverFillRemaining(
                            child: WeatherErrorWidget(
                              message: controller.errorMessage.value,
                              onRetry: controller.refreshWeather,
                              onUseGps: controller.loadWeatherFromGps,
                            ),
                          )
                        else if (weather == null)
                          SliverFillRemaining(
                            child: WeatherErrorWidget(
                              message: 'No weather data available',
                              onRetry: controller.refreshWeather,
                              onUseGps: controller.loadWeatherFromGps,
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                // Location header
                                _buildLocationHeader(weather),
                                const SizedBox(height: 16),

                                // Current weather card
                                CurrentWeatherCard(
                                  controller: controller,
                                  onTap: () {},
                                ),
                                const SizedBox(height: 20),

                                // Temperature chart
                                TemperatureChartWidget(
                                  controller: controller,
                                  showHourly: true,
                                ),
                                const SizedBox(height: 20),

                                // Hourly forecast
                                HourlyForecastWidget(controller: controller),
                                const SizedBox(height: 20),

                                // Weekly forecast
                                WeeklyForecastWidget(controller: controller),
                                const SizedBox(height: 20),

                                // Weather details
                                WeatherDetailsWidget(controller: controller),
                                const SizedBox(height: 20),

                                // Farming advice
                                FarmingAdviceWidget(controller: controller),
                                const SizedBox(height: 20),

                                // Legend
                                const WeatherLegendWidget(),
                              ]),
                            ),
                          ),

                        // Search bar (always visible when not loading)
                        if (!isLoading)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: WeatherSearchWidget(
                                controller: controller,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAnimatedBackground() {
    return Obx(() {
      final current = controller.current;
      final isDay = current?.isDay ?? true;
      final weatherCode = current?.weatherCode ?? 0;

      Gradient gradient;
      if (!isDay) {
        gradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A0E1A), Color(0xFF1A1A2E), Color(0xFF16213E)],
        );
      } else {
        gradient = WeatherCodeHelper.gradient(weatherCode, true);
      }

      return AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        decoration: BoxDecoration(gradient: gradient),
        child: Stack(
          children: [
            // Subtle pattern overlay
            Positioned.fill(
              child: Opacity(
                opacity: 0.03,
                child: Image.asset(
                  'assets/pattern.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(),
                ),
              ),
            ),
            // Floating particles
            ...List.generate(3, (index) => _buildFloatingParticle(index)),
          ],
        ),
      );
    });
  }

  Widget _buildFloatingParticle(int index) {
    return AnimatedBuilder(
      animation: _fadeController,
      builder: (context, child) {
        final offset = (index * 0.33 + _fadeController.value) % 1.0;
        return Positioned(
          left: MediaQuery.of(context).size.width * 0.1 * (index + 1),
          top: MediaQuery.of(context).size.height * offset,
          child: Opacity(
            opacity: 0.1 * (1 - offset),
            child: Container(
              width: 60 + index * 20,
              height: 60 + index * 20,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      expandedHeight: 60,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
        child: _GlassButton(
          onPressed: Get.back,
          child: const Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
      title: Obx(() {
        final locationName = controller.currentLocationName.value.isNotEmpty
            ? controller.currentLocationName.value
            : 'Weather';
        return Text(
          locationName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            shadows: [
              Shadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        );
      }),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          child: Obx(
            () => _GlassButton(
              onPressed: controller.refreshWeather,
              child: Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
          child: _GlassButton(
            onPressed: controller.loadWeatherFromGps,
            child: const Icon(
              Icons.my_location_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationHeader(WeatherModel weather) {
    // ignore: unused_local_variable
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = weather.location;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              controller.isUsingGps.value
                  ? Icons.my_location_rounded
                  : Icons.location_on_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.isUsingGps.value
                      ? 'Current Location'
                      : 'Weather Location',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  location.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (location.province != null || location.district != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    [
                      location.province,
                      location.district,
                    ].where((e) => e?.isNotEmpty == true).join(' · '),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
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
    );
  }
}

/// Glassmorphism button
class _GlassButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;

  const _GlassButton({required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Helper to open app settings
Future<void> _openAppSettings() async {
  await openAppSettings();
}
