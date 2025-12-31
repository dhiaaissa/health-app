import 'package:SurgeryPrepa/features/chat/data/chat_api_service.dart';
import 'package:SurgeryPrepa/features/chat/data/socket_service.dart';
import 'package:SurgeryPrepa/features/chat/models/conversation_model.dart';
import 'package:SurgeryPrepa/features/chat/models/message_model.dart';
import 'package:SurgeryPrepa/features/chat/models/user_model.dart';

class ChatRepository {
  final ChatApiService _apiService;
  final SocketService _socketService;

  ChatRepository({
    ChatApiService? apiService,
    SocketService? socketService,
  })  : _apiService = apiService ?? ChatApiService(),
        _socketService = socketService ?? SocketService();

  // ==================== API Methods ====================

  /// Get all conversations
  Future<List<ConversationModel>> getConversations() async {
    try {
      final response = await _apiService.getConversations();
      final data = response['data'] as List<dynamic>?;
      if (data == null) return [];

      return data
          .map((e) => ConversationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Create or get conversation with a user
  Future<ConversationModel> createConversation(String participantId) async {
    try {
      final response = await _apiService.createConversation(participantId);
      final data = response['data'];
      return ConversationModel.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  /// Get single conversation
  Future<ConversationModel> getConversation(String conversationId) async {
    try {
      final response = await _apiService.getConversation(conversationId);
      final data = response['data'];
      return ConversationModel.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  /// Get messages for a conversation
  Future<List<MessageModel>> getMessages({
    required String conversationId,
    int limit = 50,
    String? before,
  }) async {
    try {
      final response = await _apiService.getMessages(
        conversationId: conversationId,
        limit: limit,
        before: before,
      );
      final data = response['data'] as List<dynamic>?;
      if (data == null) return [];

      return data
          .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Mark messages as read
  Future<void> markAsRead(String conversationId) async {
    try {
      await _apiService.markAsRead(conversationId);
    } catch (e) {
      rethrow;
    }
  }

  /// Search conversations
  Future<List<ConversationModel>> searchConversations(String query) async {
    try {
      final response = await _apiService.searchConversations(query);
      final data = response['data'] as List<dynamic>?;
      if (data == null) return [];

      return data
          .map((e) => ConversationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Get users for selection (doctors or patients)
  Future<List<ChatUser>> getUsers({String? role, String? search}) async {
    try {
      final response = await _apiService.getUsers(role: role, search: search);
      final data = response['data'] as List<dynamic>?;
      if (data == null) return [];

      return data
          .map((e) => ChatUser.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // ==================== Socket Methods ====================

  /// Connect to Socket.IO server
  Future<void> connectSocket() async {
    await _socketService.connect();
  }

  /// Disconnect from Socket.IO server
  void disconnectSocket() {
    _socketService.disconnect();
  }

  /// Join a conversation room
  void joinConversation(String conversationId) {
    _socketService.joinConversation(conversationId);
  }

  /// Send a message via socket
  void sendMessage({
    required String conversationId,
    required String content,
    String messageType = 'text',
    String? tempId,
  }) {
    _socketService.sendMessage(
      conversationId: conversationId,
      content: content,
      messageType: messageType,
      tempId: tempId,
    );
  }

  /// Mark message as read via socket
  void markMessageAsRead({
    required String messageId,
    required String conversationId,
  }) {
    _socketService.markMessageAsRead(
      messageId: messageId,
      conversationId: conversationId,
    );
  }

  /// Start typing indicator
  void startTyping(String conversationId) {
    _socketService.startTyping(conversationId);
  }

  /// Stop typing indicator
  void stopTyping(String conversationId) {
    _socketService.stopTyping(conversationId);
  }

  /// Register socket event listener
  void onSocketEvent(String event, Function callback) {
    _socketService.on(event, callback);
  }

  /// Remove socket event listener
  void offSocketEvent(String event, Function callback) {
    _socketService.off(event, callback);
  }

  /// Check if socket is connected
  bool get isSocketConnected => _socketService.isConnected;
}
