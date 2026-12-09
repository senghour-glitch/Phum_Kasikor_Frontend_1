import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phum_kasikors/core/constants/app_constants.dart';

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('rewrites localhost media URLs to the Android emulator API host', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    expect(
      ApiConstants.resolveMediaUrl(
        'http://localhost:8000/storage/profile-images/avatar.png',
      ),
      'http://10.0.2.2:8000/storage/profile-images/avatar.png',
    );
  });

  test('resolves relative public storage URLs against the API host', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    expect(
      ApiConstants.resolveMediaUrl('/storage/profile-images/avatar.png'),
      'http://10.0.2.2:8000/storage/profile-images/avatar.png',
    );
  });
}
