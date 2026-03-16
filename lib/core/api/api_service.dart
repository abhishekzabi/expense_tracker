import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';

// Handles all API calls to the backend
class ApiService {
  final String baseUrl = ApiConstants.baseUrl;
  String? _token;

  // Set auth token after login
  void setToken(String token) {
    _token = token;
  }

  // Headers for all requests - includes auth token if available
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // Auth endpoints
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConstants.sendOtp}'),
      headers: _headers,
      body: jsonEncode({'phone': phone}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to send OTP: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> createAccount(String phone, String nickname) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${ApiConstants.createAccount}'),
        headers: _headers,
        body: jsonEncode({
          'phone': phone,
          'nickname': nickname,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data;
      } else {
        final errorBody = response.body;
        throw Exception('Failed to create account: Status ${response.statusCode}, Body: $errorBody');
      }
    } catch (e) {
      throw Exception('Error creating account: $e');
    }
  }

  // Category endpoints
  Future<List<CategoryModel>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConstants.getCategories}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 'success') {
        // Convert API response to CategoryModel list
        final categories = (data['categories'] as List)
            .map((item) => CategoryModel(
                  id: item['id'] as String,
                  name: item['name'] as String,
                  isSynced: true, // From API, so already synced
                ))
            .toList();
        return categories;
      }
      throw Exception('API returned error: ${data['message']}');
    } else {
      throw Exception('Failed to fetch categories: ${response.body}');
    }
  }

  Future<List<String>> addCategories(List<CategoryModel> categories) async {
    final syncedIds = <String>[];
    
    // API requires sending categories one by one
    for (final category in categories) {
      try {
        final response = await http.post(
          Uri.parse('$baseUrl${ApiConstants.addCategories}'),
          headers: _headers,
          body: jsonEncode(category.toApiMap()),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          if (data['status'] == 'success') {
            final ids = List<String>.from(data['synced_ids'] ?? []);
            syncedIds.addAll(ids);
          } else {
            throw Exception('API returned error: ${data['message']}');
          }
        } else {
          throw Exception('Failed to add category: ${response.body}');
        }
      } catch (e) {
        // Continue with other categories even if one fails
      }
    }
    
    return syncedIds;
  }

  Future<List<String>> deleteCategories(List<String> ids) async {
    final response = await http.delete(
      Uri.parse('$baseUrl${ApiConstants.deleteCategories}'),
      headers: _headers,
      body: jsonEncode({'ids': ids}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 'success') {
        return List<String>.from(data['deleted_ids'] ?? []);
      }
      throw Exception('API returned error: ${data['message']}');
    } else {
      throw Exception('Failed to delete categories: ${response.body}');
    }
  }

  // Transaction endpoints
  Future<List<TransactionModel>> getTransactions() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConstants.getTransactions}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 'success') {
        // Parse API response to TransactionModel list
        final transactions = (data['transactions'] as List)
            .map((item) => TransactionModel(
                  id: item['id'] as String,
                  amount: (item['amount'] as num).toDouble(),
                  note: item['note'] as String? ?? '',
                  type: item['type'] as String,
                  categoryId: item['category_id'] as String? ?? '',
                  timestamp: item['timestamp'] as String,
                  isSynced: true, // From API, so already synced
                ))
            .toList();
        return transactions;
      }
      throw Exception('API returned error: ${data['message']}');
    } else {
      throw Exception('Failed to fetch transactions: ${response.body}');
    }
  }

  Future<List<String>> addTransactions(List<TransactionModel> transactions) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConstants.addTransactions}'),
      headers: _headers,
      body: jsonEncode({
        'transactions': transactions.map((t) => t.toApiMap()).toList(),
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 'success') {
        return List<String>.from(data['synced_ids'] ?? []);
      }
      throw Exception('API returned error: ${data['message']}');
    } else {
      throw Exception('Failed to add transactions: ${response.body}');
    }
  }

  Future<List<String>> deleteTransactions(List<String> ids) async {
    final response = await http.delete(
      Uri.parse('$baseUrl${ApiConstants.deleteTransactions}'),
      headers: _headers,
      body: jsonEncode({'ids': ids}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 'success') {
        return List<String>.from(data['deleted_ids'] ?? []);
      }
      throw Exception('API returned error: ${data['message']}');
    } else {
      throw Exception('Failed to delete transactions: ${response.body}');
    }
  }
}

