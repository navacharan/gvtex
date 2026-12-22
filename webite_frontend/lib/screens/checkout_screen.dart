import 'dart:async';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';

@JS('openGvtexRazorpay')
external void _openGvtexRazorpay(
  String keyId,
  String orderId,
  int amount,
  String name,
  String phone,
  JSFunction onSuccess,
  JSFunction onError,
);

class CheckoutScreen extends StatefulWidget {
  final CartState cartState;

  const CheckoutScreen({super.key, required this.cartState});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  String _paymentMethod = 'Cash on Delivery';

  @override
  void initState() {
    super.initState();
    if (widget.cartState.customerName != null) {
      _nameCtrl.text = widget.cartState.customerName!;
    }
    if (widget.cartState.customerPhone != null) {
      _phoneCtrl.text = widget.cartState.customerPhone!;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  bool _submitting = false;

  ({double fee, String days}) _deliveryInfo() {
    final p = _pincodeCtrl.text.trim();
    final sub = widget.cartState.subtotal;
    if (p.startsWith('51') || p.startsWith('52') || p.startsWith('53')) {
      return (fee: sub >= 999 ? 0.0 : 40.0, days: '2–3 business days');
    }
    if (p.startsWith('50') ||
        p.startsWith('56') ||
        p.startsWith('60') ||
        p.startsWith('61') ||
        p.startsWith('62') ||
        p.startsWith('63') ||
        p.startsWith('64')) {
      return (fee: sub >= 999 ? 0.0 : 60.0, days: '4–5 business days');
    }
    return (fee: sub >= 999 ? 0.0 : 90.0, days: '6–7 business days');
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);

    final info = _deliveryInfo();
    final payable = widget.cartState.subtotal + info.fee;
    final total = payable.toStringAsFixed(0);
    final customerName = _nameCtrl.text.trim();
    int? orderId;
    String paymentStatus = 'Unpaid';
    String? paymentId;

    if (_paymentMethod == 'Razorpay (UPI / Cards / NetBanking)') {
      try {
        final rzpOrder = await ApiService.createPaymentOrder(payable);
        final completer = Completer<Map<String, String>>();
        _openGvtexRazorpay(
          rzpOrder['key_id'] as String,
          rzpOrder['order_id'] as String,
          rzpOrder['amount'] as int,
          customerName,
          _phoneCtrl.text.trim(),
          ((String oId, String pId, String sig) {
            if (!completer.isCompleted) {
              completer.complete({
                'orderId': oId,
                'paymentId': pId,
                'signature': sig,
              });
            }
          }).toJS,
          ((String err) {
            if (!completer.isCompleted) completer.completeError(err);
          }).toJS,
        );
        final res = await completer.future;
        await ApiService.verifyPayment(
          orderId: res['orderId']!,
          paymentId: res['paymentId']!,
          signature: res['signature']!,
        );
        paymentId = res['paymentId'];
        paymentStatus = 'Paid';
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Payment cancelled/failed: $e')),
          );
          setState(() => _submitting = false);
        }
        return;
      }
    }

    try {
      final order = await ApiService.placeOrder(
        sessionId: widget.cartState.sessionId,
        customerName: customerName,
        customerPhone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        pincode: _pincodeCtrl.text.trim(),
        paymentMethod: _paymentMethod,
        paymentStatus: paymentStatus,
        paymentId: paymentId,
        items: widget.cartState.items,
      );
      orderId = order['id'] as int?;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not reach server: $e')),
        );
      }
      setState(() => _submitting = false);
      return;
    }

    if (!mounted) return;
    setState(() => _submitting = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppTheme.success, size: 52),
        title: Text(orderId != null
            ? 'Order #$orderId Placed!'
            : 'Order Placed Successfully!'),
        content: Text(
          'Thank you, $customerName!\n\n'
          'Your gvtex order of ₹$total ($_paymentMethod) has been saved. '
          'Our team will confirm delivery shortly.',
          textAlign: TextAlign.center,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              widget.cartState.clearCart();
              Navigator.of(ctx).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Back to Shop'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery & Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Customer & Delivery Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter your name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => v == null || v.trim().length < 10
                        ? 'Enter a valid 10-digit phone number'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Delivery Address (House No, Street, Landmark)',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter delivery address'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityCtrl,
                          decoration: const InputDecoration(
                            labelText: 'City / Town',
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Enter city'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _pincodeCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Pincode',
                          ),
                          validator: (v) => v == null || v.trim().length < 6
                              ? 'Enter valid pincode'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Payment Method',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  RadioListTile<String>(
                    value: 'Razorpay (UPI / Cards / NetBanking)',
                    groupValue: _paymentMethod,
                    title: const Text('Razorpay (UPI / Cards / NetBanking)'),
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                  RadioListTile<String>(
                    value: 'Cash on Delivery',
                    groupValue: _paymentMethod,
                    title: const Text('Cash on Delivery (COD)'),
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                  RadioListTile<String>(
                    value: 'UPI / QR on Delivery',
                    groupValue: _paymentMethod,
                    title: const Text('UPI / QR Payment'),
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                  const Divider(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Estimated Delivery',
                          style: TextStyle(fontSize: 14)),
                      Text(
                        _deliveryInfo().days,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.accent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Delivery Fee',
                          style: TextStyle(fontSize: 14)),
                      Text(
                        _deliveryInfo().fee == 0
                            ? 'FREE'
                            : '₹${_deliveryInfo().fee.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _deliveryInfo().fee == 0
                              ? AppTheme.success
                              : AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Payable Amount',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '₹${(widget.cartState.subtotal + _deliveryInfo().fee).toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _placeOrder,
                      child: const Text('Confirm & Place Order'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
