import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import '../models/product.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_dialog.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final CartState cartState;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.cartState,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _selectedSize;
  late String _selectedColor;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.product.sizes.first;
    _selectedColor = widget.product.colors.first;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Visual Banner
                Container(
                  height: 240,
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: p.swatchColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                      ? Image.network(
                          p.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Icon(p.icon, size: 96, color: p.swatchColor),
                          ),
                        )
                      : Center(
                          child: Icon(p.icon, size: 96, color: p.swatchColor),
                        ),
                ),
                const SizedBox(height: 18),

                // Category & Title
                Text(
                  p.category.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${p.unit}  •  ${p.fabric}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),

                // Price Row
                Row(
                  children: [
                    Text(
                      '₹${p.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                      ),
                    ),
                    if (p.originalPrice != null) ...[
                      const SizedBox(width: 10),
                      Text(
                        '₹${p.originalPrice!.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.textSecondary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Save ${p.discountPercent}%',
                          style: const TextStyle(
                            color: AppTheme.success,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const Divider(height: 28),

                // Size Selector
                const Text(
                  'Select Size',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: p.sizes.map((size) {
                    final selected = size == _selectedSize;
                    return ChoiceChip(
                      label: Text(size),
                      selected: selected,
                      selectedColor: AppTheme.primary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.textPrimary,
                      ),
                      onSelected: (_) => setState(() => _selectedSize = size),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Color Selector
                const Text(
                  'Select Color / Pattern',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: p.colors.map((color) {
                    final selected = color == _selectedColor;
                    return ChoiceChip(
                      label: Text(color),
                      selected: selected,
                      selectedColor: AppTheme.primary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.textPrimary,
                      ),
                      onSelected: (_) => setState(() => _selectedColor = color),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Quantity
                Row(
                  children: [
                    const Text(
                      'Quantity:',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '$_quantity',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _quantity++),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                const Divider(height: 28),

                // Description
                const Text(
                  'Product Description',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(
                  p.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (!widget.cartState.isLoggedIn) {
                        await showLuxuryAuthDialog(context, widget.cartState);
                        if (!widget.cartState.isLoggedIn) return;
                      }
                      await widget.cartState.addToCart(
                        p,
                        size: _selectedSize,
                        color: _selectedColor,
                        quantity: _quantity,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${p.name} added to cart'),
                          showCloseIcon: true,
                          action: SnackBarAction(
                            label: 'GO TO CART',
                            onPressed: () {
                              ScaffoldMessenger.of(context)
                                  .hideCurrentSnackBar();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CartScreen(cartState: widget.cartState),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_bag),
                    label: Text(
                      'Add to Cart  •  ₹${(p.price * _quantity).toStringAsFixed(0)}',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final msg = Uri.encodeComponent(
                        'Hi gvtex, I want to enquire about ${p.name} (₹${p.price.toStringAsFixed(0)}, Size: $_selectedSize, Color: $_selectedColor).',
                      );
                      web.window.open(
                          'https://wa.me/916300868164?text=$msg', '_blank');
                    },
                    icon: const Icon(Icons.chat, color: Color(0xFF15803D)),
                    label: const Text('Enquire on WhatsApp'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
