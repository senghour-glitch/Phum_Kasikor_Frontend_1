import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/color/color.dart';
import 'package:phum_kasikors/controller/costumer/costumer_cart_controller.dart';
import 'package:phum_kasikors/controller/costumer/costumer_search_controller.dart';
import 'package:phum_kasikors/core/theme/app_spacing.dart';
import 'package:phum_kasikors/model/customer/costumer_product_model.dart';
import 'package:phum_kasikors/widgets/common/pk_button.dart';
import 'package:phum_kasikors/widgets/common/pk_ui.dart';

class SearchView extends GetView<SearchFilterController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: TextField(
          controller: controller.searchField,
          textInputAction: TextInputAction.search,
          style: const TextStyle(
            fontFamily: 'KantumruyPro',
            fontSize: 15,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'searchProducts'.tr,
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 20,
              color: AppColors.primary,
            ),
            isDense: true,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          onSubmitted: (v) {
            controller.queryText.value = v;
            controller.runSearch();
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Obx(
                () => Wrap(
                  spacing: 8,
                  children: [
                    if (controller.isOrganicOnly.value)
                      _filterTag('organic'.tr, () {
                        controller.isOrganicOnly.value = false;
                        controller.runSearch();
                      }),
                    if (controller.isVegetablesOnly.value)
                      _filterTag('Vegetables'.tr, () {
                        controller.setVegetablesOnly(false);
                      }),
                    _filterTag(
                      'Under \$${controller.priceMax.value.toInt()}',
                      () {
                        controller.priceMax.value = 50;
                        controller.runSearch();
                      },
                    ),
                  ],
                ),
              ),
            ),
            Insets.gapSm,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(
                    () => Text(
                      '${controller.results.length} ${'products'.tr}',
                      style: const TextStyle(
                        fontFamily: 'KantumruyPro',
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showFilterSheet(context),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.filter_list_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'filter'.tr,
                          style: const TextStyle(
                            fontFamily: 'KantumruyPro',
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Insets.gapSm,
            Expanded(
              child: Obx(() {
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
                if (controller.results.isEmpty) {
                  return PkEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'noResults'.tr,
                    subtitle: 'noResultsDesc'.tr,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: controller.results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final ProductModel p = controller.results[i];

                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: Radii.rLg,
                        border: Border.all(color: AppColors.border),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: Radii.rMd,
                            child: SizedBox(
                              width: 58,
                              height: 58,
                              child: p.imageUrl.isEmpty
                                  ? const ColoredBox(
                                      color: AppColors.primaryLight,
                                      child: Icon(
                                        Icons.eco_rounded,
                                        color: AppColors.fresh,
                                      ),
                                    )
                                  : Image.network(
                                      p.imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          const ColoredBox(
                                            color: AppColors.primaryLight,
                                            child: Icon(
                                              Icons.eco_rounded,
                                              color: AppColors.fresh,
                                            ),
                                          ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => controller.openProduct(p),
                              behavior: HitTestBehavior.opaque,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'KantumruyPro',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Insets.gapXs,
                                  Text(
                                    p.priceLocal,
                                    style: const TextStyle(
                                      fontFamily: 'KantumruyPro',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Insets.gapXs,
                                  Text(
                                    'per ${p.unit}',
                                    style: const TextStyle(
                                      fontFamily: 'KantumruyPro',
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          PkIconButton(
                            icon: Icons.add_shopping_cart_rounded,
                            size: 40,
                            color: AppColors.textOnPrimary,
                            background: AppColors.primary,
                            onTap: () => cart.addProduct(p, quantity: 1),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterTag(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: Radii.rPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'KantumruyPro',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            behavior: HitTestBehavior.opaque,
            child: const Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: Radii.rPill,
                  ),
                ),
              ),
              Insets.gapLg,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'filter'.tr,
                    style: const TextStyle(
                      fontFamily: 'KantumruyPro',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: controller.clearFilters,
                    child: Text(
                      'reset'.tr,
                      style: const TextStyle(
                        fontFamily: 'KantumruyPro',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              Insets.gapMd,
              Text(
                '${'price'.tr}: \$${controller.priceMin.value.toInt()} - \$${controller.priceMax.value.toInt()}',
                style: const TextStyle(
                  fontFamily: 'KantumruyPro',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              RangeSlider(
                values: RangeValues(
                  controller.priceMin.value,
                  controller.priceMax.value,
                ),
                min: 0,
                max: 50,
                activeColor: AppColors.primary,
                onChanged: (v) => controller.updatePriceRange(v.start, v.end),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'organic'.tr,
                  style: const TextStyle(
                    fontFamily: 'KantumruyPro',
                    fontSize: 14,
                  ),
                ),
                value: controller.isOrganicOnly.value,
                onChanged: (v) {
                  controller.isOrganicOnly.value = v;
                  controller.runSearch();
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Vegetables'.tr,
                  style: const TextStyle(
                    fontFamily: 'KantumruyPro',
                    fontSize: 14,
                  ),
                ),
                value: controller.isVegetablesOnly.value,
                onChanged: (v) {
                  controller.setVegetablesOnly(v);
                },
              ),
              Insets.gapMd,
              PkButton(label: 'apply'.tr, onTap: Get.back),
            ],
          ),
        ),
      ),
    );
  }
}
