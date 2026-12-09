import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/costumer/costumer_product_detail_controller.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class CostumerProductDetailView extends GetView<ProductDetailController> {
  const CostumerProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PKDesign.background,
      body: CustomScrollView(
        slivers: [
          _buildImageHeader(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                PKDesign.lg,
                0,
                PKDesign.lg,
                140,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProductHeader(),
                  PKGap.vertical(PKDesign.lg),
                  _buildFarmCard(),
                  PKGap.vertical(PKDesign.lg),
                  _buildInfoRow(),
                  PKGap.vertical(PKDesign.lg),
                  _buildDescription(),
                  PKGap.vertical(PKDesign.lg),
                  _buildReviews(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // ---- Image header ------------------------------------------------------
  Widget _buildImageHeader(BuildContext context) {
    final product = controller.product;
    final imageUrl = product.imageUrl;

    return SliverAppBar(
      expandedHeight: 340,
      pinned: true,
      elevation: 0,
      backgroundColor: PKDesign.primary,
      leading: Padding(
        padding: const EdgeInsets.all(10),
        child: _roundButton(
          icon: Icons.arrow_back_rounded,
          onTap: () => Get.back(),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: _roundButton(
            icon: Icons.favorite_border_rounded,
            onTap: () {},
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl.isNotEmpty)
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _imagePlaceholder(),
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : _imagePlaceholder(loading: true),
              )
            else
              _imagePlaceholder(),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 120,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.45),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: PKDesign.lg,
              bottom: PKDesign.lg + 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: PKDesign.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(PKDesign.radiusRound),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.eco_rounded,
                      size: 14,
                      color: PKDesign.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'fresh'.tr,
                      style: PKDesign.overline.copyWith(
                        color: PKDesign.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: PKDesign.textOnPrimary, size: 21),
        ),
      ),
    );
  }

  Widget _imagePlaceholder({bool loading = false}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [PKDesign.primaryLight, PKDesign.surfaceMuted],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              )
            : Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: PKDesign.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  size: 44,
                  color: PKDesign.primary,
                ),
              ),
      ),
    );
  }

  // ---- Product header ------------------------------------------------------
  Widget _buildProductHeader() {
    final product = controller.product;

    return Transform.translate(
      offset: const Offset(0, -14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(product.name, style: PKDesign.displayMedium),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: PKDesign.secondaryLight,
                  borderRadius: BorderRadius.circular(PKDesign.radiusMd),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: PKDesign.star,
                      size: 16,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: PKDesign.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          PKGap.vertical(PKDesign.sm),
          Row(
            children: [PKPrice(price: product.price, unit: product.unit)],
          ),
        ],
      ),
    );
  }

  // ---- Farm card -----------------------------------------------------------
  Widget _buildFarmCard() {
    final product = controller.product;
    final farmName = product.farmName;

    return PKCard(
      onTap: () {},
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: PKDesign.primaryLight,
              borderRadius: BorderRadius.circular(PKDesign.radiusMd),
            ),
            child: const Icon(
              Icons.agriculture_rounded,
              color: PKDesign.primary,
              size: 24,
            ),
          ),
          PKGap.horizontal(PKDesign.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('from'.tr, style: PKDesign.caption),
                PKGap.vertical(2),
                Text(
                  farmName.isEmpty ? 'local'.tr : farmName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PKDesign.titleMedium,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: PKDesign.textSecondary,
          ),
        ],
      ),
    );
  }

  // ---- Info row --------------------------------------------------------------
  Widget _buildInfoRow() {
    final product = controller.product;

    return Row(
      children: [
        Expanded(
          child: _infoCard(
            icon: Icons.inventory_2_outlined,
            title: 'inStock'.tr,
            value:
                '${_formatQuantity(product.quantityAvailable)} ${product.unit}',
            iconColor: PKDesign.primary,
            background: PKDesign.primaryLight,
          ),
        ),
        PKGap.horizontal(PKDesign.sm),
        Expanded(
          child: _infoCard(
            icon: Icons.eco_outlined,
            title: 'organic'.tr,
            value: product.farmingMethod?.isNotEmpty == true
                ? product.farmingMethod!
                : 'Local',
            iconColor: PKDesign.accentOrange,
            background: PKDesign.secondaryLight,
          ),
        ),
        PKGap.horizontal(PKDesign.sm),
        Expanded(
          child: _infoCard(
            icon: Icons.category_outlined,
            title: 'category'.tr,
            value: product.category?.name ?? 'Produce',
            iconColor: PKDesign.info,
            background: const Color(0xFFE3F2FD),
          ),
        ),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color iconColor,
    required Color background,
  }) {
    return PKCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(PKDesign.radiusSm),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          PKGap.vertical(PKDesign.sm),
          Text(title, style: PKDesign.caption),
          PKGap.vertical(2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PKDesign.labelMedium.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  String _formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  // ---- Description -------------------------------------------------------------
  Widget _buildDescription() {
    final description = controller.product.description.trim();
    if (description.isEmpty) return const SizedBox.shrink();

    return _sectionCard(
      title: 'description'.tr,
      icon: Icons.info_outline_rounded,
      child: Text(
        description,
        style: PKDesign.bodyMedium.copyWith(color: PKDesign.textSecondary),
      ),
    );
  }

  // ---- Reviews -------------------------------------------------------------------
  Widget _buildReviews() {
    return Obx(() {
      final reviews = controller.reviews;

      return _sectionCard(
        title: 'reviews'.tr,
        icon: Icons.star_outline_rounded,
        trailing: reviews.isEmpty
            ? null
            : Text(
                '${reviews.length}',
                style: PKDesign.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: PKDesign.primary,
                ),
              ),
        child: reviews.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.rate_review_outlined,
                      color: PKDesign.textSecondary,
                      size: 20,
                    ),
                    PKGap.horizontal(9),
                    Expanded(
                      child: Text(
                        'No reviews yet. Be the first to review this product.',
                        style: PKDesign.bodySmall,
                      ),
                    ),
                  ],
                ),
              )
            : Column(children: reviews.take(3).map(_reviewTile).toList()),
      );
    });
  }

  Widget _reviewTile(dynamic review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: PKDesign.background,
        borderRadius: BorderRadius.circular(PKDesign.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 17,
            backgroundColor: PKDesign.primaryLight,
            child: Icon(
              Icons.person_rounded,
              color: PKDesign.primary,
              size: 18,
            ),
          ),
          PKGap.horizontal(PKDesign.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_reviewName(review), style: PKDesign.labelMedium),
                PKGap.vertical(3),
                Row(
                  children: List.generate(
                    5,
                    (index) => const Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: PKDesign.star,
                    ),
                  ),
                ),
                PKGap.vertical(5),
                Text(
                  _reviewComment(review),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: PKDesign.bodySmall.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _reviewName(dynamic review) {
    try {
      final user = review.user;
      if (user != null && user.name != null) {
        return user.name.toString();
      }
    } catch (_) {}
    return 'customer'.tr;
  }

  String _reviewComment(dynamic review) {
    try {
      final comment = review.comment;
      if (comment != null && comment.toString().trim().isNotEmpty) {
        return comment.toString();
      }
    } catch (_) {}
    try {
      final comment = review.review;
      if (comment != null && comment.toString().trim().isNotEmpty) {
        return comment.toString();
      }
    } catch (_) {}
    return 'Great product from a local farmer.';
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return PKCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: PKDesign.primary),
              PKGap.horizontal(8),
              Expanded(child: Text(title, style: PKDesign.headlineSmall)),
              ?trailing,
            ],
          ),
          PKGap.vertical(PKDesign.md),
          child,
        ],
      ),
    );
  }

  // ---- Bottom bar ------------------------------------------------------------------
  Widget _buildBottomBar() {
    return Obx(() {
      final quantity = controller.quantity.value;
      final total = controller.totalPrice;
      final available = controller.product.quantityAvailable;
      final canAdd = available >= quantity && available > 0;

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
              PKQuantityStepper(
                value: quantity,
                onChanged: (v) {
                  final diff = v - controller.quantity.value;
                  for (var i = 0; i < diff.abs(); i++) {
                    diff > 0 ? controller.increment() : controller.decrement();
                  }
                },
              ),
              PKGap.horizontal(PKDesign.md),
              Expanded(
                child: PKButton(
                  label: available <= 0
                      ? 'outOfStock'.tr
                      : '${'addToCart'.tr} · \$${total.toStringAsFixed(2)}',
                  icon: Icons.add_shopping_cart_rounded,
                  onPressed: canAdd ? controller.addToCart : null,
                  isFullWidth: true,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
