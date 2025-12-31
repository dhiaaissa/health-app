import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class ChatApi {
  final Dio _dio = Dio();
  final String _apiKey = dotenv.env["GEMINI_API_KEY"] ?? "";
  final String _modelName = dotenv.env["GEMINI_MODEL"] ?? "gemini-2.5-flash";

  ChatApi() {
    // Add verbose logging to help debug requests/responses
    _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true, requestHeader: true, responseHeader: true));
  }

  Future<String> sendMessage(String message) async {
    if (_apiKey.isEmpty) {
      return "API key missing. Please set GEMINI_API_KEY in .env";
    }

    final url =
        "https://generativelanguage.googleapis.com/v1/models/$_modelName:generateContent?key=$_apiKey";

    try {
      // Allow non-2xx responses through so we can inspect the body/status
      // Use the original 'contents' shape which the server expects.
      final payload = {
        "contents": [
          {"parts": [{"text": message}]}
        ]
      };

      final response = await _dio.post(
        url,
        data: payload,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      // Log status and body for debugging
      debugPrint('Chat API response status: ${response.statusCode}');
      debugPrint('Chat API response body: ${response.data}');

      if (response.statusCode == null || response.statusCode! >= 400) {
        // If configured, return a local fallback so UI remains usable.
        final useFallback = (dotenv.env['USE_LOCAL_CHAT_FALLBACK'] ?? 'false').toLowerCase() == 'true';
        final serverMsg = response.data != null ? response.data.toString() : 'No body';
        debugPrint('Server error body: $serverMsg');

        // If server responded 404 for model not found, try listing available models
        if (response.statusCode == 404) {
          try {
            final models = await listModels();
            debugPrint('Available models: $models');
          } catch (e) {
            debugPrint('listModels failed: $e');
          }
        }

        if (useFallback) {
          debugPrint('Using local fallback response due to server error');
          return _mockReply(message);
        }

        return 'Server returned ${response.statusCode}. Check endpoint, API key and request payload.';
      }

      // --- SAFELY PARSE RESPONSE ---
      if (response.data == null) return "No response from server.";

      final candidates = response.data["candidates"];
      if (candidates == null || candidates.isEmpty) {
        return "No answer available.";
      }

      final content = candidates[0]["content"];
      if (content == null) return "No content in response.";

      final parts = content["parts"];
      if (parts == null || parts.isEmpty) {
        return "AI returned an empty response.";
      }

      final text = parts[0]["text"];
      if (text == null) return "AI returned no text.";

      return text;
    } catch (e, st) {
      // Use debugPrint so logs are visible in Flutter tooling
      debugPrint("Chat API Error: $e");
      debugPrint('$st');
      return "Sorry, I couldn't process your request.";
    }
  }

  // Simple deterministic local reply used as a fallback when the remote API fails.
  String _mockReply(String message) {
    return 'Simulated reply: I heard "${message.length > 120 ? message.substring(0,120) + '...' : message}". This is a fallback response.';
  }

  /// Calls the ListModels endpoint and returns the raw response (as string).
  /// Useful for debugging which models and methods are available to the API key.
  Future<String> listModels() async {
    final url = 'https://generativelanguage.googleapis.com/v1/models?key=$_apiKey';
    try {
      final resp = await _dio.get(url, options: Options(validateStatus: (s) => true));
      debugPrint('ListModels status: ${resp.statusCode}');
      debugPrint('ListModels body: ${resp.data}');
      return resp.data != null ? resp.data.toString() : 'No body';
    } catch (e, st) {
      debugPrint('ListModels error: $e');
      debugPrint('$st');
      rethrow;
    }
  }
}
