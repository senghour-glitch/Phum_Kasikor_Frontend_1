import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/color/color.dart';
import 'package:phum_kasikors/controller/costumer/costumer_order_tracking_controller.dart';
import 'package:phum_kasikors/core/theme/app_spacing.dart';
import 'package:phum_kasikors/widgets/common/pk_button.dart';
import 'package:phum_kasikors/widgets/common/pk_section.dart';
import 'package:phum_kasikors/widgets/common/pk_ui.dart';

class OrderTrackingView extends GetView<OrderTrackingController> {
  const OrderTrackingView({super.key});

  @override
  OrderTrackingController get controller =>
      Get.isRegistered<OrderTrackingController>()
      ? Get.find<OrderTrackingController>()
      : Get.put(OrderTrackingController());

  @override
  Widget build(BuildContext context) {
    final order = controller.order;
    if (order == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text('orderTracking'.tr)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                Insets.gapLg,
                Text(
                  'We couldn\'t find an order to track.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'KantumruyPro',
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                Insets.gapXl,
                SizedBox(
                  width: 200,
                  child: PkButton(label: 'back'.tr, onTap: Get.back),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('orderTracking'.tr)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Status hero
            Container(
              padding: Insets.card,
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: Radii.rLg,
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_shipping_rounded,
                      color: AppColors.textOnPrimary,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.steps.isNotEmpty &&
                                  controller.currentStepIndex >= 0 &&
                                  controller.currentStepIndex <
                                      controller.steps.length
                              ? controller.steps[controller.currentStepIndex]
                              : 'confirmed'.tr,
                          style: const TextStyle(
                            fontFamily: 'KantumruyPro',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textOnPrimary,
                          ),
                        ),
                        Insets.gapXs,
                        Text(
                          'Order #${order.id}',
                          style: const TextStyle(
                            fontFamily: 'KantumruyPro',
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Insets.gapXl,

            // Steps
            PkSectionHeader(title: 'orderTracking'.tr),
            Insets.gapMd,
            Container(
              padding: Insets.card,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: Radii.rLg,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < controller.steps.length; i++)
                    _StepTile(
                      label: controller.steps[i],
                      done: i <= controller.currentStepIndex,
                      isLast: i == controller.steps.length - 1,
                    ),
                ],
              ),
            ),
            Insets.gapXl,

            // Route placeholder
            PkSectionHeader(title: 'location'.tr),
            Insets.gapMd,
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.mapBackground,
                borderRadius: Radii.rLg,
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Icon(
                  Icons.map_outlined,
                  size: 42,
                  color: AppColors.primary,
                ),
              ),
            ),
            Insets.gapXl,

            // Farmer contact
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: Radii.rLg,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(
                      Icons.person_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.farmerName,
                          style: const TextStyle(
                            fontFamily: 'KantumruyPro',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Insets.gapXs,
                        Text(
                          order.farmName,
                          style: const TextStyle(
                            fontFamily: 'KantumruyPro',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PkIconButton(
                    icon: Icons.phone_rounded,
                    size: 40,
                    color: AppColors.primary,
                    background: AppColors.primaryLight,
                    onTap: () => _showContactMessage(
                      context,
                      'Call ${order.farmerPhone}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  PkIconButton(
                    icon: Icons.message_rounded,
                    size: 40,
                    color: AppColors.primary,
                    background: AppColors.primaryLight,
                    onTap: () => _showContactMessage(
                      context,
                      'Message ${order.farmerPhone}',
                    ),
                  ),
                ],
              ),
            ),
            Insets.gapMd,
            Text(
              order.items.isEmpty
                  ? 'No items in this order'
                  : order.items.length > 1
                  ? '${order.items.first.productName} + ${order.items.length - 1} more'
                  : order.items.first.productName,
              style: const TextStyle(
                fontFamily: 'KantumruyPro',
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            Insets.gapXl,
            PkButton(
              label: 'contactFarmer'.tr,
              kind: PkButtonKind.outline,
              onTap: () =>
                  _showContactMessage(context, 'Contact ${order.farmerName}'),
            ),
          ],
        ),
      ),
    );
  }

  void _showContactMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.label,
    required this.done,
    required this.isLast,
  });

  final String label;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: done ? AppColors.primary : AppColors.surfaceMuted,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  done ? Icons.check_rounded : Icons.circle_outlined,
                  size: 15,
                  color: done ? AppColors.textOnPrimary : AppColors.textHint,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: done ? AppColors.primary : AppColors.divider,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'KantumruyPro',
                fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                color: done ? AppColors.textPrimary : AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
