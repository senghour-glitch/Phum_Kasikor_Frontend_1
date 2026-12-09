import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/costumer/costumer_cart_controller.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class CustomerCartScreen extends GetView<CartController> {
  const CustomerCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PKDesign.background,
      appBar: PKAppBar(
        title: 'cart'.tr,
        actions: [
          Obx(
            () => controller.isEmpty
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: controller.clearCart,
                    child: Text(
                      'clearCart'.tr,
                      style: PKDesign.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PKDesign.error,
                      ),
                    ),
                  ),
          ),
          PKGap.horizontal(PKDesign.sm),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: PKLoadingState(size: 24));
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.errorMessage.value, style: PKDesign.bodySmall),
                PKGap.vertical(PKDesign.md),
                PKButton(label: 'retry'.tr, onPressed: controller.fetchCart),
              ],
            ),
          );
        }

        if (controller.isEmpty) {
          return PKEmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'cartEmpty'.tr,
            message: 'cartEmptyDesc'.tr,
            action: PKButton(
              label: 'explore'.tr,
              onPressed: () => Get.offAllNamed(AppRoutes.costumerHomescreen),
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  PKDesign.lg,
                  PKDesign.md,
                  PKDesign.lg,
                  PKDesign.lg,
                ),
                itemCount: controller.items.length,
                separatorBuilder: (_, _) => PKGap.vertical(PKDesign.sm),
                itemBuilder: (_, index) {
                  final item = controller.items[index];
                  final product = item.product;
                  return _CartItemCard(
                    item: item,
                    product: product,
                    onQuantityChanged: (v) {
                      final diff = v - item.quantity;
                      for (var i = 0; i < diff.abs(); i++) {
                        diff > 0
                            ? controller.increaseQuantity(product.id.toString())
                            : controller.decreaseQuantity(
                                product.id.toString(),
                              );
                      }
                    },
                    onRemove: () =>
                        controller.removeProduct(product.id.toString()),
                  );
                },
              ),
            ),
            _buildBottomBar(),
          ],
        );
      }),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        PKDesign.lg,
        PKDesign.md,
        PKDesign.lg,
        PKDesign.md,
      ),
      decoration: BoxDecoration(
        color: PKDesign.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: PKDesign.primaryDark.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('total'.tr, style: PKDesign.caption),
                  PKGap.vertical(PKDesign.xs),
                  PKPrice(
                    price: controller.totalPrice,
                    priceStyle: PKDesign.displayMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: PKDesign.primary,
                    ),
                  ),
                ],
              ),
            ),
            PKGap.horizontal(PKDesign.md),
            SizedBox(
              width: 170,
              child: PKButton(
                label: 'checkout'.tr,
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Get.toNamed(AppRoutes.costumerCheckoutscreen),
                isFullWidth: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final dynamic product;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.product,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return PKCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(PKDesign.radiusMd),
            child: SizedBox(
              width: 70,
              height: 70,
              child: product.imageUrl.isEmpty
                  ? Container(
                      color: PKDesign.primaryLight,
                      child: const Icon(
                        Icons.eco_rounded,
                        color: PKDesign.primary,
                      ),
                    )
                  : Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: PKDesign.primaryLight,
                        child: const Icon(
                          Icons.eco_rounded,
                          color: PKDesign.primary,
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
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PKDesign.titleMedium,
                ),
                PKGap.vertical(PKDesign.xs),
                PKPrice(
                  price: product.price,
                  priceStyle: PKDesign.labelLarge.copyWith(
                    color: PKDesign.primary,
                  ),
                ),
                PKGap.vertical(PKDesign.sm),
                PKQuantityStepper(
                  value: item.quantity,
                  min: 1,
                  max: 99,
                  onChanged: onQuantityChanged,
                ),
              ],
            ),
          ),
          PkIconButton(
            icon: Icons.delete_outline_rounded,
            size: 38,
            color: PKDesign.error,
            backgroundColor: PKDesign.background,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
