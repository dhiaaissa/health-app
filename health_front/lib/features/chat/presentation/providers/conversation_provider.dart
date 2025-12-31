import 'package:flutter/foundation.dart';
import 'package:SurgeryPrepa/features/chat/data/chat_repository.dart';
import 'package:SurgeryPrepa/features/chat/models/conversation_model.dart';

class ConversationProvider extends ChangeNotifier {
  final ChatRepository _repository;

  List<ConversationModel> _conversations = [];
  bool _loading = false;
  String? _error;
  String _searchQuery = '';
  Map<String, bool> _onlineUsers = {}; // userId -> isOnline

  ConversationProvider({ChatRepository? repository})
      : _repository = repository ?? ChatRepository() {
    _init();
  }

  // Getters
  List<ConversationModel> get conversations => _searchQuery.isEmpty
      ? _conversations
      : _conversations.where((c) {
          final participant = c.participant ?? c.participants.firstOrNull;
          if (participant == null) return false;
          return participant.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              participant.email.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

  bool get loading => _loading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  bool get isSocketConnected => _repository.isSocketConnected;

  int get totalUnreadCount {
    // This would need the current user ID to calculate properly
    return _conversations.fold(0, (sum, conv) {
      final unread = conv.unreadCount['current'] ?? 0;
      return sum + unread;
    });
  }

  /// Initialize - connect socket and setup listeners
  Future<void> _init() async {
    await _repository.connectSocket();
    _setupSocketListeners();
  }

  /// Setup socket event listeners
  void _setupSocketListeners() {
    // Listen for new messages to update conversation list
    _repository.onSocketEvent('new_message', (data) {
      _handleNewMessage(data);
    });

    // Listen for online/offline status
    _repository.onSocketEvent('user_online', (data) {
      if (data != null && data['userId'] != null) {
        _onlineUsers[data['userId'].toString()] = true;
        notifyListeners();
      }
    });

    _repository.onSocketEvent('user_offline', (data) {
      if (data != null && data['userId'] != null) {
        _onlineUsers[data['userId'].toString()] = false;
        notifyListeners();
      }
    });
  }

  /// Handle new message from socket
  void _handleNewMessage(dynamic data) {
    if (data == null) return;

    try {
      final conversationId = data['conversationId']?.toString();
      if (conversationId == null) return;

      // Find and update the conversation
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        // Move conversation to top and update last message
        final conv = _conversations[index];
        _conversations.removeAt(index);
        
        // Update unread count
        final currentUnread = conv.unreadCount['current'] ?? 0;
        final updatedConv = conv.copyWith(
          lastMessageAt: DateTime.now(),
          unreadCount: {'current': currentUnread + 1},
        );
        
        _conversations.insert(0, updatedConv);
        notifyListeners();
      } else {
        // New conversation, refresh the list
        fetchConversations();
      }
    } catch (e) {
      debugPrint('[ConversationProvider] Error handling new message: $e');
    }
  }

  /// Fetch all conversations
  Future<void> fetchConversations() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _conversations = await _repository.getConversations();
      // Sort by last message time
      _conversations.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    } catch (e) {
      _error = e.toString();
      debugPrint('[ConversationProvider] Error fetching conversations: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Create or get conversation with a user
  Future<ConversationModel?> createConversation(String participantId) async {
    try {
      final conversation = await _repository.createConversation(participantId);
      
      // Add to list if not already there
      final exists = _conversations.any((c) => c.id == conversation.id);
      if (!exists) {
        _conversations.insert(0, conversation);
        notifyListeners();
      }
      
      return conversation;
    } catch (e) {
      _error = e.toString();
      debugPrint('[ConversationProvider] Error creating conversation: $e');
      notifyListeners();
      return null;
    }
  }

  /// Search conversations
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  /// Check if user is online
  bool isUserOnline(String userId) {
    return _onlineUsers[userId] ?? false;
  }

  /// Mark conversation as read (update unread count)
  void markConversationAsRead(String conversationId) {
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      final conv = _conversations[index];
      _conversations[index] = conv.copyWith(
        unreadCount: {'current': 0},
      );
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _repository.disconnectSocket();
    super.dispose();
  }
}
