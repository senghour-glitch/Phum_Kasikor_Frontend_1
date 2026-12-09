import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/color/color.dart';
import 'package:phum_kasikors/controller/farmer/earnings_controller.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/core/theme/app_spacing.dart';
import 'package:phum_kasikors/view/farmer/farmer_design.dart';
import 'package:phum_kasikors/widgets/common/pk_section.dart';
import 'package:phum_kasikors/widgets/common/pk_ui.dart';

class FarmerEarningsScreen extends StatelessWidget {
  const FarmerEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<EarningsController>()
        ? Get.find<EarningsController>()
        : Get.put(EarningsController());

    return Scaffold(
      backgroundColor: FarmerDesign.background,
      appBar: AppBar(
        backgroundColor: FarmerDesign.background,
        elevation: 0,
        title: Text('earnings'.tr, style: FarmerDesign.heading2),
        actions: [
          IconButton(
            tooltip: 'statistics'.tr,
            onPressed: () => Get.toNamed(AppRoutes.farmerStatistics),
            icon: const Icon(
              Icons.bar_chart_rounded,
              color: FarmerDesign.primary,
            ),
          ),
        ],
      ),
      body: Obx(() {
        final model = controller.earnings.value;

        if (controller.isLoading.value && model == null) {
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2.4),
          );
        }

        if (controller.errorMessage.value.isNotEmpty && model == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 40,
                    color: FarmerDesign.error,
                  ),
                  Insets.gapLg,
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: FarmerDesign.body,
                  ),
                  Insets.gapXl,
                  FilledButton(
                    onPressed: controller.refreshEarnings,
                    child: Text('retry'.tr),
                  ),
                ],
              ),
            ),
          );
        }

        final total = model?.totalEarnings ?? 0;
        final thisMonth = model?.thisMonth ?? 0;
        final points = controller.filteredPoints;
        final maxAmount = points.isEmpty
            ? 1.0
            : points.map((p) => p.amount).reduce((a, b) => a > b ? a : b);

        return RefreshIndicator(
          color: FarmerDesign.primary,
          onRefresh: controller.refreshEarnings,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
            children: [
              // Total earnings hero
              Container(
                padding: Insets.card,
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: Radii.rXl,
                  boxShadow: FarmerDesign.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: Radii.rMd,
                          ),
                          child: const Icon(
                            Icons.payments_rounded,
                            color: AppColors.textOnPrimary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'totalEarnings'.tr,
                            style: const TextStyle(
                              fontFamily: 'KantumruyPro',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        PkIconButton(
                          icon: Icons.refresh_rounded,
                          size: 38,
                          color: AppColors.textOnPrimary,
                          background: Colors.white.withValues(alpha: 0.16),
                          onTap: controller.refreshEarnings,
                        ),
                      ],
                    ),
                    Insets.gapLg,
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontFamily: 'KantumruyPro',
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Insets.gapMd,

              // This month + link to statistics
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: Insets.card,
                      decoration: FarmerDesign.cardDecoration(radius: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: FarmerDesign.primaryLight,
                                  borderRadius: Radii.rSm,
                                ),
                                child: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: FarmerDesign.primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'thisMonth'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: FarmerDesign.caption,
                                ),
                              ),
                            ],
                          ),
                          Insets.gapMd,
                          Text(
                            '\$${thisMonth.toStringAsFixed(2)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FarmerDesign.heading3.copyWith(
                              color: FarmerDesign.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Material(
                      color: FarmerDesign.surface,
                      borderRadius: Radii.rLg,
                      child: InkWell(
                        onTap: () => Get.toNamed(AppRoutes.farmerStatistics),
                        borderRadius: Radii.rLg,
                        child: Container(
                          padding: Insets.card,
                          decoration: BoxDecoration(
                            borderRadius: Radii.rLg,
                            border: Border.all(color: FarmerDesign.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: FarmerDesign.secondaryLight,
                                  borderRadius: Radii.rSm,
                                ),
                                child: const Icon(
                                  Icons.bar_chart_rounded,
                                  color: FarmerDesign.primary,
                                  size: 18,
                                ),
                              ),
                              Insets.gapMd,
                              Text(
                                'viewStatistics'.tr,
                                maxLines: 2,
                                style: FarmerDesign.bodyMedium.copyWith(
                                  color: FarmerDesign.primary,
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
              Insets.gapXl,

              // Chart
              Container(
                padding: Insets.card,
                decoration: FarmerDesign.cardDecoration(radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PkSectionHeader(title: 'salesOverview'.tr),
                    Insets.gapMd,
                    Row(
                      children: [
                        PkChoiceChip(
                          label: '6M',
                          selected: controller.selectedRange.value == 6,
                          onTap: () => controller.changeRange(6),
                        ),
                        const SizedBox(width: 8),
                        PkChoiceChip(
                          label: '12M',
                          selected: controller.selectedRange.value == 12,
                          onTap: () => controller.changeRange(12),
                        ),
                        const SizedBox(width: 8),
                        PkChoiceChip(
                          label: 'all'.tr,
                          selected: controller.selectedRange.value == 0,
                          onTap: () => controller.changeRange(0),
                        ),
                      ],
                    ),
                    Insets.gapLg,
                    if (points.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'noEarnings'.tr,
                            style: FarmerDesign.caption,
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 170,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < points.length; i++)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: points.length > 8 ? 1 : 3,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 350,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        height:
                                            130 *
                                            (maxAmount == 0
                                                ? 0
                                                : points[i].amount / maxAmount),
                                        decoration: BoxDecoration(
                                          gradient: i == points.length - 1
                                              ? AppColors.goldGradient
                                              : const LinearGradient(
                                                  colors: [
                                                    AppColors.fresh,
                                                    AppColors.primary,
                                                  ],
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                ),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(6),
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      if (points.length <= 12)
                                        Text(
                                          points[i].month,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: FarmerDesign.caption.copyWith(
                                            fontSize: 9,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
