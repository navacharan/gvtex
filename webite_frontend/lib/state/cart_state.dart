import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class CartState extends ChangeNotifier {
  String _sessionId = 'guest-${DateTime.now().millisecondsSinceEpoch}';
  String? _customerName;
  String? _customerPhone;
  final List<CartItem> _items = [];
  final List<Product> _favorites = [];

  List<Product> get favorites => List.unmodifiable(_favorites);
  Set<String> get favoriteIds => _favorites.map((p) => p.id).toSet();

  String get sessionId => _sessionId;
  String? get customerName => _customerName;
  String? get customerPhone => _customerPhone;
  bool get isLoggedIn => _customerName != null;

  Future<void> setLoggedInUser(String name, String phone) async {
    _customerName = name;
    _customerPhone = phone;
    _sessionId = 'user-$phone';
    _items.clear();
    notifyListeners();
    await loadFromBackend();
  }

  void logout() {
    _customerName = null;
    _customerPhone = null;
    _sessionId = 'guest-${DateTime.now().millisecondsSinceEpoch}';
    _items.clear();
    notifyListeners();
  }

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.total);

  double get deliveryFee => subtotal >= 999 || subtotal == 0 ? 0 : 60;

  double get grandTotal => subtotal + deliveryFee;

  Future<void> loadFromBackend() async {
    try {
      final fetched = await ApiService.fetchCart(sessionId);
      final favs = await ApiService.fetchFavorites(sessionId);
      _items
        ..clear()
        ..addAll(fetched);
      _favorites
        ..clear()
        ..addAll(favs);
      notifyListeners();
    } catch (_) {
      // Keep local state if backend is temporarily unreachable
    }
  }

  Future<void> toggleFavorite(Product product) async {
    final exists = _favorites.any((p) => p.id == product.id);
    if (exists) {
      _favorites.removeWhere((p) => p.id == product.id);
    } else {
      _favorites.add(product);
    }
    notifyListeners();
    try {
      await ApiService.toggleFavorite(
        sessionId: sessionId,
        productId: product.id,
        customerName: _customerName,
        customerPhone: _customerPhone,
      );
    } catch (_) {}
  }

  Future<void> addToCart(
    Product product, {
    String? size,
    String? color,
    int quantity = 1,
  }) async {
    final chosenSize = size ?? product.sizes.first;
    final chosenColor = color ?? product.colors.first;

    final existingIndex = _items.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.selectedSize == chosenSize &&
          item.selectedColor == chosenColor,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(
        CartItem(
          product: product,
          selectedSize: chosenSize,
          selectedColor: chosenColor,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();

    try {
      await ApiService.addToCart(
        sessionId: sessionId,
        productId: product.id,
        selectedSize: chosenSize,
        selectedColor: chosenColor,
        quantity: quantity,
        customerName: _customerName,
        customerPhone: _customerPhone,
      );
      await loadFromBackend();
    } catch (_) {}
  }

  Future<void> updateQuantity(int index, int delta) async {
    if (index < 0 || index >= _items.length) return;
    final item = _items[index];
    final newQty = item.quantity + delta;
    final dbId = item.dbId;

    if (newQty <= 0) {
      _items.removeAt(index);
    } else {
      item.quantity = newQty;
    }
    notifyListeners();

    if (dbId != null) {
      try {
        await ApiService.updateCartQuantity(dbId, newQty < 0 ? 0 : newQty);
      } catch (_) {}
    }
  }

  Future<void> removeItem(int index) async {
    if (index < 0 || index >= _items.length) return;
    final dbId = _items[index].dbId;
    _items.removeAt(index);
    notifyListeners();

    if (dbId != null) {
      try {
        await ApiService.deleteCartItem(dbId);
      } catch (_) {}
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
