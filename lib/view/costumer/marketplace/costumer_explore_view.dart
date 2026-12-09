import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/costumer/costumer_cart_controller.dart';
import 'package:phum_kasikors/controller/costumer/costumer_explore_controller.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/model/customer/costumer_product_model.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class ExploreView extends StatelessWidget {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ExploreController>()
        ? Get.find<ExploreController>()
        : Get.put(ExploreController());

    final cart = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    return Scaffold(
      backgroundColor: PKDesign.background,
      body: PKSafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            PKDesign.lg,
            PKDesign.md,
            PKDesign.lg,
            PKDesign.xxxl,
          ),
          children: [
            _buildHeader(),
            PKGap.vertical(PKDesign.md),
            _buildSearchBar(),
            PKGap.vertical(PKDesign.xl),
            _buildCategories(controller),
            PKGap.vertical(PKDesign.xl),
            _buildSeasonalBanner(controller),
            PKGap.vertical(PKDesign.xl),
            _buildBestSellers(controller, cart),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(child: Text('explore'.tr, style: PKDesign.headlineLarge)),
        PkIconButton(
          icon: Icons.dashboard_customize_outlined,
          background: PKDesign.surface,
          onTap: () => Get.toNamed(AppRoutes.costumerCategories),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return PKSearchBar(
      hint: 'searchProducts'.tr,
      readOnly: true,
      onTap: () => Get.toNamed(AppRoutes.costumerSearchFilterscreen),
      leadingIcon: Icon(
        Icons.search_rounded,
        size: 20,
        color: PKDesign.primary,
      ),
    );
  }

  Widget _buildCategories(ExploreController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PKSectionHeader(title: 'categories'.tr),
        PKGap.vertical(PKDesign.md),
        Obx(() {
          if (controller.categories.isEmpty) {
            return PKLoadingState(size: 24);
          }
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 14,
              crossAxisSpacing: 8,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (_, i) {
              final c = controller.categories[i];
              return PKCategoryCard(
                label: c.label,
                icon: c.icon,
                color: PKDesign.primary,
                onTap: () => controller.openCategory(c),
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildSeasonalBanner(ExploreController controller) {
    return Material(
      color: PKDesign.primary,
      borderRadius: BorderRadius.circular(PKDesign.radiusLg),
      child: InkWell(
        onTap: controller.openSeasonalPick,
        borderRadius: BorderRadius.circular(PKDesign.radiusLg),
        child: Container(
          padding: PKDesign.cardPadding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PKDesign.radiusLg),
            image: const DecorationImage(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1601493700631-2b16ec4b4716?w=800',
              ),
              fit: BoxFit.cover,
              opacity: 0.35,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: PKDesign.secondary,
                  borderRadius: BorderRadius.circular(PKDesign.radiusRound),
                ),
                child: Text(
                  'seasonalPicks'.tr.toUpperCase(),
                  style: PKDesign.overline.copyWith(
                    color: PKDesign.textOnSecondary,
                  ),
                ),
              ),
              PKGap.vertical(PKDesign.sm),
              const Text('Keo Romeat Mangoes', style: PKDesign.displayMedium),
              PKGap.vertical(PKDesign.xs),
              Text(
                'Harvested fresh today, from Kampong Speu orchards.',
                style: PKDesign.bodyMedium.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBestSellers(ExploreController controller, CartController cart) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PKSectionHeader(
          title: 'bestSellers'.tr,
          actionLabel: 'seeAll'.tr,
          onAction: () => Get.toNamed(AppRoutes.costumerSearchFilterscreen),
        ),
        PKGap.vertical(PKDesign.md),
        Obx(() {
          if (controller.isLoading.value) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: PKLoadingState(size: 24)),
            );
          }
          if (controller.errorMessage.value.isNotEmpty) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: PKErrorState(message: controller.errorMessage.value),
            );
          }
          if (controller.popularProducts.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: PKEmptyState(
                icon: Icons.shopping_basket_outlined,
                title: 'noProducts'.tr,
              ),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.popularProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (_, i) {
              final ProductModel p = controller.popularProducts[i];
              return PKProductCard(
                imageUrl: p.imageUrl,
                title: p.name,
                subtitle: p.farmName,
                price: p.price,
                unit: p.unit,
                farmName: p.farmName,
                rating: p.rating,
                onTap: () => controller.openProduct(p),
                onAddToCart: () => cart.addProduct(p),
              );
            },
          );
        }),
      ],
    );
  }
}
