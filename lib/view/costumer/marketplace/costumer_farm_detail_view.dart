import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/color/color.dart';
import 'package:phum_kasikors/controller/costumer/costumer_cart_controller.dart';
import 'package:phum_kasikors/controller/costumer/costumer_farm_detail_controller.dart';
import 'package:phum_kasikors/core/theme/app_spacing.dart';
import 'package:phum_kasikors/model/customer/costumer_product_model.dart';
import 'package:phum_kasikors/widgets/common/pk_product_card.dart';
import 'package:phum_kasikors/widgets/common/pk_section.dart';
import 'package:phum_kasikors/widgets/costumer/rating_stars.dart';

class CostumerFarmDetailView extends GetView<FarmDetailController> {
  const CostumerFarmDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2.4),
            );
          }
          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Text(
                controller.errorMessage.value,
                style: const TextStyle(
                  fontFamily: 'KantumruyPro',
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          final farm = controller.farm;
          if (farm == null) {
            return const Center(child: Text('Farm not found'));
          }

          return NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                elevation: 0,
                backgroundColor: AppColors.primary,
                leading: const BackButton(color: AppColors.textOnPrimary),
                flexibleSpace: FlexibleSpaceBar(
                  background: farm.imageUrl.isEmpty
                      ? Container(
                          color: AppColors.primary,
                          child: const Icon(
                            Icons.agriculture_rounded,
                            size: 56,
                            color: Colors.white54,
                          ),
                        )
                      : Image.network(
                          farm.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: AppColors.primary,
                            child: const Icon(
                              Icons.agriculture_rounded,
                              size: 56,
                              color: Colors.white54,
                            ),
                          ),
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    farm.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'KantumruyPro',
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                          Obx(
                            () => Material(
                              color: controller.isFollowing.value
                                  ? AppColors.primary
                                  : Colors.transparent,
                              borderRadius: Radii.rPill,
                              child: InkWell(
                                onTap: controller.toggleFollow,
                                borderRadius: Radii.rPill,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: Radii.rPill,
                                    border: Border.all(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  child: Text(
                                    controller.isFollowing.value
                                        ? 'Following'
                                        : 'Follow',
                                    style: TextStyle(
                                      fontFamily: 'KantumruyPro',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: controller.isFollowing.value
                                          ? AppColors.textOnPrimary
                                          : AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Insets.gapXs,
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 13,
                            color: AppColors.fresh,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              farm.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'KantumruyPro',
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Insets.gapSm,
                      Row(
                        children: [
                          RatingStars(
                            rating: farm.rating,
                            reviewCount: controller.reviews.length,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${controller.products.length} ${'products'.tr}',
                            style: const TextStyle(
                              fontFamily: 'KantumruyPro',
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  const TabBar(
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicatorColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontFamily: 'KantumruyPro',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontFamily: 'KantumruyPro',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: [
                      Tab(text: 'Products'),
                      Tab(text: 'About'),
                      Tab(text: 'Reviews'),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                _ProductsTab(controller: controller, cart: cart),
                const _AboutTab(),
                _ReviewsTab(controller: controller),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _ProductsTab extends StatelessWidget {
  final FarmDetailController controller;
  final CartController cart;

  const _ProductsTab({required this.controller, required this.cart});

  static const _categories = ['All', 'Vegetables', 'Fruits', 'Rice'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Obx(
          () => SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = _categories[i];
                final selected = controller.selectedCategory.value == c;
                return PkChoiceChip(
                  label: c.tr,
                  selected: selected,
                  onTap: () => controller.filterByCategory(c),
                );
              },
            ),
          ),
        ),
        Insets.gapMd,
        Obx(() {
          if (controller.products.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'noProducts'.tr,
                  style: const TextStyle(
                    fontFamily: 'KantumruyPro',
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.62,
            ),
            itemBuilder: (_, i) {
              final ProductModel p = controller.products[i];
              return PkProductCard(
                imageUrl: p.imageUrl,
                title: p.name,
                subtitle: p.description,
                price: p.price.toString(),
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

class _AboutTab extends StatelessWidget {
  const _AboutTab();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FarmDetailController>();
    final farm = controller.farm;
    if (farm == null) {
      return const Center(child: Text('Farm not found'));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          'aboutFarm'.tr,
          style: const TextStyle(
            fontFamily: 'KantumruyPro',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        Insets.gapSm,
        Text(
          farm.description.isEmpty
              ? 'No description provided yet.'
              : farm.description,
          style: const TextStyle(
            fontFamily: 'KantumruyPro',
            fontSize: 14,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
        Insets.gapLg,
        Container(
          padding: Insets.card,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: Radii.rLg,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primaryLight,
                backgroundImage:
                    farm.coverImage?.isNotEmpty == true &&
                        farm.coverImage != null
                    ? NetworkImage(farm.coverImage!)
                    : null,
                child:
                    farm.coverImage?.isNotEmpty == true &&
                        farm.coverImage != null
                    ? null
                    : const Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farm.name,
                      style: const TextStyle(
                        fontFamily: 'KantumruyPro',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Insets.gapXs,
                    Text(
                      'farmer'.tr,
                      style: const TextStyle(
                        fontFamily: 'KantumruyPro',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phone_rounded,
                  color: AppColors.primary,
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final FarmDetailController controller;
  const _ReviewsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller.reviews.isEmpty) {
      return Center(
        child: Text(
          'noReviews'.tr,
          style: const TextStyle(
            fontFamily: 'KantumruyPro',
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: controller.reviews.length,
      separatorBuilder: (context, index) =>
          const Divider(color: AppColors.divider, height: 20),
      itemBuilder: (_, i) {
        final r = controller.reviews[i];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryLight,
              child: Icon(
                Icons.person_rounded,
                color: AppColors.primary,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        r.reviewerName,
                        style: const TextStyle(
                          fontFamily: 'KantumruyPro',
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      RatingStars(rating: r.rating),
                    ],
                  ),
                  Insets.gapXs,
                  Text(
                    r.comment,
                    style: const TextStyle(
                      fontFamily: 'KantumruyPro',
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: AppColors.background, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar;
}
