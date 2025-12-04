import 'package:depd_mvvm_2025/data/network/network_api_service.dart';
import 'package:depd_mvvm_2025/model/model.dart'; // Ensure this exports Country and InternationalCost

class InternationalRepository {
  // Network service instance
  final _apiServices = NetworkApiServices();

  // Mencari destinasi negara (Search Country)
  // Endpoint: /api/v1/destination/international-destination?search=malaysia&limit=20&offset=0
  Future<List<Country>> fetchInternationalDestination(String query) async {
    // API Call with query parameters
    final response = await _apiServices.getApiResponse(
      'destination/international-destination?search=$query&limit=20',
    );

    // Validasi response meta (Sama seperti HomeRepository)
    final meta = response['meta'];
    if (meta == null || meta['status'] != 'success') {
      throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
    }

    // Parse data country
    final data = response['data'];
    if (data is! List) return [];

    // Map JSON ke object Country
    return data.map((e) => Country.fromJson(e)).toList();
  }

  // Menghitung biaya pengiriman internasional
  // Endpoint: /api/v1/calculate/international-cost
  Future<List<InternationalCost>> checkInternationalCost(
    String origin,       // City ID (e.g. "35")
    String destination,  // Country ID (e.g. "108")
    int weight,          // Weight in grams
    String courier,      // e.g. "jne" or "pos"
  ) async {
    // Kirim request POST
    final response = await _apiServices.postApiResponse(
      'calculate/international-cost', 
      {
        "origin": origin,
        "destination": destination,
        "weight": weight.toString(),
        "courier": courier,
      }
    );

    // Validasi response meta
    final meta = response['meta'];
    if (meta == null || meta['status'] != 'success') {
      throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
    }

    // Parse data biaya pengiriman internasional
    final data = response['data'];
    if (data is! List) return [];

    return data.map((e) => InternationalCost.fromJson(e)).toList();
  }
}