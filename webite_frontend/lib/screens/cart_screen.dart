import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gvtex_footer.dart';
import '../widgets/gvtex_header.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final CartState cartState;

  const CartScreen({super.key, required this.cartState});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Product> _recommended = [];

  @override
  void initState() {
    super.initState();
    _loadRecommended();
  }

  Future<void> _loadRecommended() async {
    try {
      final all = await ApiService.fetchProducts();
      if (!mounted) return;
      setState(() => _recommended = all.take(6).toList());
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final cartState = widget.cartState;
    final isDesktop = MediaQuery.of(context).size.width >= 850;

    return Scaffold(
      appBar: GvtexHeader(activeRoute: 'cart', cartState: cartState),
      body: AnimatedBuilder(
        animation: cartState,
        builder: (context, _) {
          if (cartState.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 72, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    'Your shopping bag is empty',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Add blankets, towels, lungies, bedsheets or kerchiefs to begin.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Continue Shopping'),
                  ),
                ],
              ),
            );
          }

          final itemsList = ListView.separated(
            shrinkWrap: isDesktop,
            physics: isDesktop ? const NeverScrollableScrollPhysics() : null,
            padding: const EdgeInsets.all(16),
            itemCount: cartState.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = cartState.items[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 72,
                          height: 72,
                          child: item.product.imageUrl != null &&
                                  item.product.imageUrl!.isNotEmpty
                              ? Image.network(
                                  item.product.imageUrl!,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: item.product.swatchColor
                                      .withOpacity(0.12),
                                  child: Icon(
                                    item.product.icon,
                                    color: item.product.swatchColor,
                                    size: 32,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Size: ${item.selectedSize}  •  ${item.selectedColor}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.product.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '₹${item.total.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () =>
                                cartState.updateQuantity(index, -1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '${item.quantity}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          IconButton(
                            onPressed: () => cartState.updateQuantity(index, 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          IconButton(
                            onPressed: () => cartState.removeItem(index),
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );

          final summaryCard = Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.mutedBeige),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 14),
                _SummaryRow(
                  label: 'Subtotal (${cartState.totalItems} items)',
                  value: '₹${cartState.subtotal.toStringAsFixed(0)}',
                ),
                const SizedBox(height: 8),
                _SummaryRow(
                  label: 'Delivery Fee',
                  value: cartState.deliveryFee == 0
                      ? 'FREE'
                      : '₹${cartState.deliveryFee.toStringAsFixed(0)}',
                  valueColor:
                      cartState.deliveryFee == 0 ? AppTheme.success : null,
                ),
                const Divider(height: 24),
                _SummaryRow(
                  label: 'Total',
                  value: '₹${cartState.grandTotal.toStringAsFixed(0)}',
                  isBold: true,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CheckoutScreen(cartState: cartState),
                        ),
                      );
                    },
                    child: const Text('Proceed to Checkout'),
                  ),
                ),
              ],
            ),
          );

          if (isDesktop) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height - 380,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 28, horizontal: 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1150),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 7, child: itemsList),
                              const SizedBox(width: 32),
                              Expanded(flex: 4, child: summaryCard),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  GvtexFooter(cartState: cartState),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(child: itemsList),
              summaryCard,
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ??
                (isBold ? AppTheme.primary : AppTheme.textPrimary),
          ),
        ),
      ],
    );
  }
}
