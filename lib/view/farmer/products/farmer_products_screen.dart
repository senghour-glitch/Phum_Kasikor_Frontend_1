import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/farmer/farm_controller.dart';
import 'package:phum_kasikors/controller/farmer/product_controller.dart';
import 'package:phum_kasikors/model/farmer/product_model.dart';
import 'package:phum_kasikors/view/farmer/products/farmer_add_product_screen.dart';
import 'package:phum_kasikors/view/farmer/products/farmer_product_detail_screen.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class FarmerProductsScreen extends StatefulWidget {
  const FarmerProductsScreen({super.key, this.farmId});

  final String? farmId;

  @override
  State<FarmerProductsScreen> createState() => _FarmerProductsScreenState();
}

class _FarmerProductsScreenState extends State<FarmerProductsScreen> {
  late final FarmerProductController productController;
  late final FarmController farmController;

  String farmId = '';
  bool _initializing = true;

  @override
  void initState() {
    super.initState();

    productController = Get.isRegistered<FarmerProductController>()
        ? Get.find<FarmerProductController>()
        : Get.put(FarmerProductController());

    farmController = Get.isRegistered<FarmController>()
        ? Get.find<FarmController>()
        : Get.put(FarmController());

    _initialize();
  }

  Future<void> _initialize() async {
    try {
      String? resolvedFarmId;

      if (widget.farmId != null && widget.farmId!.trim().isNotEmpty) {
        resolvedFarmId = widget.farmId!.trim();
      }

      if (resolvedFarmId == null) {
        final arguments = Get.arguments;
        if (arguments is String && arguments.trim().isNotEmpty) {
          resolvedFarmId = arguments.trim();
        }
        if (arguments is Map) {
          final value = arguments['farmId']?.toString().trim();
          if (value != null && value.isNotEmpty) {
            resolvedFarmId = value;
          }
        }
      }

      if (resolvedFarmId == null) {
        debugPrint('PRODUCTS: No farm ID supplied. Resolving farm...');
        resolvedFarmId = await farmController.ensureFarmId();
      }

      if (resolvedFarmId == null || resolvedFarmId.trim().isEmpty) {
        debugPrint('PRODUCTS: Could not resolve farm ID.');
        if (mounted) {
          setState(() {
            farmId = '';
          });
        }
        return;
      }

      farmId = resolvedFarmId.trim();
      debugPrint('PRODUCTS: Loading products for farm $farmId');

      await productController.loadProducts(farmId);
    } catch (e) {
      debugPrint('PRODUCTS INITIALIZATION ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          _initializing = false;
        });
      }
    }
  }

  Future<void> _refresh() async {
    try {
      String? resolvedFarmId = farmId;
      if (resolvedFarmId.isEmpty) {
        resolvedFarmId = await farmController.ensureFarmId();
      }
      if (resolvedFarmId == null || resolvedFarmId.trim().isEmpty) {
        return;
      }
      farmId = resolvedFarmId.trim();
      await productController.refreshProducts(farmId);
    } catch (e) {
      debugPrint('PRODUCTS REFRESH ERROR: $e');
    }
  }

  Future<void> _openAddProduct() async {
    String? resolvedFarmId = farmId;
    if (resolvedFarmId.isEmpty) {
      resolvedFarmId = await farmController.ensureFarmId();
    }
    if (resolvedFarmId == null || resolvedFarmId.trim().isEmpty) {
      PKSnackBar.showError(
        Get.context!,
        farmController.errorMessage.value.isNotEmpty
            ? farmController.errorMessage.value
            : 'Please complete your farm setup first.',
      );
      return;
    }
    farmId = resolvedFarmId.trim();
    debugPrint('PRODUCTS: Opening Add Product with farm $farmId');

    final result = await Get.to(() => FarmerAddProductScreen(farmId: farmId));
    if (result == true) {
      await productController.refreshProducts(farmId);
    }
  }

  void _openProduct(ProductModel product) {
    if (farmId.isEmpty) return;
    Get.to(
      () => FarmerProductDetailScreen(farmId: farmId, productId: product.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PKDesign.background,
      appBar: PKAppBar(
        title: 'My Products',
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _initializing ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
            color: PKDesign.primary,
          ),
        ],
      ),
      floatingActionButton: _initializing || farmId.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAddProduct,
              backgroundColor: PKDesign.primary,
              foregroundColor: PKDesign.textOnPrimary,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Product'),
            ),
      body: Obx(() {
        if (_initializing) {
          return const Center(child: PKLoadingState(size: 24));
        }

        if (farmId.isEmpty) {
          return _ErrorView(
            message: farmController.errorMessage.value.isNotEmpty
                ? farmController.errorMessage.value
                : 'No farm was found for your account.',
            onRetry: _initialize,
          );
        }

        if (productController.isLoading.value &&
            productController.products.isEmpty) {
          return const Center(child: PKLoadingState(size: 24));
        }

        if (productController.errorMessage.value.isNotEmpty &&
            productController.products.isEmpty) {
          return _ErrorView(
            message: productController.errorMessage.value,
            onRetry: _refresh,
          );
        }

        if (productController.products.isEmpty) {
          return _EmptyProducts(
            onAddProduct: _openAddProduct,
            onRefresh: _refresh,
          );
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: _refresh,
              color: PKDesign.primary,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  PKDesign.lg,
                  PKDesign.md,
                  PKDesign.lg,
                  PKDesign.xxxl,
                ),
                itemCount: productController.products.length,
                separatorBuilder: (_, _) => PKGap.vertical(PKDesign.md),
                itemBuilder: (_, index) {
                  final product = productController.products[index];
                  return _ProductCard(
                    product: product,
                    onTap: () => _openProduct(product),
                  );
                },
              ),
            ),
            if (productController.isLoading.value)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  color: PKDesign.primary,
                  backgroundColor: PKDesign.primaryLight,
                ),
              ),
          ],
        );
      }),
    );
  }
}

// ============================================================================
// PRODUCT CARD
// ============================================================================

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = product.images.isNotEmpty ? product.images.first.image : '';

    return PKCard(
      onTap: onTap,
      elevated: true,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _ProductImage(image: image),
          PKGap.horizontal(PKDesign.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: PKDesign.titleLarge,
                      ),
                    ),
                    PKGap.horizontal(PKDesign.sm),
                    _StatusBadge(active: product.isActive),
                  ],
                ),
                PKGap.vertical(PKDesign.sm),
                Row(
                  children: [
                    const Icon(
                      Icons.sell_outlined,
                      size: 15,
                      color: PKDesign.primary,
                    ),
                    PKGap.horizontal(5),
                    PKPrice(price: product.price, unit: product.unit),
                  ],
                ),
                PKGap.vertical(6),
                Row(
                  children: [
                    Icon(
                      product.isInStock
                          ? Icons.inventory_2_outlined
                          : Icons.inventory_2_outlined,
                      size: 15,
                      color: product.isInStock
                          ? PKDesign.success
                          : PKDesign.error,
                    ),
                    PKGap.horizontal(5),
                    Text(
                      product.isInStock
                          ? '${product.quantityAvailable} ${product.unit} in stock'
                          : 'Out of stock',
                      style: PKDesign.caption.copyWith(
                        color: product.isInStock
                            ? PKDesign.success
                            : PKDesign.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PKGap.horizontal(PKDesign.sm),
          const Icon(
            Icons.chevron_right_rounded,
            color: PKDesign.textSecondary,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PRODUCT IMAGE
// ============================================================================

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    if (image.trim().isEmpty) {
      return _placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        image,
        width: 78,
        height: 78,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _placeholder(loading: true);
        },
        errorBuilder: (_, _, _) => _placeholder(broken: true),
      ),
    );
  }

  Widget _placeholder({bool loading = false, bool broken = false}) {
    return Container(
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        color: PKDesign.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        loading
            ? Icons.image_outlined
            : broken
            ? Icons.broken_image_outlined
            : Icons.eco_outlined,
        color: PKDesign.primary,
        size: 30,
      ),
    );
  }
}

// ============================================================================
// STATUS BADGE
// ============================================================================

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active
            ? PKDesign.success.withValues(alpha: 0.12)
            : PKDesign.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(PKDesign.radiusRound),
      ),
      child: Text(
        active ? 'Active' : 'Inactive',
        style: PKDesign.overline.copyWith(
          color: active ? PKDesign.success : PKDesign.error,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ============================================================================
// EMPTY PRODUCTS
// ============================================================================

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts({required this.onAddProduct, required this.onRefresh});

  final VoidCallback onAddProduct;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: PKDesign.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        children: [
          PKGap.vertical(90),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: PKDesign.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco_outlined,
              size: 52,
              color: PKDesign.primary,
            ),
          ),
          PKGap.vertical(PKDesign.xl),
          Center(
            child: Text('No products yet', style: PKDesign.headlineMedium),
          ),
          PKGap.vertical(PKDesign.sm),
          Text(
            'Add products from your farm so customers can discover and purchase your fresh produce.',
            textAlign: TextAlign.center,
            style: PKDesign.bodyMedium,
          ),
          PKGap.vertical(PKDesign.xl),
          SizedBox(
            height: 50,
            child: PKButton(
              label: 'Add Your First Product',
              icon: Icons.add_rounded,
              onPressed: onAddProduct,
              isFullWidth: true,
            ),
          ),
          PKGap.vertical(PKDesign.xl),
        ],
      ),
    );
  }
}

// ============================================================================
// ERROR VIEW
// ============================================================================

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: PKDesign.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 38,
                color: PKDesign.error,
              ),
            ),
            PKGap.vertical(PKDesign.md),
            Text(
              'Could not load products',
              style: PKDesign.headlineSmall,
              textAlign: TextAlign.center,
            ),
            PKGap.vertical(PKDesign.sm),
            Text(message, textAlign: TextAlign.center, style: PKDesign.caption),
            PKGap.vertical(PKDesign.md),
            PKButton(
              label: 'Try Again',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }
}
