import 'package:flutter/foundation.dart';
import 'package:SurgeryPrepa/features/chat/data/chat_repository.dart';
import 'package:SurgeryPrepa/features/chat/models/message_model.dart';
import 'package:SurgeryPrepa/features/chat/models/conversation_model.dart';

class ChatMessageProvider extends ChangeNotifier {
  final ChatRepository _repository;

  String? _currentConversationId;
  ConversationModel? _currentConversation;
  List<MessageModel> _messages = [];
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  String? _typingUserId;
  String? _typingUserName;
  bool _hasMore = true;
  String? _currentUserId;

  ChatMessageProvider({ChatRepository? repository})
      : _repository = repository ?? ChatRepository();

  // Getters
  List<MessageModel> get messages => _messages;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  bool get hasMore => _hasMore;
  ConversationModel? get currentConversation => _currentConversation;
  String? get typingUserName => _typingUserName;
  bool get isTyping => _typingUserName != null;

  /// Initialize chat for a conversation
  Future<void> initChat({
    required String conversationId,
    required String currentUserId,
  }) async {
    if (_currentConversationId == conversationId) {
      // Already initialized for this conversation
      return;
    }

    // Clean up previous conversation
    if (_currentConversationId != null) {
      _cleanupSocketListeners();
    }

    _currentConversationId = conversationId;
    _currentUserId = currentUserId;
    _messages = [];
    _hasMore = true;
    _typingUserId = null;
    _typingUserName = null;

    // Join the conversation room
    _repository.joinConversation(conversationId);

    // Setup socket listeners
    _setupSocketListeners();

    // Fetch conversation details and messages
    await Future.wait([
      _fetchConversation(),
      fetchMessages(),
    ]);

    // Mark messages as read
    await _markAsRead();
  }

  /// Fetch conversation details
  Future<void> _fetchConversation() async {
    if (_currentConversationId == null) return;

    try {
      _currentConversation = await _repository.getConversation(_currentConversationId!);
      notifyListeners();
    } catch (e) {
      debugPrint('[ChatMessageProvider] Error fetching conversation: $e');
    }
  }

  /// Setup socket event listeners
  void _setupSocketListeners() {
    _repository.onSocketEvent('new_message', _handleNewMessage);
    _repository.onSocketEvent('message_sent', _handleMessageSent);
    _repository.onSocketEvent('message_delivered', _handleMessageDelivered);
    _repository.onSocketEvent('message_read_receipt', _handleMessageRead);
    _repository.onSocketEvent('user_typing', _handleUserTyping);
    _repository.onSocketEvent('user_stop_typing', _handleUserStopTyping);
  }

  /// Cleanup socket listeners
  void _cleanupSocketListeners() {
    _repository.offSocketEvent('new_message', _handleNewMessage);
    _repository.offSocketEvent('message_sent', _handleMessageSent);
    _repository.offSocketEvent('message_delivered', _handleMessageDelivered);
    _repository.offSocketEvent('message_read_receipt', _handleMessageRead);
    _repository.offSocketEvent('user_typing', _handleUserTyping);
    _repository.offSocketEvent('user_stop_typing', _handleUserStopTyping);
  }

  /// Fetch messages
  Future<void> fetchMessages({bool loadMore = false}) async {
    if (_currentConversationId == null) return;
    if (loadMore && !_hasMore) return;

    if (loadMore) {
      _loadingMore = true;
    } else {
      _loading = true;
    }
    _error = null;
    notifyListeners();

    try {
      final before = loadMore && _messages.isNotEmpty ? _messages.last.id : null;
      
      final newMessages = await _repository.getMessages(
        conversationId: _currentConversationId!,
        limit: 50,
        before: before,
      );

      if (loadMore) {
        _messages.addAll(newMessages);
      } else {
        _messages = newMessages;
      }

      // Check if there are more messages
      _hasMore = newMessages.length >= 50;

      // Sort messages by creation time (newest first for display)
      _messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      _error = e.toString();
      debugPrint('[ChatMessageProvider] Error fetching messages: $e');
    } finally {
      _loading = false;
      _loadingMore = false;
      notifyListeners();
    }
  }

  /// Send a message
  Future<void> sendMessage(String content) async {
    if (_currentConversationId == null || content.trim().isEmpty) return;

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();

    // Create optimistic message
    final optimisticMessage = MessageModel(
      id: tempId,
      conversationId: _currentConversationId!,
      senderId: _currentUserId ?? '',
      content: content.trim(),
      messageType: 'text',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      tempId: tempId,
    );

    // Add to list immediately (optimistic update)
    _messages.insert(0, optimisticMessage);
    notifyListeners();

    // Send via socket
    _repository.sendMessage(
      conversationId: _currentConversationId!,
      content: content.trim(),
      messageType: 'text',
      tempId: tempId,
    );
  }

  /// Handle new message from socket
  void _handleNewMessage(dynamic data) {
    if (data == null) return;
    
    try {
      final conversationId = data['conversationId']?.toString();
      if (conversationId != _currentConversationId) return;

      final message = MessageModel.fromJson(data['message'] as Map<String, dynamic>);
      
      // Check if message already exists (avoid duplicates)
      final exists = _messages.any((m) => m.id == message.id);
      if (!exists) {
        _messages.insert(0, message);
        notifyListeners();

        // Mark as read if it's from another user
        if (message.senderId != _currentUserId) {
          _markMessageAsRead(message.id);
        }
      }
    } catch (e) {
      debugPrint('[ChatMessageProvider] Error handling new message: $e');
    }
  }

  /// Handle message sent confirmation
  void _handleMessageSent(dynamic data) {
    if (data == null) return;

    try {
      final tempId = data['tempId']?.toString();
      final message = MessageModel.fromJson(data['message'] as Map<String, dynamic>);

      // Replace optimistic message with real one
      if (tempId != null) {
        final index = _messages.indexWhere((m) => m.tempId == tempId);
        if (index != -1) {
          _messages[index] = message;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('[ChatMessageProvider] Error handling message sent: $e');
    }
  }

  /// Handle message delivered
  void _handleMessageDelivered(dynamic data) {
    if (data == null) return;

    try {
      final messageId = data['messageId']?.toString();
      if (messageId == null) return;

      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        // Update delivery status (you could add visual indicator)
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[ChatMessageProvider] Error handling message delivered: $e');
    }
  }

  /// Handle message read receipt
  void _handleMessageRead(dynamic data) {
    if (data == null) return;

    try {
      final messageId = data['messageId']?.toString();
      if (messageId == null) return;

      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        // Update read status (you could add visual indicator)
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[ChatMessageProvider] Error handling message read: $e');
    }
  }

  /// Handle user typing
  void _handleUserTyping(dynamic data) {
    if (data == null) return;

    try {
      final conversationId = data['conversationId']?.toString();
      if (conversationId != _currentConversationId) return;

      final userId = data['userId']?.toString();
      if (userId == _currentUserId) return; // Ignore own typing

      _typingUserId = userId;
      _typingUserName = data['name']?.toString() ?? 'Utilisateur';
      notifyListeners();
    } catch (e) {
      debugPrint('[ChatMessageProvider] Error handling typing: $e');
    }
  }

  /// Handle user stop typing
  void _handleUserStopTyping(dynamic data) {
    if (data == null) return;

    try {
      final conversationId = data['conversationId']?.toString();
      if (conversationId != _currentConversationId) return;

      _typingUserId = null;
      _typingUserName = null;
      notifyListeners();
    } catch (e) {
      debugPrint('[ChatMessageProvider] Error handling stop typing: $e');
    }
  }

  /// Start typing indicator
  void startTyping() {
    if (_currentConversationId != null) {
      _repository.startTyping(_currentConversationId!);
    }
  }

  /// Stop typing indicator
  void stopTyping() {
    if (_currentConversationId != null) {
      _repository.stopTyping(_currentConversationId!);
    }
  }

  /// Mark all messages as read
  Future<void> _markAsRead() async {
    if (_currentConversationId == null) return;

    try {
      await _repository.markAsRead(_currentConversationId!);
    } catch (e) {
      debugPrint('[ChatMessageProvider] Error marking as read: $e');
    }
  }

  /// Mark specific message as read
  void _markMessageAsRead(String messageId) {
    if (_currentConversationId == null) return;

    _repository.markMessageAsRead(
      messageId: messageId,
      conversationId: _currentConversationId!,
    );
  }

  /// Clear current chat
  void clearChat() {
    if (_currentConversationId != null) {
      _cleanupSocketListeners();
    }
    
    _currentConversationId = null;
    _currentConversation = null;
    _messages = [];
    _typingUserId = null;
    _typingUserName = null;
    _hasMore = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _cleanupSocketListeners();
    super.dispose();
  }
}
