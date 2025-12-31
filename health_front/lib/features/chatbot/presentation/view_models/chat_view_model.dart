import 'package:SurgeryPrepa/features/chatbot/presentation/providers/chatbot_provider.dart';
import 'package:flutter/material.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatbotProvider provider;

  ChatViewModel(this.provider);

  TextEditingController input = TextEditingController();

  Future<void> send() async {
    if (input.text.trim().isEmpty) return;
    final text = input.text.trim();
    input.clear();
    await provider.sendMessage(text);
    notifyListeners();
  }
}
