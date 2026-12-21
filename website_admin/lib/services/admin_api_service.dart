import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminApiService {
  static const String baseUrl = 'http://localhost:8000';

  static Future<bool> login(String username, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/admin/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    return res.statusCode == 200;
  }

  static Future<List<Map<String, dynamic>>> fetchOrders() async {
    final res = await http.get(Uri.parse('$baseUrl/api/orders'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load orders (${res.statusCode})');
    }
    return List<Map<String, dynamic>>.from(jsonDecode(res.body) as List);
  }

  static Future<void> updateOrderStatus(int orderId, String status) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/orders/$orderId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to update status (${res.statusCode})');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchActiveCarts() async {
    final res = await http.get(Uri.parse('$baseUrl/api/admin/carts'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load carts (${res.statusCode})');
    }
    return List<Map<String, dynamic>>.from(jsonDecode(res.body) as List);
  }

  static Future<List<Map<String, dynamic>>> fetchProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/api/products'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load products (${res.statusCode})');
    }
    return List<Map<String, dynamic>>.from(jsonDecode(res.body) as List);
  }

  static Future<void> createProduct(Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/products'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('Failed to create product (${res.statusCode})');
    }
  }

  static Future<void> deleteProduct(String productId) async {
    final res =
        await http.delete(Uri.parse('$baseUrl/api/products/$productId'));
    if (res.statusCode != 200) {
      throw Exception('Failed to delete product (${res.statusCode})');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchCategories() async {
    final res = await http.get(Uri.parse('$baseUrl/api/categories'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load categories (${res.statusCode})');
    }
    return List<Map<String, dynamic>>.from(jsonDecode(res.body) as List);
  }

  static Future<void> createCategory(String name) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/categories'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name}),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('Failed to create category (${res.statusCode})');
    }
  }

  static Future<void> deleteCategory(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/api/categories/$id'));
    if (res.statusCode != 200) {
      throw Exception('Failed to delete category (${res.statusCode})');
    }
  }

  static Future<void> deleteCartItem(int itemId) async {
    final res = await http.delete(Uri.parse('$baseUrl/api/cart/$itemId'));
    if (res.statusCode != 200) {
      throw Exception('Failed to remove cart item (${res.statusCode})');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchFavorites() async {
    final res = await http.get(Uri.parse('$baseUrl/api/admin/favorites'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load favorites (${res.statusCode})');
    }
    return List<Map<String, dynamic>>.from(jsonDecode(res.body) as List);
  }

  static Future<void> deleteFavorite(int favId) async {
    final res = await http.delete(Uri.parse('$baseUrl/api/favorites/$favId'));
    if (res.statusCode != 200) {
      throw Exception('Failed to remove favorite (${res.statusCode})');
    }
  }
}
