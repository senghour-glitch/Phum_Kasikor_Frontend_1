import 'package:flutter_test/flutter_test.dart';
import 'package:phum_kasikors/model/farmer/user_model.dart';

void main() {
  test('user without a profile image parses with a null image URL', () {
    final user = UserModel.fromJson({
      'id': 1,
      'name': 'Test User',
      'phone': '087307043',
      'role': 'customer',
      'profile_image': null,
    });

    expect(user.imageUrl, isNull);
  });

  test('user profile image URL is preserved', () {
    const imageUrl = 'https://images.example.test/profile.jpg';
    final user = UserModel.fromJson({
      'id': 1,
      'name': 'Test User',
      'phone': '087307043',
      'role': 'customer',
      'profile_image': imageUrl,
    });

    expect(user.imageUrl, imageUrl);
  });
}
