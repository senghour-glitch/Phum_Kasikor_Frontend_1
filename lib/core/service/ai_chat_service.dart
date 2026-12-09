import 'package:phum_kasikors/core/network/api_client.dart';

/// Sends chat turns to Laravel. Provider credentials stay on the backend.
class AiChatService {
  Future<String> sendMessage({
    required String message,
    required List<Map<String, String>> history,
  }) async {
    final response = await ApiClient.post('ai/chat', {
      'message': message,
      'history': history,
    });

    if (response is! Map || response['success'] != true) {
      final detail = response is Map ? response['message'] : null;
      throw Exception(
        detail?.toString() ?? 'The AI assistant could not respond.',
      );
    }

    final answer = response['message']?.toString().trim();
    if (answer == null || answer.isEmpty) {
      throw Exception('The AI assistant returned an empty response.');
    }

    return answer;
  }
}
