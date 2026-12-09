import 'package:get/get.dart';
import 'package:phum_kasikors/controller/auth/auth_controller.dart';
import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/model/farmer/user_model.dart';

class ProfileController extends GetxController {
  final userName = ''.obs;
  final memberSince = ''.obs;
  final location = ''.obs;
  final avatarUrl = ''.obs;
  final phone = ''.obs;
  final email = ''.obs;

  final ordersCount = 0.obs;
  final favoritesCount = 0.obs;
  final reviewsCount = 0.obs;

  final isLoading = true.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final json = await ApiClient.get('profile');
      final user = UserModel.fromJson(
        json is Map<String, dynamic> ? json : <String, dynamic>{},
      );

      userName.value = user.name;
      email.value = user.email ?? '';
      phone.value = user.phone;
      location.value = 'Cambodia';
      avatarUrl.value = user.imageUrl ?? '';
      memberSince.value = DateTime.now().year.toString();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    Get.defaultDialog(
      title: 'Log Out',
      middleText: 'Are you sure you want to log out?',
      textConfirm: 'Log Out',
      textCancel: 'Cancel',
      confirmTextColor: Get.theme.colorScheme.onError,
      onConfirm: () async {
        Get.back();
        await Get.find<AuthController>().logout();
      },
    );
  }
}
