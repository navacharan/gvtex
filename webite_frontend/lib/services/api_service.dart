import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000';
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  static Future<List<String>> fetchCategories() async {
    final res =
        await http.get(Uri.parse('$baseUrl/api/categories'), headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load categories (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => e['name'] as String).toList();
  }

  static Future<List<Product>> fetchProducts({
    String? category,
    String? query,
  }) async {
    final params = <String, String>{};
    if (category != null && category != 'All') {
      params['category'] = category;
    }
    if (query != null && query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }
    final uri = Uri.parse('$baseUrl/api/products')
        .replace(queryParameters: params.isEmpty ? null : params);

    final res = await http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load products (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<CartItem>> fetchCart(String sessionId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/cart/$sessionId'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to load cart (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<CartItem> addToCart({
    required String sessionId,
    required String productId,
    required String selectedSize,
    required String selectedColor,
    required int quantity,
    String? customerName,
    String? customerPhone,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/cart'),
      headers: _headers,
      body: jsonEncode({
        'session_id': sessionId,
        'product_id': productId,
        'selected_size': selectedSize,
        'selected_color': selectedColor,
        'quantity': quantity,
        if (customerName != null) 'customer_name': customerName,
        if (customerPhone != null) 'customer_phone': customerPhone,
      }),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('Failed to add to cart (${res.statusCode})');
    }
    return CartItem.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  static Future<void> updateCartQuantity(int itemId, int quantity) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/cart/$itemId'),
      headers: _headers,
      body: jsonEncode({'quantity': quantity}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to update cart (${res.statusCode})');
    }
  }

  static Future<void> deleteCartItem(int itemId) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/cart/$itemId'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to remove cart item (${res.statusCode})');
    }
  }

  static Future<Map<String, dynamic>> placeOrder({
    required String sessionId,
    required String customerName,
    required String customerPhone,
    required String address,
    required String city,
    required String pincode,
    double? latitude,
    double? longitude,
    required String paymentMethod,
    String paymentStatus = 'Unpaid',
    String? paymentId,
    required List<CartItem> items,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/orders'),
      headers: _headers,
      body: jsonEncode({
        'session_id': sessionId,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'address': address,
        'city': city,
        'pincode': pincode,
        'latitude': latitude,
        'longitude': longitude,
        'payment_method': paymentMethod,
        'payment_status': paymentStatus,
        if (paymentId != null) 'payment_id': paymentId,
        'items': items
            .map((i) => {
                  'product_id': i.product.id,
                  'product_name': i.product.name,
                  'selected_size': i.selectedSize,
                  'selected_color': i.selectedColor,
                  'quantity': i.quantity,
                  'unit_price': i.product.price,
                })
            .toList(),
      }),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('Failed to place order (${res.statusCode})');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<List<Map<String, dynamic>>> trackOrders({
    String? phone,
    int? orderId,
  }) async {
    final params = <String, String>{};
    if (orderId != null) {
      params['order_id'] = '$orderId';
    } else if (phone != null && phone.trim().isNotEmpty) {
      params['phone'] = phone.trim();
    }
    final uri =
        Uri.parse('$baseUrl/api/orders/track').replace(queryParameters: params);
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to track orders (${res.statusCode})');
    }
    return List<Map<String, dynamic>>.from(jsonDecode(res.body) as List);
  }

  static Future<Map<String, dynamic>> registerCustomer({
    required String name,
    required String phone,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/customers/register'),
      headers: _headers,
      body: jsonEncode({'name': name, 'phone': phone, 'password': password}),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      final err = jsonDecode(res.body);
      throw Exception(err['detail'] ?? 'Registration failed');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> loginCustomer({
    required String phone,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/customers/login'),
      headers: _headers,
      body: jsonEncode({'phone': phone, 'password': password}),
    );
    if (res.statusCode != 200) {
      final err = jsonDecode(res.body);
      throw Exception(err['detail'] ?? 'Login failed');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> createPaymentOrder(
      double amountInr) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/payments/create-order'),
      headers: _headers,
      body: jsonEncode({'amount_inr': amountInr}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to create payment order (${res.statusCode})');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<void> verifyPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/payments/verify'),
      headers: _headers,
      body: jsonEncode({
        'razorpay_order_id': orderId,
        'razorpay_payment_id': paymentId,
        'razorpay_signature': signature,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Payment verification failed');
    }
  }

  static Future<List<Product>> fetchFavorites(String sessionId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/favorites/$sessionId'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to load favorites (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
    return data
        .where((e) => e['product'] != null)
        .map((e) => Product.fromJson(e['product'] as Map<String, dynamic>))
        .toList();
  }

  static Future<bool> toggleFavorite({
    required String sessionId,
    required String productId,
    String? customerName,
    String? customerPhone,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/favorites/toggle'),
      headers: _headers,
      body: jsonEncode({
        'session_id': sessionId,
        'product_id': productId,
        if (customerName != null) 'customer_name': customerName,
        if (customerPhone != null) 'customer_phone': customerPhone,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to toggle favorite');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['favorited'] as bool? ?? false;
  }

  static Future<String> sendChatMessage(String message) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/chat'),
      headers: _headers,
      body: jsonEncode({'message': message}),
    );
    if (res.statusCode != 200) {
      throw Exception('Chat error (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['reply'] as String? ?? 'Sorry, please try again.';
  }

  static Future<Map<String, dynamic>> fetchRewards(String phone) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/rewards/$phone'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to load rewards (${res.statusCode})');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> redeemReward({
    required String phone,
    required int pointsCost,
    required String couponTitle,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/rewards/redeem'),
      headers: _headers,
      body: jsonEncode({
        'phone': phone,
        'points_cost': pointsCost,
        'coupon_title': couponTitle,
      }),
    );
    if (res.statusCode != 200) {
      final err = jsonDecode(res.body);
      throw Exception(err['detail'] ?? 'Redeem failed');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
