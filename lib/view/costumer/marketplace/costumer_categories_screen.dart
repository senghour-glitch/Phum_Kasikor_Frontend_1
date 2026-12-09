import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/color/color.dart';
import 'package:phum_kasikors/controller/costumer/costumer_home_controller.dart';
import 'package:phum_kasikors/core/theme/app_spacing.dart';

/// Customer categories screen — icon grid that applies a filter and
/// jumps into the marketplace.
class CostumerCategoriesScreen extends StatelessWidget {
  const CostumerCategoriesScreen({super.key});

  static const _categories = [
    _Cat('All', Icons.grid_view_rounded, AppColors.primary),
    _Cat('Vegetables', Icons.eco_rounded, AppColors.fresh),
    _Cat('Fruits', Icons.apple_rounded, AppColors.danger),
    _Cat('Grains', Icons.grass_rounded, AppColors.secondary),
    _Cat('Herbs', Icons.spa_rounded, AppColors.info),
    _Cat('Dairy', Icons.egg_alt_rounded, AppColors.accentOrange),
    _Cat('Honey', Icons.bubble_chart_rounded, AppColors.warning),
    _Cat('Tea', Icons.coffee_maker_rounded, AppColors.primaryDark),
  ];

  void _select(BuildContext context, String category) {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().setFilter(category);
    }
    Get.back(result: category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('categories'.tr)),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
        ),
        itemCount: _categories.length,
        itemBuilder: (_, i) {
          final c = _categories[i];
          return Material(
            color: AppColors.surface,
            borderRadius: Radii.rLg,
            child: InkWell(
              onTap: () => _select(context, c.name),
              borderRadius: Radii.rLg,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: Radii.rLg,
                  border: Border.all(color: AppColors.border),
                ),
                padding: Insets.card,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: c.color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(c.icon, color: c.color, size: 26),
                    ),
                    Insets.gapMd,
                    Text(
                      c.name.tr,
                      style: const TextStyle(
                        fontFamily: 'KantumruyPro',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Cat {
  const _Cat(this.name, this.icon, this.color);
  final String name;
  final IconData icon;
  final Color color;
}
