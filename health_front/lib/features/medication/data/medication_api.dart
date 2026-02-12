import 'package:dio/dio.dart';

class MedicationApi {
  final Dio _dio = Dio();

  Future<List<String>> searchMedication(String query) async {
    if (query.isEmpty) return [];

    try {
      // 1️⃣ Partial text search endpoint
      final url =
          "https://rxnav.nlm.nih.gov/REST/approximateTerm.json?term=$query";

      final response = await _dio.get(
        url,
        options: Options(validateStatus: (_) => true),
      );

      if (response.statusCode != 200) {
        print("RxNav search error: ${response.data}");
        return [];
      }

      final candidates =
          response.data["approximateGroup"]?["candidate"] as List? ?? [];

      List<String> results = [];

      
      for (var item in candidates) {
        final rxcui = item["rxcui"];
        if (rxcui == null) continue;

        final nameUrl =
            "https://rxnav.nlm.nih.gov/REST/rxcui/$rxcui/property.json?propName=RxNorm%20Name";

        final nameResponse = await _dio.get(
          nameUrl,
          options: Options(validateStatus: (_) => true),
        );

        final name = nameResponse.data["propConceptGroup"]?["propConcept"]?[0]
            ?["propValue"];

        if (name != null && name.toString().isNotEmpty) {
          results.add(name);
        }
      }

      return results.toSet().toList(); // remove duplicates
    } catch (e) {
      print("Medication API Error: $e");
      return [];
    }
  }
}
