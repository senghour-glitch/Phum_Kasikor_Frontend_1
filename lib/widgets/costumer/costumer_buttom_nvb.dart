import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/controller/costumer/costumer_cart_controller.dart';
import 'package:phum_kasikors/controller/costumer/navigation/costumer_nav_controller.dart';
import 'package:phum_kasikors/view/costumer/cart/costumer_cart_screen.dart';
import 'package:phum_kasikors/view/costumer/costumer_home_screen.dart';
import 'package:phum_kasikors/view/costumer/marketplace/costumer_explore_view.dart';
import 'package:phum_kasikors/view/costumer/orders/costumer_orders_screen.dart';
import 'package:phum_kasikors/view/costumer/profile/costumer_profile_screen.dart';
import 'package:phum_kasikors/widgets/ai_assistant/ai_assistant_floating_button.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

/// Bottom-nav shell hosting Home / Explore / Orders / Cart / Profile.
class MainNavView extends GetView<NavController> {
  MainNavView({super.key});

  final List<Widget> _pages = [
    CostumerHomeScreen(),
    const ExploreView(),
    const CustomerOrdersScreen(),
    const CustomerCartScreen(),
    const CostumerProfileScreen(),
  ];

  static const _labels = ['Home', 'Explore', 'Orders', 'Cart', 'Profile'];
  static const _icons = [
    Icons.home_outlined,
    Icons.explore_outlined,
    Icons.receipt_long_outlined,
    Icons.shopping_cart_outlined,
    Icons.person_outline_rounded,
  ];
  static const _activeIcons = [
    Icons.home_rounded,
    Icons.explore_rounded,
    Icons.receipt_long_rounded,
    Icons.shopping_cart_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: _pages,
        ),
      ),
      floatingActionButton: Obx(
        () => controller.currentIndex.value == 3
            ? const SizedBox.shrink()
            : const AiAssistantFloatingButton(isFarmer: false),
      ),
      bottomNavigationBar: Obx(
        () => PKBottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          items: [
            PKBottomNavigationBarItem(
              icon: _icons[0],
              activeIcon: _activeIcons[0],
              label: _labels[0],
            ),
            PKBottomNavigationBarItem(
              icon: _icons[1],
              activeIcon: _activeIcons[1],
              label: _labels[1],
            ),
            PKBottomNavigationBarItem(
              icon: _icons[2],
              activeIcon: _activeIcons[2],
              label: _labels[2],
            ),
            PKBottomNavigationBarItem(
              icon: _icons[3],
              activeIcon: _activeIcons[3],
              label: _labels[3],
              badge: cart.totalItems,
            ),
            PKBottomNavigationBarItem(
              icon: _icons[4],
              activeIcon: _activeIcons[4],
              label: _labels[4],
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom Bottom Navigation Bar using PKDesign
class PKBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<PKBottomNavigationBarItem> items;

  const PKBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      height: 68,
      decoration: BoxDecoration(
        color: PKDesign.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: PKDesign.bottomNavShadow,
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _PKBottomNavItem(
                item: items[i],
                index: i,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
            ),
        ],
      ),
    );
  }
}

class PKBottomNavigationBarItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;

  const PKBottomNavigationBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badge = 0,
  });
}

class _PKBottomNavItem extends StatelessWidget {
  const _PKBottomNavItem({
    required this.item,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  final PKBottomNavigationBarItem item;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: PKDesign.normalAnimation,
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? PKDesign.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedSwitcher(
                  duration: PKDesign.fastAnimation,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    isSelected ? item.activeIcon : item.icon,
                    key: ValueKey<bool>(isSelected),
                    size: 23,
                    color: isSelected
                        ? PKDesign.primary
                        : PKDesign.textSecondary,
                  ),
                ),
                if (item.badge > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: PKDesign.secondary,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 16),
                      child: Text(
                        '${item.badge}',
                        textAlign: TextAlign.center,
                        style: PKDesign.overline.copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: PKDesign.textPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            PKGap.vertical(PKDesign.xs),
            AnimatedDefaultTextStyle(
              duration: PKDesign.fastAnimation,
              style: PKDesign.overline.copyWith(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? PKDesign.primary : PKDesign.textSecondary,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}
