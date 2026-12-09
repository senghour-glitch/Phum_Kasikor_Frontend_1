import 'package:phum_kasikors/core/network/api_client.dart';

class CustomerCartService {
  Future<Map<String, dynamic>> getCart() async {
    final json = await ApiClient.get('customer/cart');
    return (json is Map<String, dynamic>) ? json : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> addItem({
    required int productId,
    required int quantity,
  }) async {
    final json = await ApiClient.post('customer/cart/items', {
      'product_id': productId,
      'quantity': quantity,
    });
    return (json is Map<String, dynamic>) ? json : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateItem({
    required int cartItemId,
    required int quantity,
  }) async {
    final json = await ApiClient.put('customer/cart/items/$cartItemId', {
      'quantity': quantity,
    });
    return (json is Map<String, dynamic>) ? json : <String, dynamic>{};
  }

  Future<void> removeItem(int cartItemId) async {
    await ApiClient.delete('customer/cart/items/$cartItemId');
  }

  Future<void> clearCart() async {
    await ApiClient.delete('customer/cart');
  }
}
