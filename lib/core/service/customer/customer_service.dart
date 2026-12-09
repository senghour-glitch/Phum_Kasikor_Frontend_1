// ignore: unused_import
import 'package:phum_kasikors/core/constants/app_constants.dart';
import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/model/customer/costumer_product_model.dart';
import 'package:phum_kasikors/model/customer/costumer_review_model.dart';

class CustomerService {
  Future<ProductResponse> getCustomerProducts({
    int page = 1,
    String? search,
    int? farmId,
    int? categoryId,
  }) async {
    final queryParams = <String, dynamic>{'page': page};
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (farmId != null) {
      queryParams['farm_id'] = farmId;
    }
    if (categoryId != null) {
      queryParams['category_id'] = categoryId;
    }

    final json = await ApiClient.get(
      'customer/products',
      queryParameters: queryParams,
    );
    return ProductResponse.fromJson(json);
  }

  Future<List<ReviewModel>> getProductReviews(int productId) async {
    final json = await ApiClient.get('customer/products/$productId/reviews');
    final dynamic data = json is List
        ? json
        : (json is Map
              ? json['data'] ?? json['reviews'] ?? <dynamic>[]
              : <dynamic>[]);
    if (data is! List) return const <ReviewModel>[];
    return data
        .whereType<Map<dynamic, dynamic>>()
        .map((item) => ReviewModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<CategoryResponse> getCategories() async {
    final json = await ApiClient.get('customer/categories');
    return CategoryResponse.fromJson(json);
  }
}

class CategoryResponse {
  final List<CategoryModel> categories;

  CategoryResponse({required this.categories});

  factory CategoryResponse.fromJson(dynamic json) {
    final dynamic data = json is List
        ? json
        : json is Map
        ? json['data'] ?? json['categories'] ?? <dynamic>[]
        : <dynamic>[];
    if (data is! List) {
      return CategoryResponse(categories: const <CategoryModel>[]);
    }

    return CategoryResponse(
      categories: data
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (item) => CategoryModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}
