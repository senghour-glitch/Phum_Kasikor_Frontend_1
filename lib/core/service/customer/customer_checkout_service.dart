import 'package:phum_kasikors/core/network/api_client.dart';
import 'package:phum_kasikors/model/customer/costumer_order_model.dart';

class CustomerCheckoutService {
  Future<OrderCreateResponse> createOrder({
    required String deliveryAddress,
    required DeliveryMethod deliveryMethod,
    required PaymentMethod paymentMethod,
    String? note,
  }) async {
    final response = await ApiClient.post('customer/orders', {
      'delivery_address': deliveryAddress,
      'delivery_method': deliveryMethod.apiValue,
      'payment_method': paymentMethod.apiValue,
      if (note != null && note.trim().isNotEmpty) 'notes': note.trim(),
    });

    if (response is! Map) {
      throw Exception('Server returned an invalid order response.');
    }
    final json = Map<String, dynamic>.from(response);
    final rawOrder = json['order'] ?? json['data'];
    if (rawOrder is! Map) {
      throw Exception(
        json['message']?.toString() ?? 'Server returned no order data.',
      );
    }

    return OrderCreateResponse(
      order: OrderModel.fromJson(Map<String, dynamic>.from(rawOrder)),
      message: json['message']?.toString(),
    );
  }
}

class OrderCreateResponse {
  final OrderModel order;
  final String? message;

  OrderCreateResponse({required this.order, this.message});
}
