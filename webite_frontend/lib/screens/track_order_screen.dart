import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_dialog.dart';
import '../widgets/gvtex_footer.dart';
import '../widgets/gvtex_header.dart';

class TrackOrderScreen extends StatefulWidget {
  final CartState cartState;

  const TrackOrderScreen({super.key, required this.cartState});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _orders = [];

  static const List<String> _stages = [
    'Pending',
    'Confirmed',
    'Processing',
    'Shipped',
    'Out for Delivery',
    'Delivered',
  ];

  static const List<String> _stageLabels = [
    'Order Placed',
    'Confirmed',
    'Processing',
    'Shipped',
    'Out for Delivery',
    'Delivered',
  ];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final phone = widget.cartState.customerPhone;
    if (phone == null || phone.isEmpty) {
      setState(() {
        _orders = [];
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await ApiService.trackOrders(phone: phone);
      if (!mounted) return;
      setState(() {
        _orders = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load your orders: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GvtexHeader(activeRoute: 'track', cartState: widget.cartState),
      body: AnimatedBuilder(
        animation: widget.cartState,
        builder: (context, _) {
          return SingleChildScrollView(
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height - 380,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: _buildBody(),
                      ),
                    ),
                  ),
                ),
                GvtexFooter(cartState: widget.cartState),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (!widget.cartState.isLoggedIn) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_shipping_outlined,
                  size: 64, color: AppTheme.primary),
              const SizedBox(height: 16),
              const Text(
                'Sign in to Track Your Orders',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Log in with your mobile number to view live delivery progress for all your gvtex orders.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await showLuxuryAuthDialog(context, widget.cartState);
                  _loadOrders();
                },
                child: const Text('Login / Register'),
              ),
            ],
          ),
        ),
      );
    }

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(64),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadOrders, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_bag_outlined,
                  size: 72, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text(
                'No Orders Yet',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "You haven't placed any orders yet. Your orders will appear here once you make a purchase.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pushNamed('/shop'),
                child: const Text('Start Shopping'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your Orders & Delivery Tracking',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppTheme.primary,
              ),
            ),
            IconButton(
              onPressed: _loadOrders,
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh, color: AppTheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, idx) => _buildOrderCard(_orders[idx]),
        ),
      ],
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> o) {
    final items = List<Map<String, dynamic>>.from(o['items'] ?? []);
    final status = (o['status'] as String?) ?? 'Pending';
    final isCancelled = status == 'Cancelled';
    final currentIdx = _stages.indexOf(status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${o['id']}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
                Chip(
                  label: Text(
                    isCancelled
                        ? 'Cancelled'
                        : (currentIdx >= 0
                            ? _stageLabels[currentIdx]
                            : status),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12),
                  ),
                  backgroundColor:
                      isCancelled ? Colors.redAccent : const Color(0xFF1D4ED8),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Payment: ${o['payment_status'] ?? 'Unpaid'} (${o['payment_method']})  •  Total: ₹${o['grand_total']}',
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary),
            ),
            Text(
              'Delivery Address: ${o['address']}, ${o['city']} - ${o['pincode']}',
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary),
            ),
            const Divider(height: 22),
            ...items.map((i) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${i['product_name']} (${i['selected_size']}, ${i['selected_color']}) × ${i['quantity']} — ₹${i['unit_price']}',
                    style: const TextStyle(fontSize: 14),
                  ),
                )),
            if (!isCancelled) ...[
              const SizedBox(height: 18),
              Row(
                children: List.generate(_stages.length, (i) {
                  final completed = i < currentIdx;
                  final isCurrent = i == currentIdx;
                  final color = completed
                      ? const Color(0xFF16A34A)
                      : (isCurrent
                          ? const Color(0xFF2563EB)
                          : Colors.grey.shade300);
                  return Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 3,
                                color: i == 0
                                    ? Colors.transparent
                                    : (i <= currentIdx
                                        ? const Color(0xFF16A34A)
                                        : Colors.grey.shade300),
                              ),
                            ),
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: color,
                              child: Icon(
                                completed
                                    ? Icons.check
                                    : (isCurrent
                                        ? Icons.local_shipping
                                        : Icons.circle),
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 3,
                                color: i == _stages.length - 1
                                    ? Colors.transparent
                                    : (i < currentIdx
                                        ? const Color(0xFF16A34A)
                                        : Colors.grey.shade300),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _stageLabels[i],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: (completed || isCurrent)
                                ? FontWeight.w700
                                : FontWeight.normal,
                            color: isCurrent
                                ? const Color(0xFF2563EB)
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
