import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../state/cart_state.dart';

Future<void> showLuxuryAuthDialog(
  BuildContext context,
  CartState cartState,
) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black.withOpacity(0.45),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, _, __) => BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Center(
        child: _LuxuryAuthModal(cartState: cartState),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.95, end: 1.0).animate(
          CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    ),
  );
}

class _LuxuryAuthModal extends StatefulWidget {
  final CartState cartState;

  const _LuxuryAuthModal({required this.cartState});

  @override
  State<_LuxuryAuthModal> createState() => _LuxuryAuthModalState();
}

class _LuxuryAuthModalState extends State<_LuxuryAuthModal> {
  static const Color _maroon = Color(0xFF641F32);
  static const Color _ivory = Color(0xFFF7F2E9);
  static const Color _gold = Color(0xFFC49A50);
  static const Color _charcoal = Color(0xFF292727);

  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _busy = false;
  String? _errorMsg;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final phone = _phoneCtrl.text.trim();
    final pass = _passCtrl.text;
    final name = _nameCtrl.text.trim();

    if (_isRegister && (name.length < 2 || name.length > 11)) {
      setState(() => _errorMsg = 'Name must be 2 to 11 letters');
      return;
    }
    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      setState(() => _errorMsg = 'Enter a valid 10-digit mobile number');
      return;
    }
    if (_isRegister) {
      final hasUpper = RegExp(r'[A-Z]').hasMatch(pass);
      final hasDigit = RegExp(r'\d').hasMatch(pass);
      final hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(pass);
      if (pass.length < 8 || !hasUpper || !hasDigit || !hasSpecial) {
        setState(() => _errorMsg =
            'Password must be 8+ chars with 1 uppercase, 1 number & 1 special char');
        return;
      }
    } else if (pass.isEmpty) {
      setState(() => _errorMsg = 'Please enter your password');
      return;
    }

    setState(() {
      _busy = true;
      _errorMsg = null;
    });

    try {
      final user = _isRegister
          ? await ApiService.registerCustomer(
              name: name,
              phone: phone,
              password: pass,
            )
          : await ApiService.loginCustomer(
              phone: phone,
              password: pass,
            );
      await widget.cartState.setLoggedInUser(
        user['name'] as String,
        user['phone'] as String,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = e.toString().replaceFirst('Exception: ', '');
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 780;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 840 : 420,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Container(
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _ivory,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _gold.withOpacity(0.5), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.22),
                blurRadius: 32,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: isDesktop
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 5, child: _buildLeftBrandPanel()),
                      Expanded(flex: 6, child: _buildRightFormPanel()),
                    ],
                  ),
                )
              : SingleChildScrollView(child: _buildRightFormPanel()),
        ),
      ),
    );
  }

  Widget _buildLeftBrandPanel() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/namaste_welcome.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, __, ___) => Container(color: _maroon),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _maroon.withOpacity(0.92),
                _maroon.withOpacity(0.25),
                Colors.transparent,
              ],
              stops: const [0.0, 0.45, 0.75],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  border: Border.all(color: _gold, width: 1.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'GVTEX',
                  style: TextStyle(
                    color: _gold,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    letterSpacing: 3,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Welcome to GVTEX',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Discover the elegance of authentic Indian textiles.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRightFormPanel() {
    return Container(
      color: _ivory,
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: _charcoal),
              tooltip: 'Close',
            ),
          ),
          Text(
            _isRegister ? 'Create an Account' : 'Welcome Back',
            style: const TextStyle(
              color: _maroon,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isRegister
                ? 'Join GVTEX for seamless shopping & order tracking.'
                : 'Sign in to continue your shopping experience.',
            style: TextStyle(
              color: _charcoal.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 22),
          if (_isRegister) ...[
            TextField(
              controller: _nameCtrl,
              maxLength: 11,
              inputFormatters: [LengthLimitingTextInputFormatter(11)],
              decoration: const InputDecoration(
                labelText: 'Full Name (max 11 letters)',
                counterText: '',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
          ],
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: const InputDecoration(
              labelText: 'Mobile Number',
              prefixText: '+91 ',
              counterText: '',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _passCtrl,
            obscureText: _obscurePassword,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ),
          if (_errorMsg != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMsg!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _busy ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _maroon,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      _isRegister ? 'Create Account' : 'Login',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: Divider(color: _gold.withOpacity(0.4))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'OR',
                  style: TextStyle(
                    color: _charcoal.withOpacity(0.6),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(child: Divider(color: _gold.withOpacity(0.4))),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => setState(() {
                _isRegister = !_isRegister;
                _errorMsg = null;
              }),
              child: Text(
                _isRegister
                    ? 'Already have an account? Sign In'
                    : 'New customer? Create an Account',
                style: const TextStyle(
                  color: _maroon,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
