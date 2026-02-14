import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:SurgeryPrepa/services/secure_token_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentToken;

  // Getters
  bool get isConnected => _isConnected;
  IO.Socket? get socket => _socket;

  // Event callbacks
  final Map<String, List<Function>> _eventListeners = {};

  /// Initialize and connect to Socket.IO server
  Future<void> connect() async {
    if (_isConnected && _socket != null) {
      debugPrint('[SocketService] Already connected');
      return;
    }

    try {
      final token = await SecureTokenService().getValidToken();

      if (token == null) {
        debugPrint('[SocketService] No auth token found');
        return;
      }

      _currentToken = token;
      final baseUrl = dotenv.env['BASE_URL'] ?? 'http://10.0.2.2:3000';

      debugPrint('[SocketService] Connecting to $baseUrl');

      _socket = IO.io(
        baseUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionAttempts(5)
            .setReconnectionDelay(1000)
            .setAuth({'token': token})
            .build(),
      );

      _setupEventHandlers();
      _socket!.connect();
    } catch (e) {
      debugPrint('[SocketService] Connection error: $e');
    }
  }

  /// Setup default event handlers
  void _setupEventHandlers() {
    _socket?.onConnect((_) {
      _isConnected = true;
      debugPrint('[SocketService] Connected to server');
      _notifyListeners('connect', null);
    });

    _socket?.onDisconnect((_) {
      _isConnected = false;
      debugPrint('[SocketService] Disconnected from server');
      _notifyListeners('disconnect', null);
    });

    _socket?.onConnectError((data) {
      debugPrint('[SocketService] Connection error: $data');
      _notifyListeners('connect_error', data);
    });

    _socket?.on('error', (data) {
      debugPrint('[SocketService] Socket error: $data');
      _notifyListeners('error', data);
    });

    // Chat-specific events
    _socket?.on('new_message', (data) {
      debugPrint('[SocketService] New message received: $data');
      _notifyListeners('new_message', data);
    });

    _socket?.on('message_sent', (data) {
      debugPrint('[SocketService] Message sent confirmation: $data');
      _notifyListeners('message_sent', data);
    });

    _socket?.on('message_delivered', (data) {
      debugPrint('[SocketService] Message delivered: $data');
      _notifyListeners('message_delivered', data);
    });

    _socket?.on('message_read_receipt', (data) {
      debugPrint('[SocketService] Message read receipt: $data');
      _notifyListeners('message_read_receipt', data);
    });

    _socket?.on('user_typing', (data) {
      debugPrint('[SocketService] User typing: $data');
      _notifyListeners('user_typing', data);
    });

    _socket?.on('user_stop_typing', (data) {
      debugPrint('[SocketService] User stopped typing: $data');
      _notifyListeners('user_stop_typing', data);
    });

    _socket?.on('user_online', (data) {
      debugPrint('[SocketService] User online: $data');
      _notifyListeners('user_online', data);
    });

    _socket?.on('user_offline', (data) {
      debugPrint('[SocketService] User offline: $data');
      _notifyListeners('user_offline', data);
    });
  }

  /// Disconnect from server
  void disconnect() {
    if (_socket != null) {
      debugPrint('[SocketService] Disconnecting...');
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
      _eventListeners.clear();
    }
  }

  /// Join a conversation room
  void joinConversation(String conversationId) {
    if (!_isConnected || _socket == null) {
      debugPrint('[SocketService] Cannot join conversation - not connected');
      return;
    }

    debugPrint('[SocketService] Joining conversation: $conversationId');
    _socket!.emit('join_conversation', {'conversationId': conversationId});
  }

  /// Send a message
  void sendMessage({
    required String conversationId,
    required String content,
    String messageType = 'text',
    String? tempId,
  }) {
    if (!_isConnected || _socket == null) {
      debugPrint('[SocketService] Cannot send message - not connected');
      return;
    }

    final payload = {
      'conversationId': conversationId,
      'content': content,
      'messageType': messageType,
      if (tempId != null) 'tempId': tempId,
    };

    debugPrint('[SocketService] Sending message: $payload');
    _socket!.emit('send_message', payload);
  }

  /// Mark message as read
  void markMessageAsRead({
    required String messageId,
    required String conversationId,
  }) {
    if (!_isConnected || _socket == null) {
      debugPrint('[SocketService] Cannot mark as read - not connected');
      return;
    }

    _socket!.emit('message_read', {
      'messageId': messageId,
      'conversationId': conversationId,
    });
  }

  /// Start typing indicator
  void startTyping(String conversationId) {
    if (!_isConnected || _socket == null) return;
    _socket!.emit('typing_start', {'conversationId': conversationId});
  }

  /// Stop typing indicator
  void stopTyping(String conversationId) {
    if (!_isConnected || _socket == null) return;
    _socket!.emit('typing_stop', {'conversationId': conversationId});
  }

  /// Register event listener
  void on(String event, Function callback) {
    if (!_eventListeners.containsKey(event)) {
      _eventListeners[event] = [];
    }
    _eventListeners[event]!.add(callback);
  }

  /// Remove event listener
  void off(String event, Function callback) {
    if (_eventListeners.containsKey(event)) {
      _eventListeners[event]!.remove(callback);
    }
  }

  /// Notify all listeners for an event
  void _notifyListeners(String event, dynamic data) {
    if (_eventListeners.containsKey(event)) {
      for (var callback in _eventListeners[event]!) {
        try {
          callback(data);
        } catch (e) {
          debugPrint('[SocketService] Error in listener for $event: $e');
        }
      }
    }
  }

  /// Reconnect with new token (after login)
  Future<void> reconnectWithToken(String token) async {
    _currentToken = token;
    disconnect();
    await Future.delayed(const Duration(milliseconds: 500));
    await connect();
  }
}
