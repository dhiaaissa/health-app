import 'package:SurgeryPrepa/data/remote/api/ApiEndPoints.dart';
import 'package:SurgeryPrepa/data/remote/api/NetworkApiService.dart';
import 'package:SurgeryPrepa/features/fasting/data/models/fasting_instruction.dart';
import 'package:dio/dio.dart';

class FastingService {
  final NetworkApiService _apiService = NetworkApiService();

  Future<List<FastingInstruction>> getFastingInstructions({
    String? patientId,
    bool? active,
    bool? upcoming,
    String? authToken,
  }) async {
    final queryParams = <String, dynamic>{};
    if (patientId != null) queryParams['patientId'] = patientId;
    if (active != null) queryParams['active'] = active.toString();
    if (upcoming != null) queryParams['upcoming'] = upcoming.toString();

    final response = await _apiService.get(
      ApiEndPoints.fastingInstructions(),
      queryParams: queryParams,
      headers: authToken != null ? {'Authorization': 'Bearer $authToken'} : null,
    );

    if (response != null && response['data'] != null) {
      final List data = response['data'];
      return data.map((item) => FastingInstruction.fromJson(item)).toList();
    }
    return [];
  }

  Future<FastingInstruction> getFastingInstruction(String id, {String? authToken}) async {
    final response = await _apiService.get(
      ApiEndPoints.fastingInstruction(id),
      headers: authToken != null ? {'Authorization': 'Bearer $authToken'} : null,
    );

    if (response != null && response['data'] != null) {
      return FastingInstruction.fromJson(response['data']);
    }
    throw Exception('Failed to fetch fasting instruction');
  }

  Future<FastingInstruction> createFastingInstruction(
    FastingInstruction instruction, {
    String? authToken,
  }) async {
    print('FastingService: Creating instruction...');
    print('Payload: ${instruction.toJson()}');
    
    final response = await _apiService.post(
      ApiEndPoints.fastingInstructions(),
      instruction.toJson(),
      headers: authToken != null ? {'Authorization': 'Bearer $authToken'} : null,
    );

    print('FastingService: Response received: $response');

    if (response != null && response['data'] != null) {
      return FastingInstruction.fromJson(response['data']);
    }
    throw Exception('Failed to create fasting instruction');
  }

  Future<FastingInstruction> updateFastingInstruction(
    String id,
    FastingInstruction instruction, {
    String? authToken,
  }) async {
    final response = await _apiService.put(
      ApiEndPoints.fastingInstruction(id),
      instruction.toJson(),
      headers: authToken != null ? {'Authorization': 'Bearer $authToken'} : null,
    );

    if (response != null && response['data'] != null) {
      return FastingInstruction.fromJson(response['data']);
    }
    throw Exception('Failed to update fasting instruction');
  }

  Future<void> deleteFastingInstruction(String id, {String? authToken}) async {
    await _apiService.delete(
      ApiEndPoints.fastingInstruction(id),
      authToken != null ? Options(headers: {'Authorization': 'Bearer $authToken'}) : null,
    );
  }

  Future<FastingInstruction> toggleActiveStatus(String id, {String? authToken}) async {
    final response = await _apiService.patch(
      ApiEndPoints.toggleFastingInstruction(id),
      {},
      headers: authToken != null ? {'Authorization': 'Bearer $authToken'} : null,
    );

    if (response != null && response['data'] != null) {
      return FastingInstruction.fromJson(response['data']);
    }
    throw Exception('Failed to toggle active status');
  }

  Future<List<FastingInstruction>> getPatientFastingInstructions(
    String patientId, {
    String? authToken,
  }) async {
    final response = await _apiService.get(
      ApiEndPoints.patientFastingInstructions(patientId),
      headers: authToken != null ? {'Authorization': 'Bearer $authToken'} : null,
    );

    if (response != null && response['data'] != null) {
      final List data = response['data'];
      return data.map((item) => FastingInstruction.fromJson(item)).toList();
    }
    return [];
  }
}
