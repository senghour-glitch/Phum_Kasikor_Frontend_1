import 'package:flutter/material.dart';

// ignore: unused_import
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';
import 'package:phum_kasikors/widgets/costumer/costumer_buttom_nvb.dart';

class FarmerBottomNavigationBar extends StatelessWidget {
  const FarmerBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: PKBottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onChanged,
          items: const [
            PKBottomNavigationBarItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Home',
            ),
            PKBottomNavigationBarItem(
              icon: Icons.inventory_2_outlined,
              activeIcon: Icons.inventory_2_rounded,
              label: 'Products',
            ),
            PKBottomNavigationBarItem(
              icon: Icons.receipt_long_outlined,
              activeIcon: Icons.receipt_long_rounded,
              label: 'Orders',
            ),
            PKBottomNavigationBarItem(
              icon: Icons.auto_awesome_outlined,
              activeIcon: Icons.auto_awesome_rounded,
              label: 'AI Chat',
            ),
            PKBottomNavigationBarItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
