import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/model/farmer/crop_model.dart';
import 'package:phum_kasikors/model/farmer/farmer_model.dart';

class FarmerService {
  Future<FarmerModel> getFarmerProfile() async {
    final profile = await ApiClient.get('profile');
    final farmsResponse = await ApiClient.get('farmer/farms');
    final user = Map<String, dynamic>.from(profile as Map);
    final farms = farmsResponse is List
        ? farmsResponse
        : farmsResponse is Map && farmsResponse['data'] is List
        ? farmsResponse['data'] as List
        : const <dynamic>[];
    final firstFarm = farms.isNotEmpty && farms.first is Map
        ? Map<String, dynamic>.from(farms.first as Map)
        : const <String, dynamic>{};

    return FarmerModel(
      userId: user['id']?.toString() ?? '',
      farmId: firstFarm['id']?.toString() ?? '',
      bio: user['bio']?.toString() ?? '',
      isVerified: user['is_verified'] == true,
    );
  }

  Future<List<CropModel>> getCrops(String farmId) async {
    final response = await ApiClient.get('farmer/farms/$farmId/crops');
    final crops = response is List
        ? response
        : response is Map && response['data'] is List
        ? response['data'] as List
        : const <dynamic>[];

    return crops
        .whereType<Map<dynamic, dynamic>>()
        .map((crop) => CropModel.fromJson(Map<String, dynamic>.from(crop)))
        .toList();
  }

  Future<CropModel> addCrop(CropModel crop) async {
    final response = await ApiClient.post(
      'farmer/farms/${crop.farmId}/crops',
      crop.toJson(),
    );
    if (response is! Map) {
      throw StateError('Invalid crop response from server.');
    }

    return CropModel.fromJson(Map<String, dynamic>.from(response));
  }

  Future<void> deleteCrop(String farmId, String cropId) async {
    await ApiClient.delete('farmer/farms/$farmId/crops/$cropId');
  }
}
