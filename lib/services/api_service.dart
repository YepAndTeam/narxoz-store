import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String baseUrl =
      'https://raw.githubusercontent.com/YepAndTeam/narxoz-store/main/api';
  static const Duration requestTimeout = Duration(seconds: 12);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/products.json'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(requestTimeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Server error (HTTP ${response.statusCode}). Please try again.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const ApiException('Unexpected response format from API.');
      }

      return decoded
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw const ApiException(
        'Connection timed out. Check your internet connection and retry.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Unable to reach Narxoz Store server. Check your connection and tap Retry.',
      );
    }
  }

  Future<Product> fetchProductById(int id) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/products/$id.json'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(requestTimeout);

      if (response.statusCode == 404) {
        throw ApiException('Product #$id was not found.');
      }

      if (response.statusCode != 200) {
        throw ApiException(
          'Server error (HTTP ${response.statusCode}). Please try again.',
        );
      }

      if (response.body.trim().isEmpty || response.body.trim() == 'null') {
        throw ApiException('Product #$id does not exist.');
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw ApiException('Product #$id could not be parsed.');
      }

      return Product.fromJson(decoded);
    } on TimeoutException {
      throw const ApiException('Request timed out while loading product.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Network error while loading product details. Tap Retry to try again.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
