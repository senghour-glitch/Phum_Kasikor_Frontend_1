import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:fl_chart/fl_chart.dart';
import 'package:phum_kasikors/controller/farmer/farm_controller.dart';
import 'package:phum_kasikors/controller/farmer/crop_controller.dart';
import 'package:phum_kasikors/controller/farmer/weather_controller.dart';
import 'package:phum_kasikors/controller/farmer/earnings_controller.dart';
import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/model/farmer/earnings_model.dart';
import 'package:phum_kasikors/view/farmer/weather/farmer_weather_screen.dart';
import 'package:phum_kasikors/widgets/farmer/farm_weather_card.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class FarmerHomeScreen extends StatefulWidget {
  const FarmerHomeScreen({super.key});

  @override
  State<FarmerHomeScreen> createState() => _FarmerHomeScreenState();
}

class _FarmerHomeScreenState extends State<FarmerHomeScreen> {
  late final WeatherController weatherController;
  late final EarningsController earningsController;

  bool isLoading = false;

  String farmerName = 'Farmer';
  String farmName = 'My Farm';

  int fieldCount = 0;
  int cropCount = 0;
  int productCount = 0;
  int inventoryCount = 0;

  int totalOrderCount = 0;
  int actionOrderCount = 0;
  int lowStockCount = 0;

  EarningsModel? earnings;

  @override
  void initState() {
    super.initState();

    Get.put(FarmController(), permanent: true);
    Get.put(CropController(), permanent: true);

    weatherController = Get.put(WeatherController(), permanent: false);
    earningsController = Get.put(EarningsController(), permanent: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadDashboard();
    });
  }

  Future<void> loadDashboard() async {
    if (isLoading) return;

    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      await _loadProfile();
      await _loadFarm();

      await Future.wait([
        _loadProducts(),
        _loadOrders(),
        _loadInventory(),
        _loadCrops(),
        _loadFields(),
        weatherController.loadWeather(),
      ]);

      await earningsController.refreshEarnings();

      if (mounted) {
        setState(() {
          earnings = earningsController.earnings.value;
        });
      }
    } catch (e) {
      debugPrint('Farmer dashboard error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _loadProfile() async {
    try {
      final response = await ApiClient.get('profile');

      if (response is Map) {
        final data = response['data'] is Map ? response['data'] : response;

        if (data is Map) {
          farmerName = (data['name'] ?? data['display_name'] ?? 'Farmer')
              .toString();
        }
      }
    } catch (e) {
      debugPrint('Profile loading error: $e');
    }
  }

  Future<void> _loadFarm() async {
    try {
      final farmController = Get.find<FarmController>();
      await farmController.loadFarm();

      final farm = farmController.farm.value;

      if (farm == null) {
        debugPrint('Farm loading error: No farm returned for current farmer.');
        return;
      }

      farmName = farm.farmName;
    } catch (e) {
      debugPrint('Farm loading error: $e');
    }
  }

  Future<void> _loadProducts() async {
    try {
      final farmController = Get.find<FarmController>();
      final farmId = farmController.farm.value?.id;

      if (farmId == null || farmId.isEmpty) {
        debugPrint('Products loading skipped: Farm ID is missing.');
        return;
      }

      final response = await ApiClient.get('farmer/farms/$farmId/products');

      dynamic data = response;

      if (response is Map) {
        if (response['data'] is List) {
          data = response['data'];
        } else if (response['products'] is List) {
          data = response['products'];
        }
      }

      if (data is List) {
        productCount = data.length;
      }
    } catch (e) {
      debugPrint('Products loading error: $e');
    }
  }

  Future<void> _loadOrders() async {
    try {
      final response = await ApiClient.get('farmer/orders');

      dynamic data = response;

      if (response is Map && response['data'] != null) {
        data = response['data'];
      }

      if (data is List) {
        totalOrderCount = data.length;

        actionOrderCount = data.where((order) {
          if (order is! Map) return false;

          final status = order['status']?.toString().toLowerCase();

          return status == 'pending' ||
              status == 'confirmed' ||
              status == 'packed' ||
              status == 'preparing' ||
              status == 'ready' ||
              status == 'dispatched' ||
              status == 'out_for_delivery';
        }).length;
      }
    } catch (e) {
      debugPrint('Orders loading error: $e');
    }
  }

  Future<void> _loadInventory() async {
    try {
      final farmController = Get.find<FarmController>();
      final farmId = farmController.farm.value?.id;

      if (farmId == null || farmId.isEmpty) {
        debugPrint('Inventory loading skipped: Farm ID is missing.');
        return;
      }

      final response = await ApiClient.get('farmer/farms/$farmId/inventory');

      dynamic data = response;

      if (response is Map) {
        if (response['data'] is List) {
          data = response['data'];
        } else if (response['inventory'] is List) {
          data = response['inventory'];
        } else if (response['items'] is List) {
          data = response['items'];
        }
      }

      if (data is List) {
        inventoryCount = data.length;

        lowStockCount = data.where((item) {
          if (item is! Map) return false;

          final quantity = _safeDouble(item['quantity']);

          final minimum = _safeDouble(
            item['minimum_stock'] ?? item['minimum_quantity'] ?? 0,
          );

          return minimum > 0 && quantity <= minimum;
        }).length;
      }
    } catch (e) {
      debugPrint('Inventory loading error: $e');
    }
  }

  Future<void> _loadCrops() async {
    try {
      final farmController = Get.find<FarmController>();
      final farmId = farmController.farm.value?.id;

      if (farmId == null || farmId.isEmpty) {
        debugPrint('Crops loading skipped: Farm ID is missing.');
        return;
      }

      final response = await ApiClient.get('farmer/farms/$farmId/crops');

      dynamic data = response;

      if (response is Map) {
        if (response['data'] is List) {
          data = response['data'];
        } else if (response['crops'] is List) {
          data = response['crops'];
        }
      }

      if (data is List) {
        cropCount = data.length;
      }
    } catch (e) {
      debugPrint('Crops loading error: $e');
    }
  }

  Future<void> _loadFields() async {
    try {
      final farmController = Get.find<FarmController>();
      final farmId = farmController.farm.value?.id;

      if (farmId == null || farmId.isEmpty) {
        debugPrint('Fields loading skipped: Farm ID is missing.');
        return;
      }

      final response = await ApiClient.get('farmer/farms/$farmId/fields');

      dynamic data = response;

      if (response is Map) {
        if (response['data'] is List) {
          data = response['data'];
        } else if (response['fields'] is List) {
          data = response['fields'];
        }
      }

      if (data is List) {
        fieldCount = data.length;
      }
    } catch (e) {
      debugPrint('Fields loading error: $e');
    }
  }

  double _safeDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PKDesign.background,
      body: PKSafeArea(
        child: RefreshIndicator(
          color: PKDesign.primary,
          onRefresh: loadDashboard,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildFarmHero()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildWeatherCard()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildOverview()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildEarnings()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildAttention()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildFarmManagement()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildQuickActions()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildFarmSnapshot()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.xxl)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting(),
                  style: PKDesign.caption.copyWith(
                    color: PKDesign.textSecondary,
                  ),
                ),
                PKGap.vertical(PKDesign.xs),
                Text(
                  farmerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PKDesign.displayMedium,
                ),
              ],
            ),
          ),
          PkIconButton(
            icon: Icons.refresh_rounded,
            onTap: isLoading ? null : loadDashboard,
            backgroundColor: PKDesign.surface,
          ),
          PKGap.horizontal(PKDesign.sm),
          PkIconButton(
            icon: Icons.person_outline_rounded,
            onTap: () => Get.toNamed('/farmer/profile'),
            backgroundColor: PKDesign.surface,
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildFarmHero() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: PKCard(
        elevated: true,
        padding: const EdgeInsets.all(20),
        onTap: () => Get.toNamed(AppRoutes.farmerFarmProfile),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -50,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .07),
                ),
              ),
            ),
            Positioned(
              right: 20,
              bottom: -85,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .05),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: PKDesign.primary.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.agriculture_rounded,
                    color: PKDesign.primary,
                    size: 30,
                  ),
                ),
                PKGap.horizontal(PKDesign.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MY FARM',
                        style: PKDesign.overline.copyWith(
                          color: PKDesign.textSecondary,
                        ),
                      ),
                      PKGap.vertical(PKDesign.xs),
                      Text(
                        farmName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PKDesign.headlineMedium,
                      ),
                      PKGap.vertical(PKDesign.xs),
                      Text(
                        '$fieldCount fields • $cropCount crops • $productCount products',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PKDesign.caption.copyWith(
                          color: PKDesign.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PKGap.horizontal(PKDesign.sm),
                _HeroArrowButton(
                  onTap: () => Get.toNamed(AppRoutes.farmerFarmProfile),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: FarmWeatherCard(
        controller: weatherController,
        onTap: () => Get.to(() => const FarmerWeatherScreen()),
      ),
    );
  }

  Widget _buildOverview() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Today at a glance', style: PKDesign.headlineSmall),
              ),
              if (isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: PKDesign.primary,
                  ),
                ),
            ],
          ),
          PKGap.vertical(PKDesign.md),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.shopping_bag_outlined,
                  iconColor: PKDesign.info,
                  value: '$actionOrderCount',
                  label: 'Need action',
                  helper: '$totalOrderCount total orders',
                  onTap: () => Get.toNamed('/farmer/orders'),
                ),
              ),
              PKGap.horizontal(PKDesign.md),
              Expanded(
                child: _StatCard(
                  icon: Icons.storefront_outlined,
                  iconColor: PKDesign.primary,
                  value: '$productCount',
                  label: 'Products',
                  helper: 'Listed for sale',
                  onTap: () => Get.toNamed('/farmer/products'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEarnings() {
    final current = earningsController.earnings.value;
    final total = current?.totalEarnings ?? 0;

    return Padding(
      padding: PKDesign.pagePadding,
      child: PKCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: PKDesign.primaryLight,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.payments_outlined,
                    color: PKDesign.primary,
                    size: 23,
                  ),
                ),
                PKGap.horizontal(PKDesign.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Earnings', style: PKDesign.labelLarge),
                      PKGap.vertical(3),
                      Text('Your sales performance', style: PKDesign.caption),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => earningsController.refreshEarnings(),
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                ),
              ],
            ),
            PKGap.vertical(PKDesign.md),
            Align(
              alignment: Alignment.centerLeft,
              child: PKPrice(
                price: total,
                priceStyle: PKDesign.displayLarge.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            PKGap.vertical(PKDesign.xs),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Total earnings', style: PKDesign.caption),
            ),
            PKGap.vertical(PKDesign.md),
            if (earnings != null) _buildEarningsChart(earnings!),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsChart(EarningsModel earnings) {
    // Convert List<EarningsPoint> to month-indexed map for chart
    final monthlyMap = <int, double>{};
    for (final point in earnings.monthlyEarnings) {
      final monthIndex = int.tryParse(point.month) ?? 0;
      if (monthIndex >= 1 && monthIndex <= 12) {
        monthlyMap[monthIndex - 1] = point.amount;
      }
    }
    final maxAmount = monthlyMap.values.isNotEmpty
        ? monthlyMap.values.reduce((a, b) => a > b ? a : b)
        : 1000.0;

    return Container(
      height: 180,
      padding: const EdgeInsets.all(12),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxAmount / 4,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: PKDesign.border, strokeWidth: 1),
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
                  const months = [
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                    'Sep',
                    'Oct',
                    'Nov',
                    'Dec',
                  ];
                  if (value.toInt() >= 0 && value.toInt() < months.length) {
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        months[value.toInt()],
                        style: PKDesign.overline.copyWith(
                          color: PKDesign.textSecondary,
                        ),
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
                interval: maxAmount / 4,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      '\$${value.toInt()}',
                      style: PKDesign.overline.copyWith(
                        color: PKDesign.textSecondary,
                      ),
                    ),
                  );
                },
                reservedSize: 40,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 11,
          minY: 0,
          maxY: maxAmount * 1.2,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(12, (index) {
                final amount = monthlyMap[index] ?? 0.0;
                return FlSpot(index.toDouble(), amount);
              }),
              isCurved: true,
              gradient: LinearGradient(
                colors: [
                  PKDesign.primary,
                  PKDesign.primary.withValues(alpha: 0.5),
                ],
              ),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    PKDesign.primary.withValues(alpha: 0.2),
                    PKDesign.primary.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttention() {
    final hasOrders = actionOrderCount > 0;
    final hasLowStock = lowStockCount > 0;

    if (!hasOrders && !hasLowStock) {
      return Padding(padding: PKDesign.pagePadding, child: _GoodStatusCard());
    }

    return Padding(
      padding: PKDesign.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Needs your attention', style: PKDesign.headlineSmall),
          PKGap.vertical(PKDesign.md),
          if (hasOrders)
            _AttentionCard(
              icon: Icons.notifications_active_outlined,
              iconColor: PKDesign.warning,
              backgroundColor: PKDesign.warning.withValues(alpha: 0.12),
              title: actionOrderCount == 1
                  ? '1 order needs attention'
                  : '$actionOrderCount orders need attention',
              subtitle: 'Review and update your customer orders.',
              buttonText: 'View',
              onTap: () => Get.toNamed('/farmer/orders'),
            ),
          if (hasOrders && hasLowStock) PKGap.vertical(PKDesign.sm),
          if (hasLowStock)
            _AttentionCard(
              icon: Icons.inventory_2_outlined,
              iconColor: PKDesign.error,
              backgroundColor: PKDesign.error.withValues(alpha: 0.1),
              title: lowStockCount == 1
                  ? '1 item is low in stock'
                  : '$lowStockCount items are low in stock',
              subtitle: 'Check your inventory and update stock levels.',
              buttonText: 'Check',
              onTap: () => Get.toNamed('/farmer/inventory'),
            ),
        ],
      ),
    );
  }

  Widget _buildFarmManagement() {
    final FarmController farmController = Get.find<FarmController>();
    return Padding(
      padding: PKDesign.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Farm management', style: PKDesign.headlineSmall),
                    PKGap.vertical(4),
                    Text(
                      'Manage your farm from one place',
                      style: PKDesign.caption,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: PKDesign.primaryLight,
                  borderRadius: BorderRadius.circular(PKDesign.radiusRound),
                ),
                child: Text(
                  '6 tools',
                  style: PKDesign.overline.copyWith(color: PKDesign.primary),
                ),
              ),
            ],
          ),
          PKGap.vertical(PKDesign.md),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: [
              _ManagementCard(
                icon: Icons.agriculture_outlined,
                title: 'My Farm',
                subtitle: 'Farm profile',
                color: PKDesign.primary,
                onTap: () => Get.toNamed(AppRoutes.farmerFarmProfile),
              ),
              _ManagementCard(
                icon: Icons.grid_view_rounded,
                title: 'Fields',
                subtitle: '$fieldCount fields',
                color: const Color(0xFF5D7A3A),
                onTap: () => Get.toNamed(AppRoutes.farmerFields),
              ),
              _ManagementCard(
                icon: Icons.eco_outlined,
                title: 'Crops',
                subtitle: '$cropCount crops',
                color: const Color(0xFF388E3C),
                onTap: () => Get.toNamed('/farmer/crops'),
              ),
              _ManagementCard(
                icon: Icons.water_drop_outlined,
                title: 'Watering',
                subtitle: 'Water logs',
                color: const Color(0xFF1976D2),
                onTap: () => Get.toNamed('/farmer/watering'),
              ),
              _ManagementCard(
                icon: Icons.agriculture_rounded,
                title: 'Harvest',
                subtitle: 'Harvest logs',
                color: const Color(0xFFE68A00),
                onTap: () {
                  final farmId = farmController.farm.value?.id;
                  if (farmId == null || farmId.isEmpty) {
                    PKSnackBar.showError(
                      Get.context!,
                      'Please create or load your farm first.',
                    );
                    return;
                  }
                  Get.toNamed('/farmer/harvest', arguments: {'farmId': farmId});
                },
              ),
              _ManagementCard(
                icon: Icons.inventory_2_outlined,
                title: 'Inventory',
                subtitle: '$inventoryCount items',
                color: const Color(0xFF8E5A2A),
                showBadge: lowStockCount > 0,
                onTap: () => Get.toNamed('/farmer/inventory'),
              ),
            ],
          ),
          PKGap.vertical(PKDesign.md),
          // Identity Verification
          PKCard(
            onTap: () => Get.toNamed('/farmer/verification'),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    color: PKDesign.primary,
                    size: 24,
                  ),
                ),
                PKGap.horizontal(PKDesign.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Identity verification', style: PKDesign.labelLarge),
                      PKGap.vertical(3),
                      Text('Verify your National ID', style: PKDesign.caption),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: PKDesign.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick actions', style: PKDesign.headlineSmall),
          PKGap.vertical(PKDesign.md),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.add_circle_outline_rounded,
                  title: 'Add product',
                  subtitle: 'Start selling',
                  onTap: () => Get.toNamed('/farmer/products/add'),
                ),
              ),
              PKGap.horizontal(PKDesign.md),
              Expanded(
                child: _QuickAction(
                  icon: Icons.receipt_long_outlined,
                  title: 'Orders',
                  subtitle: '$totalOrderCount orders',
                  onTap: () => Get.toNamed('/farmer/orders'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFarmSnapshot() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: PKCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: PKDesign.primaryLight,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    color: PKDesign.primary,
                    size: 23,
                  ),
                ),
                PKGap.horizontal(PKDesign.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Farm snapshot', style: PKDesign.labelLarge),
                      PKGap.vertical(3),
                      Text('Your farm at a glance', style: PKDesign.caption),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.farmerFarmProfile),
                  child: const Text('Manage'),
                ),
              ],
            ),
            PKGap.vertical(PKDesign.md),
            Row(
              children: [
                Expanded(
                  child: _FarmMetric(
                    icon: Icons.grid_view_rounded,
                    value: '$fieldCount',
                    label: 'Fields',
                  ),
                ),
                Container(width: 1, height: 45, color: PKDesign.border),
                Expanded(
                  child: _FarmMetric(
                    icon: Icons.eco_outlined,
                    value: '$cropCount',
                    label: 'Crops',
                  ),
                ),
                Container(width: 1, height: 45, color: PKDesign.border),
                Expanded(
                  child: _FarmMetric(
                    icon: Icons.inventory_2_outlined,
                    value: '$inventoryCount',
                    label: 'Stock',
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

// ================================================================
// HEADER BUTTON
// ================================================================

class _HeroArrowButton extends StatelessWidget {
  const _HeroArrowButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PKDesign.primary.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: const Padding(
          padding: EdgeInsets.all(11),
          child: Icon(
            Icons.arrow_forward_ios_rounded,
            color: PKDesign.primary,
            size: 16,
          ),
        ),
      ),
    );
  }
}

// ================================================================
// STAT CARD
// ================================================================

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.helper,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final String helper;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PKCard(
      onTap: onTap,
      elevated: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_outward_rounded,
                size: 17,
                color: PKDesign.textSecondary,
              ),
            ],
          ),
          PKGap.vertical(PKDesign.md),
          Text(
            value,
            style: PKDesign.headlineMedium.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          PKGap.vertical(PKDesign.xs),
          Text(label, style: PKDesign.labelLarge),
          PKGap.vertical(PKDesign.xs),
          Text(
            helper,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PKDesign.caption,
          ),
        ],
      ),
    );
  }
}

// ================================================================
// MANAGEMENT CARD
// ================================================================

class _ManagementCard extends StatelessWidget {
  const _ManagementCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.showBadge = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return PKCard(
      onTap: onTap,
      elevated: true,
      padding: const EdgeInsets.all(15),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PKDesign.titleLarge,
              ),
              PKGap.vertical(PKDesign.xs),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PKDesign.caption,
              ),
            ],
          ),
          if (showBadge)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: PKDesign.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ================================================================
// QUICK ACTION
// ================================================================

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PKCard(
      onTap: onTap,
      elevated: true,
      color: PKDesign.primary,
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          PKGap.vertical(PKDesign.md),
          Text(title, style: PKDesign.titleLarge.copyWith(color: Colors.white)),
          PKGap.vertical(PKDesign.xs),
          Text(
            subtitle,
            style: PKDesign.bodySmall.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// ATTENTION CARD
// ================================================================

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          PKGap.horizontal(PKDesign.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: PKDesign.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                PKGap.vertical(PKDesign.xs),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PKDesign.caption,
                ),
              ],
            ),
          ),
          PKGap.horizontal(PKDesign.sm),
          TextButton(onPressed: onTap, child: Text(buttonText)),
        ],
      ),
    );
  }
}

// ================================================================
// GOOD STATUS
// ================================================================

class _GoodStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: PKDesign.primaryLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.check_circle_outline,
              color: PKDesign.primary,
              size: 24,
            ),
          ),
          PKGap.horizontal(PKDesign.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Everything looks good',
                  style: PKDesign.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                PKGap.vertical(PKDesign.xs),
                Text(
                  'No urgent farm tasks right now.',
                  style: PKDesign.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// FARM METRIC
// ================================================================

class _FarmMetric extends StatelessWidget {
  const _FarmMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: PKDesign.primary, size: 21),
        PKGap.vertical(PKDesign.sm),
        Text(
          value,
          style: PKDesign.headlineSmall.copyWith(fontWeight: FontWeight.w800),
        ),
        PKGap.vertical(PKDesign.xs),
        Text(label, style: PKDesign.caption),
      ],
    );
  }
}
