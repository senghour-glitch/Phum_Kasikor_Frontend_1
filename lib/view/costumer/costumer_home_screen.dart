import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/costumer/costumer_cart_controller.dart';
import 'package:phum_kasikors/controller/costumer/costumer_home_controller.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/model/customer/costumer_farm_model.dart';
import 'package:phum_kasikors/model/customer/costumer_product_model.dart';
import 'package:phum_kasikors/widgets/ai_assistant/ai_assistant_compact_card.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class CostumerHomeScreen extends StatelessWidget {
  CostumerHomeScreen({super.key});

  final HomeController controller = Get.put(HomeController());
  final CartController cart = Get.put(CartController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PKDesign.background,
      body: PKSafeArea(
        child: RefreshIndicator(
          color: PKDesign.primary,
          onRefresh: controller.refreshHome,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.lg)),
              SliverToBoxAdapter(child: _buildHeroBanner()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.lg)),
              SliverToBoxAdapter(child: _buildSearchBar()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.md)),
              SliverToBoxAdapter(child: _buildCategories()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.xl)),
              SliverToBoxAdapter(child: _buildAiAssistant()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.xl)),
              SliverToBoxAdapter(child: _buildFeaturedFarmsSection()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.xl)),
              SliverToBoxAdapter(child: _buildFreshTodaySection()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.xl)),
              SliverToBoxAdapter(child: _buildNearYouSection()),
              SliverToBoxAdapter(child: PKGap.vertical(PKDesign.xxxl)),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Header ------------------------------------------------------------
  Widget _buildHeader() {
    return Obx(() {
      final user = controller.user.value;
      if (user == null) return const SizedBox.shrink();

      return Padding(
        padding: PKDesign.pagePadding,
        child: Row(
          children: [
            PKAvatar(
              imageUrl: user.avatarUrl,
              initials: user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              radius: PKDesign.avatarMd / 2,
            ),
            PKGap.horizontal(PKDesign.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${'greeting'.tr}, ${user.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PKDesign.headlineSmall,
                  ),
                  PKGap.vertical(PKDesign.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 13,
                        color: PKDesign.primary,
                      ),
                      PKGap.horizontal(3),
                      Expanded(
                        child: Text(
                          user.location.isEmpty ? 'Cambodia' : user.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PKDesign.caption,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PkIconButton(
              icon: Icons.notifications_none_rounded,
              background: PKDesign.surface,
              onTap: () => Get.toNamed(AppRoutes.costumerNotifications),
            ),
          ],
        ),
      );
    });
  }

  // ---- Hero Banner -------------------------------------------------------
  Widget _buildHeroBanner() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: PKPromotionalBanner(
        title: 'Fresh from\nCambodian farms',
        subtitle:
            'Discover the best local produce from trusted farmers near you',
        gradient: PKDesign.primaryGradient,
        action: Row(
          children: [
            const Icon(
              Icons.verified_rounded,
              size: 13,
              color: PKDesign.secondary,
            ),
            PKGap.horizontal(4),
            Text(
              'from'.tr,
              style: PKDesign.labelSmall.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Search Bar --------------------------------------------------------
  Widget _buildSearchBar() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: Row(
        children: [
          Expanded(
            child: PKSearchBar(
              hint: 'searchProducts'.tr,
              readOnly: true,
              onTap: controller.goToSearch,
              leadingIcon: Icon(
                Icons.search_rounded,
                size: 20,
                color: PKDesign.primary,
              ),
            ),
          ),
          PKGap.horizontal(PKDesign.sm),
          PkIconButton(
            icon: Icons.tune_rounded,
            size: 50,
            onTap: controller.openFilter,
            color: PKDesign.textOnPrimary,
            backgroundColor: PKDesign.primary,
          ),
        ],
      ),
    );
  }

  // ---- Categories --------------------------------------------------------
  Widget _buildCategories() {
    return Obx(() {
      return SizedBox(
        height: 78,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: PKDesign.pagePadding,
          itemCount: controller.categories.length,
          separatorBuilder: (_, _) => PKGap.horizontal(PKDesign.sm),
          itemBuilder: (_, index) {
            final category = controller.categories[index];
            final selected = controller.selectedFilter.value == category;

            return PKCategoryCard(
              label: category,
              icon: _categoryIcon(category),
              selected: selected,
              color: PKDesign.primary,
              onTap: () => controller.setFilter(category),
            );
          },
        ),
      );
    });
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'vegetables':
        return Icons.eco_rounded;
      case 'fruits':
        return Icons.apple_rounded;
      case 'grains':
        return Icons.grass_rounded;
      case 'herbs':
        return Icons.spa_rounded;
      case 'all':
      default:
        return Icons.grid_view_rounded;
    }
  }

  // ---- AI Assistant ------------------------------------------------------
  Widget _buildAiAssistant() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Padding(
          padding: PKDesign.pagePadding,
          child: SizedBox(
            height: 120,
            child: Center(child: PKLoadingState(size: 24)),
          ),
        );
      }
      if (controller.errorMessage.value.isNotEmpty) {
        return Padding(
          padding: PKDesign.pagePadding,
          child: PKErrorState(
            message: controller.errorMessage.value,
            onRetry: controller.refreshHome,
          ),
        );
      }
      return Padding(
        padding: PKDesign.pagePadding,
        child: const AiAssistantCompactCard(isFarmer: false),
      );
    });
  }

  // ---- Featured Farms Section --------------------------------------------
  Widget _buildFeaturedFarmsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PKSectionHeader(
          title: 'nearbyFarms'.tr,
          actionLabel: 'viewAll'.tr,
          onAction: () => Get.toNamed(AppRoutes.costumerExplorescreen),
        ),
        PKGap.vertical(PKDesign.md),
        Obx(() {
          if (controller.featuredFarms.isEmpty) {
            return Padding(
              padding: PKDesign.pagePadding,
              child: PKEmptyState(
                icon: Icons.agriculture_rounded,
                title: 'nearbyFarms'.tr,
                message: 'noResultsDesc'.tr,
              ),
            );
          }

          return SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: PKDesign.pagePadding,
              itemCount: controller.featuredFarms.length,
              separatorBuilder: (_, _) => PKGap.horizontal(PKDesign.md),
              itemBuilder: (_, index) {
                final FarmModel farm = controller.featuredFarms[index];
                return SizedBox(
                  width: 250,
                  child: PKFarmCard(
                    imageUrl: farm.imageUrl,
                    name: farm.name,
                    location: farm.location,
                    rating: farm.rating,
                    productCount: farm.productCount,
                    onTap: () => controller.openFarm(farm),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }

  // ---- Fresh Today Section -----------------------------------------------
  Widget _buildFreshTodaySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PKSectionHeader(title: 'seasonalPicks'.tr),
        PKGap.vertical(PKDesign.md),
        Obx(() {
          final products = _filteredProducts();

          if (products.isEmpty) {
            return Padding(
              padding: PKDesign.pagePadding,
              child: PKEmptyState(
                icon: Icons.shopping_basket_outlined,
                title: 'noResults'.tr,
                message: 'noResultsDesc'.tr,
              ),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: PKDesign.pagePadding,
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (_, index) {
              final ProductModel product = products[index];

              return PKProductCard(
                imageUrl: product.imageUrl,
                title: product.name,
                subtitle: product.farmName,
                price: product.price,
                unit: product.unit,
                farmName: product.farmName,
                rating: product.rating,
                onTap: () => controller.openProduct(product),
                onAddToCart: () {
                  cart.addProduct(product, quantity: 1);
                  PKSnackBar.showSuccess(
                    Get.context!,
                    'Added ${product.name} to cart',
                  );
                },
              );
            },
          );
        }),
      ],
    );
  }

  List<ProductModel> _filteredProducts() {
    final selected = controller.selectedFilter.value.toLowerCase();
    final all = controller.freshToday.toList();

    if (selected == 'all') return all;

    return all.where((product) {
      final category = product.category?.name.toLowerCase() ?? '';

      if (selected == 'vegetables') {
        return category.contains('vegetable') || category.contains('leafy');
      }
      if (selected == 'fruits') {
        return category.contains('fruit');
      }
      if (selected == 'grains') {
        return category.contains('grain') || category.contains('rice');
      }
      if (selected == 'herbs') {
        return category.contains('herb');
      }
      return category == selected;
    }).toList();
  }

  // ---- Near You Section --------------------------------------------------
  Widget _buildNearYouSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PKSectionHeader(title: 'nearbyFarms'.tr),
        PKGap.vertical(PKDesign.md),
        Obx(() {
          if (controller.nearYou.isEmpty) {
            return Padding(
              padding: PKDesign.pagePadding,
              child: PKEmptyState(
                icon: Icons.location_on_outlined,
                title: 'nearbyFarms'.tr,
                message: 'noResultsDesc'.tr,
              ),
            );
          }

          return Padding(
            padding: PKDesign.pagePadding,
            child: Column(
              children: controller.nearYou.map((farm) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: PKCard(
                    onTap: () => controller.openNearbyFarm(farm),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            PKDesign.radiusMd,
                          ),
                          child: SizedBox(
                            width: 62,
                            height: 62,
                            child: farm.imageUrl.isEmpty
                                ? Container(
                                    color: PKDesign.primaryLight,
                                    child: const Icon(
                                      Icons.agriculture_rounded,
                                      color: PKDesign.primary,
                                      size: 28,
                                    ),
                                  )
                                : Image.network(
                                    farm.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: PKDesign.primaryLight,
                                      child: const Icon(
                                        Icons.agriculture_rounded,
                                        color: PKDesign.primary,
                                        size: 28,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        PKGap.horizontal(PKDesign.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                farm.name,
                                style: PKDesign.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              PKGap.vertical(4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 13,
                                    color: PKDesign.primary,
                                  ),
                                  PKGap.horizontal(3),
                                  Expanded(
                                    child: Text(
                                      farm.location,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: PKDesign.caption,
                                    ),
                                  ),
                                ],
                              ),
                              PKGap.vertical(4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: PKDesign.star,
                                  ),
                                  PKGap.horizontal(3),
                                  Text(
                                    farm.rating.toStringAsFixed(1),
                                    style: PKDesign.labelSmall.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: PKDesign.primary,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }
}
