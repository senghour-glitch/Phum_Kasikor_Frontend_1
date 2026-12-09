import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/color/color.dart';
import 'package:phum_kasikors/controller/costumer/costumer_checkout_controller.dart';
import 'package:phum_kasikors/core/theme/app_spacing.dart';
import 'package:phum_kasikors/model/customer/costumer_order_model.dart';
import 'package:phum_kasikors/widgets/common/pk_button.dart';
import 'package:phum_kasikors/widgets/common/pk_section.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('checkout'.tr)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Direct payment info banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: Radii.rLg,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.handshake_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Direct Farm Payment: You pay the farmer directly with no middleman escrow or platform fees.',
                      style: TextStyle(
                        fontFamily: 'KantumruyPro',
                        fontSize: 12,
                        height: 1.5,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Insets.gapXl,

            // Delivery address
            PkSectionHeader(
              title: 'deliveryAddress'.tr,
              actionLabel: 'edit'.tr,
              onAction: controller.editAddress,
            ),
            Insets.gapSm,
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: Radii.rLg,
                border: Border.all(color: AppColors.border),
              ),
              child: Obx(
                () => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.primary,
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        controller.deliveryAddress.value,
                        style: const TextStyle(
                          fontFamily: 'KantumruyPro',
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Insets.gapXl,

            // Delivery method
            PkSectionHeader(title: 'deliveryFee'.tr),
            Insets.gapSm,
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: _deliveryOption(
                      icon: Icons.local_shipping_outlined,
                      label: 'Standard',
                      subtitle: '2–3 ${'days'.tr} · ${'free'.tr}',
                      selected:
                          controller.deliveryMethod.value ==
                          DeliveryMethod.standard,
                      onTap: () =>
                          controller.setDeliveryMethod(DeliveryMethod.standard),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _deliveryOption(
                      icon: Icons.bolt_rounded,
                      label: 'Express',
                      subtitle: 'Same day · \$3.00',
                      selected:
                          controller.deliveryMethod.value ==
                          DeliveryMethod.express,
                      onTap: () =>
                          controller.setDeliveryMethod(DeliveryMethod.express),
                    ),
                  ),
                ],
              ),
            ),
            Insets.gapXl,

            // Order summary
            PkSectionHeader(
              title: 'orderHistory'.tr,
              actionLabel: '${controller.cart.itemCount} ${'products'.tr}',
            ),
            Insets.gapSm,
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: Radii.rLg,
                border: Border.all(color: AppColors.border),
              ),
              child: Obx(
                () => Column(
                  children: [
                    _summaryRow(
                      'subtotal'.tr,
                      '\$${controller.cart.subtotal.toStringAsFixed(2)}',
                    ),
                    Insets.gapMd,
                    _summaryRow(
                      'deliveryFee'.tr,
                      controller.deliveryFee == 0
                          ? 'free'.tr
                          : '\$${controller.deliveryFee.toStringAsFixed(2)}',
                    ),
                    Insets.gapMd,
                    const Divider(color: AppColors.divider, height: 1),
                    Insets.gapMd,
                    _summaryRow(
                      'total'.tr,
                      '\$${controller.total.toStringAsFixed(2)}',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),
            Insets.gapXl,

            // Payment method
            PkSectionHeader(title: 'paymentMethod'.tr),
            Insets.gapSm,
            Obx(
              () => Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: Radii.rLg,
                  border: Border.all(color: AppColors.border),
                ),
                child: RadioGroup<PaymentMethod>(
                  groupValue: controller.selectedPayment.value,
                  onChanged: (value) {
                    if (value != null) {
                      controller.selectPayment(value);
                    }
                  },
                  child: Column(
                    children: PaymentMethod.values.map((method) {
                      return RadioListTile<PaymentMethod>(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        value: method,
                        activeColor: AppColors.primary,
                        title: Text(
                          method.label,
                          style: const TextStyle(
                            fontFamily: 'KantumruyPro',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          method.subtitle,
                          style: const TextStyle(
                            fontFamily: 'KantumruyPro',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            Insets.gapXl,

            // Order note
            PkSectionHeader(title: 'description'.tr),
            Insets.gapSm,
            TextFormField(
              maxLines: 3,
              onChanged: (value) {
                controller.orderNote.value = value;
              },
              style: const TextStyle(fontFamily: 'KantumruyPro', fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Add delivery requests or instructions...',
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Obx(() {
            final isEmpty = controller.cart.itemCount == 0;
            final isLoading = controller.isPlacingOrder.value;

            return PkButton(
              label: isLoading
                  ? 'loading'.tr
                  : '${'placeOrder'.tr} · \$${controller.total.toStringAsFixed(2)}',
              loading: isLoading,
              onTap: isEmpty || isLoading ? null : controller.placeOrder,
            );
          }),
        ),
      ),
    );
  }

  Widget _deliveryOption({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.rLg,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : AppColors.surface,
            borderRadius: Radii.rLg,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 21,
                  ),
                  const Spacer(),
                  if (selected)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                ],
              ),
              Insets.gapMd,
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'KantumruyPro',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
              Insets.gapXs,
              Text(
                subtitle,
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
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'KantumruyPro',
              fontSize: isTotal ? 15 : 13,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'KantumruyPro',
            fontSize: isTotal ? 17 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            color: isTotal ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
