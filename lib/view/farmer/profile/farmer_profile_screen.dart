import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:phum_kasikors/controller/farmer/profile_controller.dart';
import 'package:phum_kasikors/core/constants/app_constants.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/view/Auth/wecome_screen.dart';
import 'package:phum_kasikors/view/farmer/profile/farmer_camera_screen.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

class FarmerProfileScreen extends StatelessWidget {
  const FarmerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<FarmerProfileController>()
        ? Get.find<FarmerProfileController>()
        : Get.put(FarmerProfileController());

    return Scaffold(
      backgroundColor: PKDesign.background,
      appBar: PKAppBar(
        title: 'My Profile',
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => _openEditProfile(controller),
            icon: const Icon(Icons.edit_outlined, color: PKDesign.primary),
          ),
          PKGap.horizontal(PKDesign.sm),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.userInfo.value == null) {
          return const Center(child: PKLoadingState(size: 24));
        }

        return RefreshIndicator(
          color: PKDesign.primary,
          onRefresh: controller.refreshProfile,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              PKDesign.lg,
              PKDesign.md,
              PKDesign.lg,
              PKDesign.xl,
            ),
            children: [
              _buildHero(context, controller),
              PKGap.vertical(PKDesign.xl),
              _buildStats(),
              PKGap.vertical(PKDesign.xl),
              _buildSectionHeader(),
              PKGap.vertical(PKDesign.md),
              _buildSettings(controller),
              PKGap.vertical(PKDesign.xl),
              _buildLogout(),
              PKGap.vertical(PKDesign.md),
              const Center(
                child: Text('Phum Kasikor Farmer', style: PKDesign.caption),
              ),
              PKGap.vertical(PKDesign.xs),
              Center(
                child: Text(
                  'Version 1.2.4',
                  style: PKDesign.overline.copyWith(color: PKDesign.textHint),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHero(BuildContext context, FarmerProfileController controller) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14532D), Color(0xFF1B6B36), PKDesign.primary],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x261B5E20),
            blurRadius: 20,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -35,
            bottom: -45,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 18,
            top: 30,
            child: Icon(
              Icons.eco_outlined,
              size: 42,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 24,
            child: Icon(
              Icons.grass_rounded,
              size: 40,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              PKDesign.lg,
              PKDesign.xl,
              PKDesign.lg,
              PKDesign.lg,
            ),
            child: Column(
              children: [
                _buildAvatar(context, controller),
                PKGap.vertical(PKDesign.md),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          controller.name.value.trim().isEmpty
                              ? 'Farmer'
                              : controller.name.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PKDesign.headlineMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      PKGap.horizontal(7),
                      Container(
                        width: 21,
                        height: 21,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: PKDesign.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                PKGap.vertical(PKDesign.sm),
                Obx(() {
                  final role = controller.role.value.trim();
                  final subtitle =
                      role.isEmpty || role.toLowerCase() == 'farmer'
                      ? 'Certified Organic Farmer'
                      : _formatRole(role);
                  return Text(
                    subtitle,
                    style: PKDesign.bodyMedium.copyWith(color: Colors.white70),
                  );
                }),
                PKGap.vertical(PKDesign.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(PKDesign.radiusRound),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.eco_rounded,
                        size: 15,
                        color: Color(0xFFC8E6C9),
                      ),
                      PKGap.horizontal(6),
                      Text(
                        'Local Farmer',
                        style: PKDesign.overline.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(
    BuildContext context,
    FarmerProfileController controller,
  ) {
    return GestureDetector(
      onTap: () => _showImageOptions(context, controller),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: PKDesign.avatarXxl,
            height: PKDesign.avatarXxl,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x35000000),
                  blurRadius: 15,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Color(0xFFB7E0BB),
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Obx(() {
                  final image = controller.profileImage.value;
                  if (image == null || image.isEmpty) {
                    return _avatarFallback(controller);
                  }
                  final imageUrl = _profileImageUrl(image);
                  return Image.network(
                    imageUrl,
                    key: ValueKey(imageUrl),
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: SizedBox(
                          width: 25,
                          height: 25,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: PKDesign.primary,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        _avatarFallback(controller),
                  );
                }),
              ),
            ),
          ),
          Obx(() {
            if (!controller.isUploadingImage.value) {
              return const SizedBox.shrink();
            }
            return Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: SizedBox(
                    width: 27,
                    height: 27,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }),
          Positioned(
            right: 1,
            bottom: 0,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: PKDesign.primary, width: 2),
              ),
              child: const Icon(
                Icons.edit_rounded,
                size: 15,
                color: PKDesign.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarFallback(FarmerProfileController controller) {
    final value = controller.name.value.trim();
    final letter = value.isEmpty ? 'F' : value[0].toUpperCase();
    return Container(
      color: const Color(0xFFEAF6EA),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          color: Color(0xFF14532D),
        ),
      ),
    );
  }

  String _profileImageUrl(String image) {
    final value = image.trim();
    if (value.isEmpty) return '';
    if (value.startsWith('http://localhost:8000')) {
      return value.replaceFirst(
        'http://localhost:8000',
        'http://10.0.2.2:8000',
      );
    }
    if (value.startsWith('http://127.0.0.1:8000')) {
      return value.replaceFirst(
        'http://127.0.0.1:8000',
        'http://10.0.2.2:8000',
      );
    }
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    final baseUri = Uri.parse(ApiConstants.baseUrl);
    final origin = Uri(
      scheme: baseUri.scheme,
      host: baseUri.host,
      port: baseUri.hasPort ? baseUri.port : null,
    );
    final cleanPath = value.startsWith('/') ? value : '/$value';
    return '${origin.toString()}$cleanPath';
  }

  Widget _buildStats() {
    return PKCard(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        children: [
          const Expanded(
            child: _StatItem(
              icon: Icons.inventory_2_outlined,
              value: '24',
              label: 'Products',
            ),
          ),
          Container(width: 1, height: 48, color: const Color(0xFFDCE7DD)),
          const Expanded(
            child: _StatItem(
              icon: Icons.receipt_long_outlined,
              value: '156',
              label: 'Orders',
            ),
          ),
          Container(width: 1, height: 48, color: const Color(0xFFDCE7DD)),
          const Expanded(
            child: _StatItem(
              icon: Icons.star_outline_rounded,
              value: '4.8',
              label: 'Rating',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF6EA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.tune_rounded,
            size: 20,
            color: PKDesign.primary,
          ),
        ),
        PKGap.horizontal(PKDesign.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Account & Settings', style: PKDesign.headlineSmall),
            PKGap.vertical(2),
            Text('Manage your farmer account', style: PKDesign.caption),
          ],
        ),
      ],
    );
  }

  Widget _buildSettings(FarmerProfileController controller) {
    return Column(
      children: [
        _ProfileMenuItem(
          icon: Icons.person_outline_rounded,
          title: 'Edit Profile Info',
          subtitle: 'Update your personal information',
          onTap: () => _openEditProfile(controller),
        ),
        _ProfileMenuItem(
          icon: Icons.eco_outlined,
          title: 'My Farm Details',
          subtitle: 'Manage your farm information',
          onTap: _openMyFarm,
        ),
        _ProfileMenuItem(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Payment & ABA Settings',
          subtitle: 'Manage your payment information',
          onTap: () => PKSnackBar.showSuccess(
            Get.context!,
            'Payment settings will be available here.',
          ),
        ),
        _ProfileMenuItem(
          icon: Icons.notifications_none_rounded,
          title: 'Notification Preferences',
          subtitle: 'Control your app notifications',
          onTap: () => PKSnackBar.showSuccess(
            Get.context!,
            'Notification preferences will be available here.',
          ),
        ),
        _ProfileMenuItem(
          icon: Icons.language_rounded,
          title: 'Language',
          subtitle: 'Choose your preferred language',
          onTap: () => PKSnackBar.showSuccess(
            Get.context!,
            'Language preferences will be available here.',
          ),
        ),
        _ProfileMenuItem(
          icon: Icons.help_outline_rounded,
          title: 'Help & Customer Support',
          subtitle: 'Get help with Phum Kasikor',
          onTap: () => PKSnackBar.showSuccess(
            Get.context!,
            'Customer support will be available here.',
          ),
        ),
        _ProfileMenuItem(
          icon: Icons.description_outlined,
          title: 'Terms & Privacy Policy',
          subtitle: 'Review our policies',
          onTap: () => PKSnackBar.showSuccess(
            Get.context!,
            'Terms and privacy information will be available here.',
          ),
        ),
      ],
    );
  }

  Widget _buildLogout() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3D4D4)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 49,
        child: OutlinedButton.icon(
          onPressed: () {
            Get.defaultDialog(
              title: 'Log Out',
              titleStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF14532D),
              ),
              middleText: 'Are you sure you want to log out?',
              middleTextStyle: const TextStyle(color: Color(0xFF718071)),
              textCancel: 'Cancel',
              textConfirm: 'Log Out',
              confirmTextColor: Colors.white,
              cancelTextColor: PKDesign.primary,
              buttonColor: PKDesign.error,
              onConfirm: () {
                Get.back();
                Get.offAll(() => const WelcomeScreen());
              },
            );
          },
          icon: const Icon(
            Icons.logout_rounded,
            size: 18,
            color: PKDesign.error,
          ),
          label: Text(
            'Log Out Account',
            style: PKDesign.labelLarge.copyWith(
              color: PKDesign.error,
              fontWeight: FontWeight.w800,
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: const Color(0xFFFFF1F1),
            side: const BorderSide(color: Color(0xFFE57373)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ),
    );
  }

  void _showImageOptions(
    BuildContext context,
    FarmerProfileController controller,
  ) {
    if (controller.isUploadingImage.value) return;

    PKBottomSheet.show(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFB9D4BB),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Text('Profile photo', style: PKDesign.headlineSmall),
          PKGap.vertical(6),
          Text(
            'Choose how you want to update your photo.',
            textAlign: TextAlign.center,
            style: PKDesign.caption,
          ),
          PKGap.vertical(PKDesign.md),
          _ImageOption(
            icon: Icons.camera_alt_rounded,
            title: 'Take a photo',
            subtitle: 'Use your camera',
            onTap: () async {
              Get.back();
              final result = await Get.to<bool>(
                () => const FarmerCameraScreen(),
              );
              if (result == true) {
                await controller.refreshProfile();
                PKSnackBar.showSuccess(
                  Get.context!,
                  'Your camera photo is now your profile photo.',
                );
              }
            },
          ),
          PKGap.vertical(PKDesign.sm),
          _ImageOption(
            icon: Icons.photo_library_rounded,
            title: 'Choose from gallery',
            subtitle: 'Select an existing photo',
            onTap: () async {
              Get.back();
              await controller.pickProfileImage(ImageSource.gallery);
              await controller.refreshProfile();
            },
          ),
          Obx(() {
            final hasImage =
                controller.profileImage.value != null &&
                controller.profileImage.value!.isNotEmpty;
            if (!hasImage) return const SizedBox.shrink();
            return Column(
              children: [
                PKGap.vertical(PKDesign.sm),
                _ImageOption(
                  icon: Icons.delete_outline_rounded,
                  title: 'Remove photo',
                  subtitle: 'Use your default profile image',
                  iconColor: PKDesign.error,
                  onTap: () {
                    Get.back();
                    PKSnackBar.showSuccess(
                      Get.context!,
                      'Remove photo will be connected to the Laravel delete endpoint next.',
                    );
                  },
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Future<void> _openEditProfile(FarmerProfileController controller) async {
    final result = await Get.toNamed(AppRoutes.farmerEditProfile);
    if (result == true) await controller.refreshProfile();
  }

  Future<void> _openMyFarm() async {
    await Get.toNamed(AppRoutes.farmerFarmProfile);
  }
}

String _formatRole(String role) {
  if (role.isEmpty) return 'Certified Organic Farmer';
  return role[0].toUpperCase() + role.substring(1);
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: Color(0xFFEAF6EA),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: PKDesign.primary),
        ),
        PKGap.vertical(7),
        Text(
          value,
          style: PKDesign.headlineSmall.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF14532D),
          ),
        ),
        PKGap.vertical(2),
        Text(
          label,
          style: PKDesign.caption.copyWith(
            color: const Color(0xFF718071),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PKCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFEAF7EA), Color(0xFFDDF0DE)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: PKDesign.primary),
          ),
          PKGap.horizontal(PKDesign.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PKDesign.labelLarge),
                PKGap.vertical(3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PKDesign.caption.copyWith(
                    color: const Color(0xFF718071),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 29,
            height: 29,
            decoration: const BoxDecoration(
              color: Color(0xFFF3FAF3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_right_rounded,
              size: 19,
              color: PKDesign.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageOption extends StatelessWidget {
  const _ImageOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDanger = iconColor != null;
    return Material(
      color: isDanger ? const Color(0xFFFFF5F5) : const Color(0xFFF1F8F1),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isDanger
                      ? const Color(0xFFFFE8E8)
                      : const Color(0xFFDFF0E0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor ?? PKDesign.primary),
              ),
              PKGap.horizontal(PKDesign.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: PKDesign.labelLarge.copyWith(
                        color: isDanger
                            ? Colors.red.shade700
                            : const Color(0xFF14532D),
                      ),
                    ),
                    PKGap.vertical(3),
                    Text(
                      subtitle,
                      style: PKDesign.caption.copyWith(
                        color: const Color(0xFF718071),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDanger ? Colors.red.shade300 : PKDesign.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
