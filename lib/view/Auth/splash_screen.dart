import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phum_kasikors/color/color.dart';
import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/core/constants/app_constants.dart';
import 'package:phum_kasikors/core/stroage/token_stroage.dart';
import 'package:phum_kasikors/core/theme/app_spacing.dart';
import 'package:phum_kasikors/model/farmer/user_model.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.85,
      end: 1,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutBack));
    _anim.forward();
    _restoreSession();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      if (mounted) Get.offAllNamed(AppRoutes.onboarding);
      return;
    }

    try {
      final response = await ApiClient.get(ApiConstants.currentUser);
      if (response is Map && response['user'] is Map) {
        final user = UserModel.fromJson(
          Map<String, dynamic>.from(response['user'] as Map),
        );
        await TokenStorage.saveRole(user.role.name);
        if (mounted) {
          Get.offAllNamed(
            user.role == UserRole.farmer
                ? AppRoutes.farmerHome
                : AppRoutes.costumerHomescreen,
          );
        }
        return;
      }
    } catch (_) {
      // A 401 clears the invalid token in ApiClient. Network errors leave the
      // saved token in place so the user can retry after connectivity returns.
    }
    if (mounted) Get.offAllNamed(AppRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    children: [
                      // Logo tile
                      Container(
                        width: 116,
                        height: 116,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: Radii.rXl,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/logo.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.eco_rounded,
                            size: 56,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      Insets.gapXl,
                      // Khmer wordmark
                      const Text(
                        'ភូមិកសិករ',
                        style: TextStyle(
                          fontFamily: 'KantumruyPro',
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Latin wordmark
                      const Text(
                        'PHUM KASIKOR',
                        style: TextStyle(
                          fontFamily: 'KantumruyPro',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 4,
                          color: Colors.white70,
                        ),
                      ),
                      Insets.gapMd,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: Radii.rPill,
                        ),
                        child: const Text(
                          'Farm Fresh · Direct to You',
                          style: TextStyle(
                            fontFamily: 'KantumruyPro',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 4),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.secondary,
                ),
              ),
              Insets.gapLg,
              Text(
                '${'version'.tr} 1.0.0',
                style: const TextStyle(
                  fontFamily: 'KantumruyPro',
                  fontSize: 11,
                  color: Colors.white54,
                ),
              ),
              Insets.gapLg,
            ],
          ),
        ),
      ),
    );
  }
}
