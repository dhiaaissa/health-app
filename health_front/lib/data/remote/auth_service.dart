import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:SurgeryPrepa/domain/entities/user.dart';

class AuthService {
  final String baseUrl = "http://localhost:3000/api/auth";

  Future<User?> updateProfile(
      String token, Map<String, dynamic> updateData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(updateData),
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);
        return User.fromJson(decodedData['data'] ?? decodedData);
      } else {
        throw Exception(
            'Failed to update profile: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> getProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);
        return User.fromJson(decodedData['data'] ?? decodedData);
      } else {
        throw Exception('Failed to fetch profile: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
