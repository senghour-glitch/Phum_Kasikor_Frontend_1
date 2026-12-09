import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/costumer/customer_order_controller.dart';
import 'package:phum_kasikors/model/customer/costumer_order_model.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class CustomerOrdersScreen extends GetView<CustomerOrderController> {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PKDesign.background,
      appBar: PKAppBar(title: 'My Orders'),
      body: Obx(() {
        if (controller.isLoading.value && controller.orders.isEmpty) {
          return const Center(child: PKLoadingState(size: 24));
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.orders.isEmpty) {
          return PKErrorState(
            message: controller.errorMessage.value,
            onRetry: controller.loadOrders,
          );
        }

        if (controller.orders.isEmpty) {
          return _EmptyOrdersState();
        }

        return RefreshIndicator(
          color: PKDesign.primary,
          onRefresh: controller.loadOrders,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              PKDesign.lg,
              PKDesign.md,
              PKDesign.lg,
              PKDesign.xl,
            ),
            itemCount: controller.orders.length,
            separatorBuilder: (_, _) => PKGap.vertical(PKDesign.md),
            itemBuilder: (context, index) {
              final CustomerOrderModel order = controller.orders[index];
              return _OrderCard(
                order: order,
                onTap: () {
                  Get.toNamed('/customer/order-detail', arguments: order.id);
                },
              );
            },
          ),
        );
      }),
    );
  }
}

// ================================================================
// ORDER CARD
// ================================================================

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final CustomerOrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PKCard(
      onTap: onTap,
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: PKDesign.primaryLight,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: PKDesign.primary,
                  size: 23,
                ),
              ),
              PKGap.horizontal(PKDesign.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order #${order.id}', style: PKDesign.titleLarge),
                    PKGap.vertical(4),
                    Text(
                      '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                      style: PKDesign.bodySmall,
                    ),
                  ],
                ),
              ),
              PKStatusBadge(
                status: order.displayStatus,
                type: PKStatusType.order,
              ),
            ],
          ),

          PKGap.vertical(PKDesign.lg),

          // Products preview
          if (order.items.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PKDesign.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: order.items.take(2).map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: PKDesign.primaryLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.eco_outlined,
                            size: 18,
                            color: PKDesign.primary,
                          ),
                        ),
                        PKGap.horizontal(PKDesign.sm),
                        Expanded(
                          child: Text(
                            item.productName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PKDesign.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

          PKGap.vertical(PKDesign.lg),

          // Total and View
          Row(
            children: [
              Icon(Icons.payments_outlined, size: 20, color: PKDesign.primary),
              PKGap.horizontal(7),
              Text(
                'Total',
                style: PKDesign.bodyMedium.copyWith(
                  color: PKDesign.textSecondary,
                ),
              ),
              PKGap.horizontal(8),
              PKPrice(
                price: order.totalAmount,
                priceStyle: PKDesign.headlineSmall.copyWith(
                  color: PKDesign.primary,
                ),
              ),
              const Spacer(),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: PKDesign.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: PKDesign.primary,
                  size: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ================================================================
// EMPTY STATE
// ================================================================

class _EmptyOrdersState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: PKDesign.primaryLight,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 46,
                color: PKDesign.primary,
              ),
            ),
            PKGap.vertical(PKDesign.xl),
            Text('No orders yet', style: PKDesign.headlineMedium),
            PKGap.vertical(PKDesign.sm),
            Text(
              'Your purchases from local farmers\nwill appear here.',
              textAlign: TextAlign.center,
              style: PKDesign.bodyMedium.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
