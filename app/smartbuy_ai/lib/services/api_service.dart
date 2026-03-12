import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  // Android Emulator dev: http://10.0.2.2:3000
  // Production (Render.com): https://smartbuy-backend.onrender.com
  static const String baseUrl = kIsWeb
      ? 'https://smartbuy-backend.onrender.com'
      : 'http://10.0.2.2:3000';

  static Future<ProductResult> search({
    required String query,
    String region = 'IN', // 'IN' = India, 'GLOBAL' = worldwide
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/search'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'query': query, 'region': region}),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ProductResult.fromJson(json['data']);
    } else if (response.statusCode == 404) {
      throw Exception('NO_RESULTS');
    } else {
      throw Exception('SERVER_ERROR_${response.statusCode}');
    }
  }

  static Future<bool> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
