import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phum_kasikors/controller/auth/auth_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = false;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('login requires a phone number', (tester) async {
    await tester.pumpWidget(GetMaterialApp(home: const Scaffold()));
    final controller = AuthController();
    controller.loginPasswordController.text = 'valid-password-123';

    await controller.beginLogin();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(controller.errorMessage.value, 'Please enter your phone number.');
    expect(controller.isLoading.value, isFalse);
    controller.onClose();
  });

  testWidgets('login requires a password', (tester) async {
    await tester.pumpWidget(GetMaterialApp(home: const Scaffold()));
    final controller = AuthController();
    controller.loginPhoneController.text = '087307043';

    await controller.beginLogin();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(controller.errorMessage.value, 'Please enter your password.');
    expect(controller.isLoading.value, isFalse);
    controller.onClose();
  });

  testWidgets('login rejects an invalid phone number before making a request', (
    tester,
  ) async {
    await tester.pumpWidget(GetMaterialApp(home: const Scaffold()));
    final controller = AuthController();
    controller.loginPhoneController.text = '12345';
    controller.loginPasswordController.text = 'valid-password-123';

    await controller.beginLogin();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(controller.errorMessage.value, 'Please enter a valid phone number.');
    expect(controller.isLoading.value, isFalse);
    controller.onClose();
  });

  test('login ignores duplicate calls while a request is loading', () async {
    final controller = AuthController();
    controller.loginPhoneController.text = '087307043';
    controller.loginPasswordController.text = 'valid-password-123';
    controller.isLoading.value = true;

    await controller.beginLogin();

    expect(controller.isLoading.value, isTrue);
    expect(controller.errorMessage.value, isNull);
    controller.onClose();
  });
}
