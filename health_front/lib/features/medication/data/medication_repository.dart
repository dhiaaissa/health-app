import 'package:SurgeryPrepa/data/remote/api/ApiEndPoints.dart';
import 'package:SurgeryPrepa/data/remote/api/NetworkApiService.dart';
import 'package:SurgeryPrepa/services/secure_token_service.dart';


class MedicationRepository {
  final NetworkApiService _service;
  final SecureTokenService _tokenService;

  MedicationRepository([NetworkApiService? service, SecureTokenService? tokenService])
      : _service = service ?? NetworkApiService(),
        _tokenService = tokenService ?? SecureTokenService();

  Future<String> _getToken() async {
    final token = await _tokenService.getValidToken();
    if (token == null) throw Exception('No auth token available');
    return token;
  }

  Future<dynamic> addMedication(Map<String, dynamic> payload) async {
    final token = await _getToken();
    final headers = {'Authorization': 'Bearer $token'};
    final url = ApiEndPoints.medications();
    return await _service.post(url, payload, headers: headers);
  }

  /// Fetch medications for the authenticated user.
  /// If [active] is provided, it will be sent as a query parameter.
  Future<dynamic> getMedications({bool? active}) async {
    final token = await _getToken();
    final headers = {'Authorization': 'Bearer $token'};
    final queryParams = active == null ? null : {'active': active ? 'true' : 'false'};
    final url = ApiEndPoints.medications();
    return await _service.get(url, headers: headers, queryParams: queryParams);
  }
}
