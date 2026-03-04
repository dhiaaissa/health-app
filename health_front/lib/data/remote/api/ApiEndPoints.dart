
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiEndPoints {
  // Read BASE_URL lazily and provide an emulator-friendly fallback.
  static String get baseUrl => dotenv.env['BASE_URL'] ?? 'https://healthappback-production.up.railway.app';

  // Auth
  static String register() => "$baseUrl/api/auth/register";
  static String login() => "$baseUrl/api/auth/login";
  static String me() => "$baseUrl/api/auth/me";
  static String updateProfile() => "$baseUrl/api/auth/profile";
  static String refreshToken() => "$baseUrl/api/auth/refresh-token";
  
  // Medications
  static String medications() => "$baseUrl/api/medications";

  // Chat
  static String conversations() => "$baseUrl/api/chat/conversations";
  static String createConversation() => "$baseUrl/api/chat/conversations";
  static String conversation(String id) => "$baseUrl/api/chat/conversations/$id";
  static String conversationMessages(String id) => "$baseUrl/api/chat/conversations/$id/messages";
  static String markAsRead(String id) => "$baseUrl/api/chat/conversations/$id/read";
  static String searchConversations() => "$baseUrl/api/chat/search";
  static String getUsers() => "$baseUrl/api/users";

  // Fasting Instructions
  static String fastingInstructions() => "$baseUrl/api/fasting-instructions";
  static String fastingInstruction(String id) => "$baseUrl/api/fasting-instructions/$id";
  static String toggleFastingInstruction(String id) => "$baseUrl/api/fasting-instructions/$id/toggle";
  static String patientFastingInstructions(String id) => "$baseUrl/api/fasting-instructions/patient/$id";
}