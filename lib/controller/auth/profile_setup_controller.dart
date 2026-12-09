import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/core/stroage/token_stroage.dart';
import 'package:phum_kasikors/model/farmer/user_model.dart';
import 'package:phum_kasikors/repositories/auth/auth_repository.dart';

class ProfileSetupController extends GetxController {
  ProfileSetupController({
    AuthRepository? authRepository,
    ImagePicker? imagePicker,
  }) : _authRepository = authRepository ?? AuthRepository(),
       _imagePicker = imagePicker ?? ImagePicker();

  final AuthRepository _authRepository;
  final ImagePicker _imagePicker;

  final formKey = GlobalKey<FormState>();

  final fullNameController = TextEditingController();
  final displayNameController = TextEditingController();
  final bioController = TextEditingController();
  final farmNameController = TextEditingController();

  final selectedGender = 'Male'.obs;
  final selectedDate = Rxn<DateTime>();
  final isFarmer = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = RxnString();
  final profileImageUrl = RxnString();
  final selectedImagePath = RxnString();
  final isUploadingImage = false.obs;

  static const int _maxProfileImageBytes = 2 * 1024 * 1024;
  static const int _maxSourceImageBytes = 12 * 1024 * 1024;
  static const Set<String> _supportedImageExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
  };
  String? _lastUploadedSourcePath;
  String? _pendingSourcePath;

  @override
  void onInit() {
    super.onInit();
    _loadRole();
    _loadExistingProfile();
    _recoverLostImagePickerData();
  }

  Future<void> _loadRole() async {
    final role = await TokenStorage.getRole();
    isFarmer.value = role == 'farmer';
  }

  Future<void> _loadExistingProfile() async {
    final response = await _authRepository.me();
    final user = response.data;

    if (!response.success || user == null) {
      return;
    }

    if (fullNameController.text.isEmpty) {
      fullNameController.text = user.name;
    }
    if (displayNameController.text.isEmpty) {
      displayNameController.text = user.displayName ?? '';
    }
    if (bioController.text.isEmpty) {
      bioController.text = user.bio ?? '';
    }

    final gender = user.gender?.toLowerCase();
    if (gender != null) {
      selectedGender.value = switch (gender) {
        'female' => 'Female',
        'other' => 'Other',
        _ => 'Male',
      };
    }

    final dateOfBirth = DateTime.tryParse(user.dateOfBirth ?? '');
    if (dateOfBirth != null) {
      selectedDate.value = dateOfBirth;
    }

    profileImageUrl.value = user.imageUrl;
    isFarmer.value = user.role == UserRole.farmer;
  }

  Future<void> _recoverLostImagePickerData() async {
    try {
      final lostData = await _imagePicker.retrieveLostData();
      final files = lostData.files;
      final recoveredImage = files != null && files.isNotEmpty
          ? files.first
          : lostData.file;

      if (recoveredImage != null) {
        await _processPickedImage(recoveredImage);
      } else if (lostData.exception != null) {
        _showImageError(
          'The selected photo could not be recovered. Please try again.',
        );
      }
    } on PlatformException {
      _showImageError(
        'The selected photo could not be recovered. Please try again.',
      );
    } on FormatException catch (error) {
      _showImageError(error.message);
    } catch (_) {
      _showImageError(
        'The selected photo could not be recovered. Please try again.',
      );
    }
  }

  Future<void> pickProfileImage(ImageSource source) async {
    try {
      final pickedImage = await _imagePicker.pickImage(source: source);
      if (pickedImage == null) {
        return;
      }

      await _processPickedImage(pickedImage);
    } on PlatformException catch (error) {
      final message = switch (error.code) {
        'camera_access_denied' =>
          'Camera permission was denied. Allow camera access and try again.',
        'photo_access_denied' || 'photo_access_restricted' =>
          'Photo access was denied. Allow photo access and try again.',
        _ => 'Unable to open the image picker. Please try again.',
      };
      _showImageError(message);
    } on FormatException catch (error) {
      _showImageError(error.message);
    } catch (_) {
      _showImageError('Unable to select this image. Please try another photo.');
    }
  }

  Future<void> _processPickedImage(XFile pickedImage) async {
    final extension = pickedImage.name.split('.').last.toLowerCase();
    final mimeType = pickedImage.mimeType?.toLowerCase();

    if (!_supportedImageExtensions.contains(extension) ||
        (mimeType != null &&
            !const {
              'image/jpeg',
              'image/jpg',
              'image/png',
              'image/webp',
              'application/octet-stream',
            }.contains(mimeType))) {
      throw const FormatException('Choose a JPG, JPEG, PNG, or WebP image.');
    }

    final source = File(pickedImage.path);
    final sourceLength = await source.length();
    if (sourceLength == 0 || sourceLength > _maxSourceImageBytes) {
      throw const FormatException('Choose an image smaller than 12 MB.');
    }

    if (_lastUploadedSourcePath == pickedImage.path &&
        profileImageUrl.value != null) {
      return;
    }

    final croppedImage = await _cropImageToSquare(source);
    final croppedLength = await croppedImage.length();
    if (croppedLength > _maxProfileImageBytes) {
      await croppedImage.delete();
      throw const FormatException(
        'The cropped image is larger than 2 MB. Choose another photo.',
      );
    }

    final previousPath = selectedImagePath.value;
    selectedImagePath.value = croppedImage.path;
    _pendingSourcePath = pickedImage.path;
    if (previousPath != null && await File(previousPath).exists()) {
      await File(previousPath).delete();
    }
    await _uploadSelectedImage();
  }

  Future<File> _cropImageToSquare(File source) async {
    final codec = await ui.instantiateImageCodec(await source.readAsBytes());

    try {
      final frame = await codec.getNextFrame();
      final image = frame.image;

      try {
        final side = math.min(image.width, image.height).toDouble();
        final sourceRect = ui.Rect.fromLTWH(
          (image.width - side) / 2,
          (image.height - side) / 2,
          side,
          side,
        );
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        canvas.drawImageRect(
          image,
          sourceRect,
          const ui.Rect.fromLTWH(0, 0, 512, 512),
          ui.Paint()..filterQuality = ui.FilterQuality.high,
        );

        final picture = recorder.endRecording();
        final cropped = await picture.toImage(512, 512);

        try {
          final pngData = await cropped.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (pngData == null) {
            throw const FormatException(
              'The selected image could not be cropped.',
            );
          }

          final directory = await getTemporaryDirectory();
          final output = File(
            '${directory.path}${Platform.pathSeparator}profile_${DateTime.now().microsecondsSinceEpoch}.png',
          );
          return output.writeAsBytes(
            pngData.buffer.asUint8List(
              pngData.offsetInBytes,
              pngData.lengthInBytes,
            ),
            flush: true,
          );
        } finally {
          cropped.dispose();
          picture.dispose();
        }
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  Future<bool> _uploadSelectedImage() async {
    final imagePath = selectedImagePath.value;
    if (imagePath == null) {
      return true;
    }
    if (isUploadingImage.value) {
      return false;
    }

    isUploadingImage.value = true;
    errorMessage.value = null;

    try {
      final response = await _authRepository.uploadProfileImage(
        imagePath: imagePath,
      );
      final user = response.data;

      if (!response.success || user == null) {
        _showImageError(
          response.message ?? 'Unable to upload the profile photo.',
        );
        return false;
      }

      profileImageUrl.value = user.imageUrl;
      _lastUploadedSourcePath = _pendingSourcePath;
      _pendingSourcePath = null;
      final pendingPath = selectedImagePath.value;
      selectedImagePath.value = null;
      if (pendingPath != null && await File(pendingPath).exists()) {
        await File(pendingPath).delete();
      }
      Get.snackbar(
        'Profile photo',
        'Profile photo updated successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } finally {
      isUploadingImage.value = false;
    }
  }

  Future<void> removeProfileImage() async {
    if (isUploadingImage.value) {
      return;
    }

    if (profileImageUrl.value == null) {
      final path = selectedImagePath.value;
      selectedImagePath.value = null;
      _lastUploadedSourcePath = null;
      _pendingSourcePath = null;
      if (path != null && await File(path).exists()) {
        await File(path).delete();
      }
      return;
    }

    isUploadingImage.value = true;
    errorMessage.value = null;

    try {
      final response = await _authRepository.removeProfileImage();
      final user = response.data;

      if (!response.success || user == null) {
        _showImageError(
          response.message ?? 'Unable to remove the profile photo.',
        );
        return;
      }

      final pendingPath = selectedImagePath.value;
      profileImageUrl.value = null;
      selectedImagePath.value = null;
      _lastUploadedSourcePath = null;
      _pendingSourcePath = null;
      if (pendingPath != null && await File(pendingPath).exists()) {
        await File(pendingPath).delete();
      }
      Get.snackbar(
        'Profile photo',
        'Profile photo removed.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUploadingImage.value = false;
    }
  }

  void _showImageError(String message) {
    errorMessage.value = message;
    Get.snackbar('Profile photo', message, snackPosition: SnackPosition.BOTTOM);
  }

  void setGender(String? value) {
    if (value != null) selectedGender.value = value;
  }

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) selectedDate.value = picked;
  }

  Future<void> saveAndContinue() async {
    if (!formKey.currentState!.validate()) return;

    if (isUploadingImage.value) {
      _showImageError('Wait for the profile photo upload to finish.');
      return;
    }

    isSubmitting.value = true;
    errorMessage.value = null;

    if (selectedImagePath.value != null) {
      final uploaded = await _uploadSelectedImage();
      if (!uploaded) {
        isSubmitting.value = false;
        return;
      }
    }

    final response = await _authRepository.setupProfile(
      name: fullNameController.text.trim(),
      displayName: displayNameController.text.trim().isEmpty
          ? null
          : displayNameController.text.trim(),
      bio: bioController.text.trim().isEmpty ? null : bioController.text.trim(),
      gender: selectedGender.value,
      dateOfBirth: selectedDate.value,
      farmName: isFarmer.value && farmNameController.text.trim().isNotEmpty
          ? farmNameController.text.trim()
          : null,
    );

    isSubmitting.value = false;

    if (!response.success) {
      errorMessage.value = response.message;
      Get.snackbar(
        'Could not save profile',
        response.message ?? 'Please try again.',
      );
      return;
    }

    Get.toNamed(AppRoutes.locationSetup);
  }

  void skip() => Get.toNamed(AppRoutes.locationSetup);

  @override
  void onClose() {
    fullNameController.dispose();
    displayNameController.dispose();
    bioController.dispose();
    farmNameController.dispose();
    super.onClose();
  }
}
