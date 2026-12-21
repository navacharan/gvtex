import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final double? originalPrice;
  final String unit;
  final String fabric;
  final String description;
  final List<String> sizes;
  final List<String> colors;
  final String? badge;
  final Color swatchColor;
  final IconData icon;
  final String? imageUrl;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.originalPrice,
    required this.unit,
    required this.fabric,
    required this.description,
    required this.sizes,
    required this.colors,
    this.badge,
    required this.swatchColor,
    required this.icon,
    this.imageUrl,
    this.inStock = true,
  });

  int get discountPercent {
    if (originalPrice == null || originalPrice! <= price) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      originalPrice: json['original_price'] != null
          ? (json['original_price'] as num).toDouble()
          : null,
      unit: json['unit'] as String,
      fabric: json['fabric'] as String,
      description: json['description'] as String,
      sizes: List<String>.from(json['sizes'] ?? ['Free Size']),
      colors: List<String>.from(json['colors'] ?? ['Standard']),
      badge: json['badge'] as String?,
      swatchColor: _parseColor(json['swatch_color'] as String?),
      icon: _parseIcon(json['icon_name'] as String?),
      imageUrl: json['image_url'] as String?,
      inStock: json['in_stock'] as bool? ?? true,
    );
  }

  static Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return const Color(0xFF1B2A4A);
    final cleaned = hex.replaceFirst('#', '');
    final value = int.tryParse('FF$cleaned', radix: 16);
    return value != null ? Color(value) : const Color(0xFF1B2A4A);
  }

  static IconData _parseIcon(String? name) {
    switch (name) {
      case 'bed':
        return Icons.bed_rounded;
      case 'layers':
        return Icons.layers_rounded;
      case 'dry_cleaning':
        return Icons.dry_cleaning_rounded;
      case 'clean_hands':
        return Icons.clean_hands_rounded;
      case 'auto_awesome':
        return Icons.auto_awesome_rounded;
      case 'accessibility_new':
        return Icons.accessibility_new_rounded;
      case 'style':
        return Icons.style_rounded;
      case 'grid_view':
        return Icons.grid_view_rounded;
      default:
        return Icons.checkroom_rounded;
    }
  }
}

class CartItem {
  final int? dbId;
  final Product product;
  final String selectedSize;
  final String selectedColor;
  int quantity;

  CartItem({
    this.dbId,
    required this.product,
    required this.selectedSize,
    required this.selectedColor,
    this.quantity = 1,
  });

  double get total => product.price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      dbId: json['id'] as int?,
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      selectedSize: json['selected_size'] as String,
      selectedColor: json['selected_color'] as String,
      quantity: json['quantity'] as int,
    );
  }
}
