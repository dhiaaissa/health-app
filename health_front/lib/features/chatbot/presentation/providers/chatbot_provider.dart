import 'package:SurgeryPrepa/features/chatbot/data/chat_api.dart';
import 'package:flutter/foundation.dart';

class ChatbotProvider extends ChangeNotifier {
  final ChatApi api = ChatApi();

  final List<Map<String, String>> messages = [];
  bool isLoading = false;
  String? lastError;

  /// Sends a message and appends both user message and bot reply to `messages`.
  /// Errors are captured in `lastError` and logged via debugPrint.
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    if (isLoading) return; // prevent concurrent sends

    lastError = null;
    messages.add({"role": "user", "text": text});
    isLoading = true;
    notifyListeners();

    try {
      final reply = await api.sendMessage(text);
      // reply is a String; ensure it's trimmed and non-empty
      final safeReply = reply.toString().trim();
      messages.add({"role": "bot", "text": safeReply.isNotEmpty ? safeReply : 'Pas de réponse de l\'assistant.'});
    } catch (e, st) {
      lastError = 'Erreur de discussion : $e';
      if (kDebugMode) {
        debugPrint('ChatbotProvider.sendMessage error: $e');
        debugPrint('$st');
      }
      messages.add({"role": "bot", "text": 'Désolé, un problème est survenu.'});
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
