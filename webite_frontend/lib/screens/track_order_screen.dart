import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class TrackOrderScreen extends StatefulWidget {
  const TrackOrderScreen({super.key});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  final _queryCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _orders = [];
  bool _searched = false;

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _queryCtrl.text.trim();
    if (q.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _searched = true;
    });

    try {
      final asInt = int.tryParse(q);
      final results = asInt != null && q.length < 7
          ? await ApiService.trackOrders(orderId: asInt)
          : await ApiService.trackOrders(phone: q);
      if (!mounted) return;
      setState(() {
        _orders = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not reach server: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track Your Order')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _queryCtrl,
                        onSubmitted: (_) => _search(),
                        decoration: const InputDecoration(
                          labelText: 'Enter Phone Number or Order ID',
                          prefixIcon: Icon(Icons.local_shipping_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _loading ? null : _search,
                      child: const Text('Track'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_loading)
                  const Expanded(
                      child: Center(child: CircularProgressIndicator()))
                else if (_error != null)
                  Expanded(child: Center(child: Text(_error!)))
                else if (_searched && _orders.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text('No orders found for that phone or ID.'),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.separated(
                      itemCount: _orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final o = _orders[index];
                        final items =
                            List<Map<String, dynamic>>.from(o['items'] ?? []);
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Order #${o['id']}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16),
                                    ),
                                    Chip(
                                      label: Text('${o['status']}'),
                                      backgroundColor:
                                          AppTheme.primary.withOpacity(0.1),
                                    ),
                                  ],
                                ),
                                Text(
                                    '${o['customer_name']} • ${o['city']} - ${o['pincode']}'),
                                const Divider(),
                                ...items.map((i) => Text(
                                    '• ${i['product_name']} x${i['quantity']} — ₹${i['unit_price']}')),
                                const SizedBox(height: 6),
                                Text(
                                  'Total: ₹${o['grand_total']} (${o['payment_method']})',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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
