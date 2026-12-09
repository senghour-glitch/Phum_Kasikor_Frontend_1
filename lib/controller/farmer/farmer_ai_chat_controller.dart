import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phum_kasikors/core/network/api_exception.dart';
import 'package:phum_kasikors/core/service/ai_chat_service.dart';
import 'package:phum_kasikors/model/farmer/farmer_ai_message_model.dart';

class FarmerAiChatController extends GetxController {
  final AiChatService _chatService = AiChatService();
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final RxList<FarmerAiMessage> messages = <FarmerAiMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    messages.add(
      FarmerAiMessage(
        text:
            'Hello! I’m Phum Kasikor AI 🌱\n\n'
            'I can help with crops, plant diseases, pests, watering, fertilizer, soil, and harvesting.\n\n'
            'Ask your question in Khmer or English.',
        isUser: false,
      ),
    );
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || isLoading.value) return;

    messageController.clear();
    messages.add(FarmerAiMessage(text: text, isUser: true));
    await _sendToAssistant(text);
  }

  Future<void> retryLastMessage() async {
    if (isLoading.value || messages.isEmpty || !messages.last.isUser) return;
    await _sendToAssistant(messages.last.text);
  }

  Future<void> _sendToAssistant(String text) async {
    errorMessage.value = '';
    isLoading.value = true;
    await _scrollToBottom();

    try {
      final turns = messages.skip(1).toList();
      if (turns.isNotEmpty && turns.last.isUser) turns.removeLast();
      final history = turns
          .map(
            (message) => {
              'role': message.isUser ? 'user' : 'assistant',
              'text': message.text,
            },
          )
          .toList();

      final reply = await _chatService.sendMessage(
        message: text,
        history: history,
      );
      messages.add(FarmerAiMessage(text: reply, isUser: false));
      await _scrollToBottom();
    } catch (error) {
      errorMessage.value = _getErrorMessage(error);
    } finally {
      isLoading.value = false;
    }
  }

  String _getErrorMessage(Object error) {
    if (error is ApiException) {
      return switch (error.statusCode) {
        401 => 'Your session has expired. Please log in again.',
        422 => 'Please enter a valid farming question.',
        429 => 'Too many messages. Please wait a moment and try again.',
        503 => 'The agriculture assistant is temporarily unavailable.',
        _ =>
          'Unable to connect to the agriculture assistant. Check your connection and retry.',
      };
    }

    final message = error.toString();
    if (message.contains('401')) {
      return 'Your session has expired. Please log in again.';
    }
    if (message.contains('422')) {
      return 'Please enter a valid farming question.';
    }
    if (message.contains('429')) {
      return 'Too many messages. Please wait a moment and try again.';
    }
    if (message.contains('503')) {
      return 'The agriculture assistant is temporarily unavailable.';
    }
    return 'Unable to connect to the agriculture assistant. Check your connection and retry.';
  }

  void clearChat() {
    messages.clear();
    errorMessage.value = '';
    _addWelcomeMessage();
  }

  Future<void> _scrollToBottom() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (!scrollController.hasClients) return;
    await scrollController.animateTo(
      scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
