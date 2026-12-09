import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/farmer/order_controller.dart';
import 'package:phum_kasikors/model/farmer/order_model.dart';
import 'package:phum_kasikors/view/farmer/orders/farmer_order_detail_screen.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class FarmerOrdersScreen extends StatefulWidget {
  const FarmerOrdersScreen({super.key});

  @override
  State<FarmerOrdersScreen> createState() => _FarmerOrdersScreenState();
}

class _FarmerOrdersScreenState extends State<FarmerOrdersScreen> {
  late final OrderController controller;

  int selectedFilter = 0;

  static const List<String> filters = [
    'All',
    'Pending',
    'Confirmed',
    'Packed',
    'Out for Delivery',
    'Delivered',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();

    if (Get.isRegistered<OrderController>()) {
      controller = Get.find<OrderController>();
    } else {
      controller = Get.put(OrderController());
    }
  }

  List<OrderModel> get filteredOrders {
    final allOrders = controller.orders.toList();

    switch (selectedFilter) {
      case 1:
        return allOrders.where((order) => order.status == 'pending').toList();
      case 2:
        return allOrders.where((order) => order.status == 'confirmed').toList();
      case 3:
        return allOrders.where((order) => order.isPacked).toList();
      case 4:
        return allOrders
            .where((order) => order.status == 'out_for_delivery')
            .toList();
      case 5:
        return allOrders
            .where(
              (order) =>
                  order.status == 'delivered' || order.status == 'completed',
            )
            .toList();
      case 6:
        return allOrders.where((order) => order.status == 'cancelled').toList();
      default:
        return allOrders;
    }
  }

  Future<void> refreshOrders() async {
    await controller.refreshOrders();
  }

  void openOrder(OrderModel order) {
    Get.to(() => FarmerOrderDetailScreen(orderId: order.orderId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PKDesign.background,
      appBar: PKAppBar(
        title: 'Orders',
        actions: [
          Obx(
            () => IconButton(
              onPressed: controller.isLoading.value ? null : refreshOrders,
              tooltip: 'Refresh orders',
              icon: controller.isLoading.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: PKDesign.primary,
                      ),
                    )
                  : const Icon(Icons.refresh_rounded, color: PKDesign.primary),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.orders.isEmpty) {
          return const Center(child: PKLoadingState(size: 24));
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.orders.isEmpty) {
          return _ErrorState(
            message: controller.errorMessage.value,
            onRetry: controller.loadOrders,
          );
        }

        return RefreshIndicator(
          color: PKDesign.primary,
          onRefresh: refreshOrders,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildFilters()),
              if (controller.errorMessage.value.isNotEmpty)
                SliverToBoxAdapter(child: _buildInlineError()),
              if (filteredOrders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyOrdersState(filter: filters[selectedFilter]),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    PKDesign.lg,
                    PKDesign.md,
                    PKDesign.lg,
                    PKDesign.xl,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final order = filteredOrders[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _OrderCard(
                          order: order,
                          onTap: () => openOrder(order),
                        ),
                      );
                    }, childCount: filteredOrders.length),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: PKDesign.pagePadding,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Manage your orders', style: PKDesign.headlineSmall),
                PKGap.vertical(4),
                Obx(
                  () => Text(
                    '${controller.orders.length} total orders',
                    style: PKDesign.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: PKDesign.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: PKDesign.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: PKDesign.lg),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) => PKGap.horizontal(PKDesign.sm),
        itemBuilder: (context, index) {
          final selected = selectedFilter == index;
          return GestureDetector(
            onTap: () => setState(() => selectedFilter = index),
            child: AnimatedContainer(
              duration: PKDesign.fastAnimation,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: selected ? PKDesign.primary : PKDesign.surface,
                borderRadius: BorderRadius.circular(PKDesign.radiusRound),
                border: Border.all(
                  color: selected ? PKDesign.primary : PKDesign.border,
                ),
              ),
              child: Text(
                filters[index],
                style: PKDesign.labelSmall.copyWith(
                  color: selected ? PKDesign.textOnPrimary : PKDesign.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInlineError() {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        PKDesign.lg,
        PKDesign.md,
        PKDesign.lg,
        PKDesign.sm,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PKDesign.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: PKDesign.error,
            size: 20,
          ),
          PKGap.horizontal(8),
          Expanded(
            child: Text(
              controller.errorMessage.value,
              style: PKDesign.bodySmall.copyWith(color: PKDesign.error),
            ),
          ),
          IconButton(
            onPressed: controller.clearError,
            icon: const Icon(
              Icons.close_rounded,
              color: PKDesign.error,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// ORDER CARD
// ================================================================

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PKCard(
      onTap: onTap,
      elevated: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: PKDesign.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: PKDesign.primary,
                ),
              ),
              PKGap.horizontal(PKDesign.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.orderId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PKDesign.titleMedium,
                    ),
                    PKGap.vertical(4),
                    Text(
                      _customerName(order),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PKDesign.bodySmall,
                    ),
                  ],
                ),
              ),
              PKGap.horizontal(PKDesign.sm),
              _FarmerStatusBadge(status: order.status),
            ],
          ),
          PKGap.vertical(PKDesign.md),
          const Divider(height: 1, color: PKDesign.border),
          PKGap.vertical(PKDesign.md),
          Row(
            children: [
              Expanded(
                child: _InfoItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'Items',
                  value: '${order.itemCount}',
                ),
              ),
              Expanded(
                child: _InfoItem(
                  icon: Icons.payments_outlined,
                  label: 'Total',
                  value: _formatRiel(order.total),
                ),
              ),
            ],
          ),
          PKGap.vertical(PKDesign.md),
          Row(
            children: [
              Icon(
                order.paymentVerified
                    ? Icons.check_circle_rounded
                    : Icons.pending_rounded,
                size: 16,
                color: order.paymentVerified
                    ? PKDesign.primary
                    : Colors.orange.shade700,
              ),
              PKGap.horizontal(6),
              Text(
                order.paymentVerified ? 'Payment received' : 'Payment pending',
                style: PKDesign.labelSmall.copyWith(
                  color: order.paymentVerified
                      ? PKDesign.primary
                      : Colors.orange.shade700,
                ),
              ),
              const Spacer(),
              Text(
                order.paymentMethod.trim().isEmpty
                    ? 'Payment'
                    : order.paymentMethod,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PKDesign.caption,
              ),
            ],
          ),
          PKGap.vertical(PKDesign.md),
          Row(
            children: [
              const Spacer(),
              Text(
                'View order',
                style: PKDesign.labelMedium.copyWith(color: PKDesign.primary),
              ),
              PKGap.horizontal(4),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: PKDesign.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _customerName(OrderModel order) {
    final name = order.customerName.trim();
    return name.isEmpty ? 'Customer' : name;
  }

  String _formatRiel(double value) {
    final rounded = value.round().toString();
    final formatted = rounded.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    return '៛$formatted';
  }
}

// ================================================================
// INFO ITEM
// ================================================================

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: PKDesign.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: PKDesign.primary),
        ),
        PKGap.horizontal(8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: PKDesign.overline.copyWith(
                  color: PKDesign.textSecondary,
                ),
              ),
              PKGap.vertical(2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PKDesign.labelMedium.copyWith(color: PKDesign.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ================================================================
// FARMER STATUS BADGE
// ================================================================

class _FarmerStatusBadge extends StatelessWidget {
  const _FarmerStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _backgroundColor(normalized),
        borderRadius: BorderRadius.circular(PKDesign.radiusRound),
      ),
      child: Text(
        _displayStatus(normalized),
        style: PKDesign.overline.copyWith(
          color: _foregroundColor(normalized),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Color _backgroundColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange.withValues(alpha: 0.12);
      case 'confirmed':
        return Colors.blue.withValues(alpha: 0.12);
      case 'packed':
      case 'preparing':
      case 'ready':
        return Colors.indigo.withValues(alpha: 0.12);
      case 'out_for_delivery':
        return Colors.purple.withValues(alpha: 0.12);
      case 'delivered':
      case 'completed':
        return PKDesign.primary.withValues(alpha: 0.12);
      case 'cancelled':
      case 'canceled':
        return Colors.red.withValues(alpha: 0.1);
      default:
        return PKDesign.surfaceMuted;
    }
  }

  Color _foregroundColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange.shade800;
      case 'confirmed':
        return Colors.blue.shade700;
      case 'packed':
      case 'preparing':
      case 'ready':
        return Colors.indigo.shade700;
      case 'out_for_delivery':
        return Colors.purple.shade700;
      case 'delivered':
      case 'completed':
        return PKDesign.primary;
      case 'cancelled':
      case 'canceled':
        return Colors.red.shade700;
      default:
        return PKDesign.textSecondary;
    }
  }

  String _displayStatus(String status) {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'packed':
        return 'Packed';

      case 'preparing':
        return 'Preparing';

      case 'ready':
        return 'Ready for delivery';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'completed':
        return 'Completed';
      case 'cancelled':
      case 'canceled':
        return 'Cancelled';
      default:
        return status;
    }
  }
}

// ================================================================
// EMPTY STATE
// ================================================================

class _EmptyOrdersState extends StatelessWidget {
  const _EmptyOrdersState({required this.filter});

  final String filter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: PKDesign.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 42,
                color: PKDesign.primary,
              ),
            ),
            PKGap.vertical(PKDesign.md),
            Text(
              filter == 'All' ? 'No orders yet' : 'No $filter orders',
              style: PKDesign.headlineMedium,
              textAlign: TextAlign.center,
            ),
            PKGap.vertical(PKDesign.sm),
            Text(
              filter == 'All'
                  ? 'Customer orders will appear here when they purchase your products.'
                  : 'There are currently no orders in this status.',
              style: PKDesign.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// ERROR STATE
// ================================================================

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 34,
                color: Colors.red,
              ),
            ),
            PKGap.vertical(PKDesign.md),
            Text(
              'Could not load orders',
              style: PKDesign.headlineMedium,
              textAlign: TextAlign.center,
            ),
            PKGap.vertical(PKDesign.sm),
            Text(
              message,
              style: PKDesign.bodySmall,
              textAlign: TextAlign.center,
            ),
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
