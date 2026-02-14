import 'package:SurgeryPrepa/data/remote/api/NetworkApiService.dart';
import 'package:SurgeryPrepa/data/remote/api/ApiEndPoints.dart';
import 'package:SurgeryPrepa/services/secure_token_service.dart';

class ChatApiService {
  final NetworkApiService _apiService;
  final SecureTokenService _tokenService;

  ChatApiService([NetworkApiService? apiService, SecureTokenService? tokenService])
      : _apiService = apiService ?? NetworkApiService(),
        _tokenService = tokenService ?? SecureTokenService();

  /// Get authorization headers
  Future<Map<String, String>> _getHeaders() async {
    final token = await _tokenService.getValidToken();
    if (token == null) throw Exception('No auth token available');
    return {'Authorization': 'Bearer $token'};
  }

  /// Get all conversations for the current user
  Future<dynamic> getConversations() async {
    final headers = await _getHeaders();
    final url = ApiEndPoints.conversations();
    return await _apiService.get(url, headers: headers);
  }

  /// Create or get a conversation with a specific user
  Future<dynamic> createConversation(String participantId) async {
    final headers = await _getHeaders();
    final url = ApiEndPoints.createConversation();
    final payload = {'participantId': participantId};
    return await _apiService.post(url, payload, headers: headers);
  }

  /// Get a single conversation by ID
  Future<dynamic> getConversation(String conversationId) async {
    final headers = await _getHeaders();
    final url = ApiEndPoints.conversation(conversationId);
    return await _apiService.get(url, headers: headers);
  }

  /// Get messages for a conversation
  Future<dynamic> getMessages({
    required String conversationId,
    int limit = 50,
    String? before,
  }) async {
    final headers = await _getHeaders();
    final queryParams = {
      'limit': limit.toString(),
      if (before != null) 'before': before,
    };
    final url = ApiEndPoints.conversationMessages(conversationId);
    return await _apiService.get(url, headers: headers, queryParams: queryParams);
  }

  /// Mark messages in a conversation as read
  Future<dynamic> markAsRead(String conversationId) async {
    final headers = await _getHeaders();
    final url = ApiEndPoints.markAsRead(conversationId);
    return await _apiService.patch(url, {}, headers: headers);
  }

  /// Search conversations
  Future<dynamic> searchConversations(String query) async {
    final headers = await _getHeaders();
    final queryParams = {'query': query};
    final url = ApiEndPoints.searchConversations();
    return await _apiService.get(url, headers: headers, queryParams: queryParams);
  }

  /// Get users (doctors for patients, patients for doctors)
  Future<dynamic> getUsers({String? role, String? search}) async {
    final headers = await _getHeaders();
    final queryParams = <String, dynamic>{};
    if (role != null) queryParams['role'] = role;
    if (search != null) queryParams['search'] = search;
    
    final url = ApiEndPoints.getUsers();
    return await _apiService.get(url, headers: headers, queryParams: queryParams);
  }
}
