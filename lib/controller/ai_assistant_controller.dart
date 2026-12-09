import 'package:get/get.dart';
import 'package:phum_kasikors/core/network/api_exception.dart';
import 'package:phum_kasikors/core/service/ai_chat_service.dart';
import 'package:phum_kasikors/model/ai_assistant_message_model.dart';

/// Session conversation state for the customer and farmer assistant.
class AiAssistantController extends GetxController {
  final _customerMessages = <AiAssistantMessage>[].obs;
  final _farmerMessages = <AiAssistantMessage>[].obs;
  final isTyping = false.obs;
  final customerError = ''.obs;
  final farmerError = ''.obs;
  final AiChatService _chatService = AiChatService();

  RxList<AiAssistantMessage> messagesFor({required bool isFarmer}) =>
      isFarmer ? _farmerMessages : _customerMessages;

  RxString errorFor({required bool isFarmer}) =>
      isFarmer ? farmerError : customerError;

  void ensureWelcome({required bool isFarmer}) {
    final messages = messagesFor(isFarmer: isFarmer);
    if (messages.isNotEmpty) return;

    messages.add(
      _assistantMessage(
        isFarmer
            ? 'Hi! Ask me about planting, crops, pests, fertilizer, irrigation, farm products, or other farm work.'
            : 'Hi! Ask me about fresh produce, farms, agricultural products, or farming.',
      ),
    );
  }

  Future<void> sendMessage(String text, {required bool isFarmer}) async {
    final value = text.trim();
    if (value.isEmpty || isTyping.value) return;

    final messages = messagesFor(isFarmer: isFarmer);
    ensureWelcome(isFarmer: isFarmer);
    messages.add(
      AiAssistantMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: value,
        sender: AiMessageSender.user,
        createdAt: DateTime.now(),
      ),
    );
    await _requestReply(isFarmer: isFarmer, currentMessage: value);
  }

  Future<void> retryLastMessage({required bool isFarmer}) async {
    final messages = messagesFor(isFarmer: isFarmer);
    if (messages.isEmpty || messages.last.sender != AiMessageSender.user) {
      return;
    }
    await _requestReply(isFarmer: isFarmer, currentMessage: messages.last.text);
  }

  Future<void> _requestReply({
    required bool isFarmer,
    required String currentMessage,
  }) async {
    final messages = messagesFor(isFarmer: isFarmer);
    final error = errorFor(isFarmer: isFarmer);
    error.value = '';
    isTyping.value = true;

    try {
      final turns = messages
          .where((message) => message.id != messages.first.id)
          .toList();
      if (turns.isNotEmpty && turns.last.sender == AiMessageSender.user) {
        turns.removeLast();
      }

      final history = turns
          .map(
            (message) => {
              'role': message.sender == AiMessageSender.user
                  ? 'user'
                  : 'assistant',
              'text': message.text,
            },
          )
          .toList();

      final reply = await _chatService.sendMessage(
        message: currentMessage,
        history: history,
      );
      messages.add(_assistantMessage(reply));
    } catch (exception) {
      error.value = _friendlyError(exception);
    } finally {
      isTyping.value = false;
    }
  }

  void clearConversation({required bool isFarmer}) {
    messagesFor(isFarmer: isFarmer).clear();
    errorFor(isFarmer: isFarmer).value = '';
    ensureWelcome(isFarmer: isFarmer);
  }

  AiAssistantMessage _assistantMessage(String text) => AiAssistantMessage(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    text: text,
    sender: AiMessageSender.assistant,
    createdAt: DateTime.now(),
  );

  String _friendlyError(Object error) {
    if (error is ApiException) {
      return switch (error.statusCode) {
        401 => 'Your session expired. Please sign in again.',
        429 =>
          'You have sent several messages quickly. Please wait a moment and retry.',
        503 => 'The AI assistant is temporarily unavailable. Please try again.',
        422 => 'Please enter a valid question and try again.',
        _ =>
          'Unable to reach the AI assistant. Check your connection and retry.',
      };
    }

    final message = error.toString();
    if (message.contains('401')) {
      return 'Your session expired. Please sign in again.';
    }
    if (message.contains('429')) {
      return 'You have sent several messages quickly. Please wait a moment and retry.';
    }
    if (message.contains('503')) {
      return 'The AI assistant is temporarily unavailable. Please try again.';
    }
    if (message.contains('422')) {
      return 'Please enter a valid question and try again.';
    }
    return 'Unable to reach the AI assistant. Check your connection and retry.';
  }
}
