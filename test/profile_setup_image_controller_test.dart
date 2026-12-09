import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phum_kasikors/controller/auth/profile_setup_controller.dart';
import 'package:phum_kasikors/model/farmer/user_model.dart';
import 'package:phum_kasikors/core/network/api_response.dart';
import 'package:phum_kasikors/repositories/auth/auth_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() {
    Get.testMode = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          pathProviderChannel,
          (call) async => Directory.systemTemp.path,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    Get.reset();
  });

  testWidgets('gallery and camera selections are square-cropped and uploaded', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));

    final temporaryDirectory = await tester.runAsync(
      () => Directory.systemTemp.createTemp('profile-image-picker-test-'),
    );
    addTearDown(() async {
      await tester.runAsync(() => temporaryDirectory!.delete(recursive: true));
    });

    final source = File('assets/phone_number.jpg');
    final galleryImage = await tester.runAsync(
      () => source.copy(
        '${temporaryDirectory!.path}${Platform.pathSeparator}gallery.jpg',
      ),
    );
    final cameraImage = await tester.runAsync(
      () => source.copy(
        '${temporaryDirectory!.path}${Platform.pathSeparator}camera.jpg',
      ),
    );
    final picker = FakeImagePicker([
      XFile(galleryImage!.path, mimeType: 'image/jpeg'),
      XFile(cameraImage!.path, mimeType: 'image/jpeg'),
    ]);
    final repository = FakeAuthRepository();
    final controller = ProfileSetupController(
      authRepository: repository,
      imagePicker: picker,
    );
    repository.onUploadStart = () {
      expect(controller.selectedImagePath.value, isNotNull);
    };

    await tester.runAsync(
      () => controller.pickProfileImage(ImageSource.gallery),
    );

    expect(picker.selectedSources, [ImageSource.gallery]);
    expect(repository.uploadCount, 1);
    expect(repository.lastUploadWidth, 512);
    expect(repository.lastUploadHeight, 512);
    expect(repository.lastUploadSize, greaterThan(0));
    expect(
      controller.profileImageUrl.value,
      'https://images.example.test/profile.png',
    );

    await tester.runAsync(
      () => controller.pickProfileImage(ImageSource.camera),
    );

    expect(picker.selectedSources, [ImageSource.gallery, ImageSource.camera]);
    expect(repository.uploadCount, 2);
    expect(repository.lastUploadWidth, 512);
    expect(repository.lastUploadHeight, 512);
    expect(repository.lastUploadSize, greaterThan(0));

    controller.onClose();
    await tester.pumpAndSettle();
  });

  testWidgets('picker cancellation does not upload or change the avatar', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));

    final picker = FakeImagePicker([null]);
    final repository = FakeAuthRepository();
    final controller = ProfileSetupController(
      authRepository: repository,
      imagePicker: picker,
    );

    await tester.runAsync(
      () => controller.pickProfileImage(ImageSource.gallery),
    );

    expect(picker.selectedSources, [ImageSource.gallery]);
    expect(repository.uploadCount, 0);
    expect(controller.selectedImagePath.value, isNull);
    expect(controller.profileImageUrl.value, isNull);

    controller.onClose();
    await tester.pumpAndSettle();
  });
}

class FakeImagePicker extends ImagePicker {
  FakeImagePicker(this.images);

  final List<XFile?> images;
  final List<ImageSource> selectedSources = [];

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    selectedSources.add(source);
    return images.removeAt(0);
  }

  @override
  Future<LostDataResponse> retrieveLostData() async => LostDataResponse.empty();
}

class FakeAuthRepository extends AuthRepository {
  int uploadCount = 0;
  int? lastUploadSize;
  int? lastUploadWidth;
  int? lastUploadHeight;
  VoidCallback? onUploadStart;
  UserModel _user = const UserModel(
    id: '1',
    name: 'Test user',
    phone: '0123456789',
    role: UserRole.customer,
  );

  @override
  Future<ApiResponse<UserModel>> me() async => ApiResponse.success(_user);

  @override
  Future<ApiResponse<UserModel>> uploadProfileImage({
    required String imagePath,
  }) async {
    uploadCount++;
    onUploadStart?.call();
    final bytes = await File(imagePath).readAsBytes();
    lastUploadSize = bytes.length;
    final pngData = ByteData.sublistView(bytes);
    lastUploadWidth = pngData.getUint32(16, Endian.big);
    lastUploadHeight = pngData.getUint32(20, Endian.big);
    _user = UserModel(
      id: _user.id,
      name: _user.name,
      phone: _user.phone,
      role: _user.role,
      imageUrl: 'https://images.example.test/profile.png',
    );

    return ApiResponse.success(_user);
  }

  @override
  Future<ApiResponse<UserModel>> removeProfileImage() async {
    _user = UserModel(
      id: _user.id,
      name: _user.name,
      phone: _user.phone,
      role: _user.role,
    );

    return ApiResponse.success(_user);
  }
}
