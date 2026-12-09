import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/auth/lang_controller.dart';
import 'package:phum_kasikors/controller/costumer/costumer_profile_controller.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class CostumerProfileScreen extends StatelessWidget {
  const CostumerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());

    final langController = Get.find<LangController>();

    return Scaffold(
      backgroundColor: PKDesign.background,
      body: PKSafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: PKLoadingState(size: 24));
          }

          return RefreshIndicator(
            color: PKDesign.primary,
            onRefresh: controller.fetchProfile,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                PKDesign.lg,
                PKDesign.md,
                PKDesign.lg,
                PKDesign.xl,
              ),
              children: [
                _buildHeader(controller),
                PKGap.vertical(PKDesign.xl),
                _buildStats(controller),
                PKGap.vertical(PKDesign.xl),
                _buildSettings(langController),
                PKGap.vertical(PKDesign.xl),
                _buildLogout(controller),
                PKGap.vertical(PKDesign.md),
                Center(
                  child: Text('Phum Kasikor Customer', style: PKDesign.caption),
                ),
                PKGap.vertical(PKDesign.xs),
                Center(
                  child: Text(
                    'Version 1.0.0',
                    style: PKDesign.overline.copyWith(color: PKDesign.textHint),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHeader(ProfileController controller) {
    return Container(
      padding: PKDesign.cardPadding,
      decoration: BoxDecoration(
        gradient: PKDesign.primaryGradient,
        borderRadius: BorderRadius.circular(PKDesign.radiusXl),
      ),
      child: Column(
        children: [
          PKAvatar(
            imageUrl: controller.avatarUrl.value,
            initials: controller.userName.value.isNotEmpty
                ? controller.userName.value[0].toUpperCase()
                : 'U',
            radius: PKDesign.avatarLg / 2,
            backgroundColor: PKDesign.textOnPrimary,
          ),
          PKGap.vertical(PKDesign.md),
          Obx(
            () => Text(
              controller.userName.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PKDesign.headlineMedium.copyWith(
                color: PKDesign.textOnPrimary,
              ),
            ),
          ),
          PKGap.vertical(PKDesign.xs),
          Obx(
            () => Text(
              '${'memberSince'.tr} ${controller.memberSince.value}',
              style: PKDesign.bodySmall.copyWith(color: Colors.white70),
            ),
          ),
          PKGap.vertical(PKDesign.sm),
          Obx(
            () => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 13,
                  color: PKDesign.secondary,
                ),
                PKGap.horizontal(3),
                Flexible(
                  child: Text(
                    controller.location.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PKDesign.bodySmall.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(ProfileController controller) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: controller.ordersCount.value,
            label: 'orders'.tr,
          ),
        ),
        PKGap.horizontal(PKDesign.sm),
        Expanded(
          child: _StatCard(
            value: controller.favoritesCount.value,
            label: 'favorites'.tr,
          ),
        ),
        PKGap.horizontal(PKDesign.sm),
        Expanded(
          child: _StatCard(
            value: controller.reviewsCount.value,
            label: 'reviews'.tr,
          ),
        ),
      ],
    );
  }

  Widget _buildSettings(LangController langController) {
    return Column(
      children: [
        _MenuTile(
          icon: Icons.receipt_long_rounded,
          title: 'myOrders'.tr,
          onTap: () => Get.toNamed(AppRoutes.costumerOrderTrackingscreen),
        ),
        _MenuTile(icon: Icons.favorite_border_rounded, title: 'favorites'.tr),
        _MenuTile(
          icon: Icons.location_on_outlined,
          title: 'deliveryAddress'.tr,
        ),
        _MenuTile(icon: Icons.payment_outlined, title: 'paymentMethods'.tr),
        _MenuTile(
          icon: Icons.notifications_none_rounded,
          title: 'notifications'.tr,
          onTap: () => Get.toNamed(AppRoutes.costumerNotifications),
        ),
        _MenuTile(icon: Icons.settings_outlined, title: 'settings'.tr),
        _MenuTile(
          icon: Icons.language_rounded,
          title: 'language'.tr,
          trailing: Obx(
            () => Text(
              langController.isKhmer ? 'khmer'.tr : 'english'.tr,
              style: PKDesign.bodySmall,
            ),
          ),
          onTap: langController.toggle,
        ),
        _MenuTile(icon: Icons.help_outline_rounded, title: 'helpSupport'.tr),
        _MenuTile(icon: Icons.info_outline_rounded, title: 'aboutUs'.tr),
      ],
    );
  }

  Widget _buildLogout(ProfileController controller) {
    return PKButton(
      label: 'logout'.tr,
      kind: PKButtonKind.outline,
      onPressed: controller.logout,
      isFullWidth: true,
    );
  }
}

class _StatCard extends StatelessWidget {
  final int value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return PKCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            '$value',
            style: PKDesign.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: PKDesign.primary,
            ),
          ),
          PKGap.vertical(PKDesign.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PKDesign.caption,
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _MenuTile({
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return PKCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 21, color: PKDesign.primary),
          PKGap.horizontal(PKDesign.md),
          Expanded(child: Text(title, style: PKDesign.labelLarge)),
          trailing ??
              const Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: PKDesign.textSecondary,
              ),
        ],
      ),
    );
  }
}
