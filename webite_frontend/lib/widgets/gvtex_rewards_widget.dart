import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../state/cart_state.dart';
import 'auth_dialog.dart';

class GvtexRewardsButton extends StatelessWidget {
  final CartState cartState;
  final GlobalKey<NavigatorState> navigatorKey;

  const GvtexRewardsButton({
    super.key,
    required this.cartState,
    required this.navigatorKey,
  });

  static const Color _burgundy = Color(0xFF78152F);
  static const Color _gold = Color(0xFFC58B35);

  void _openDrawer(BuildContext context) {
    final navContext = navigatorKey.currentContext ?? context;
    showGeneralDialog(
      context: navContext,
      barrierDismissible: true,
      barrierLabel: 'Close Rewards',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, _, __) => Align(
        alignment: Alignment.centerRight,
        child: _RewardsDrawer(cartState: cartState),
      ),
      transitionBuilder: (ctx, anim, _, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _burgundy,
      shape: const CircleBorder(
        side: BorderSide(color: _gold, width: 1.5),
      ),
      elevation: 6,
      child: InkWell(
        onTap: () => _openDrawer(context),
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 54,
          height: 54,
          child: Icon(Icons.card_giftcard, color: _gold, size: 26),
        ),
      ),
    );
  }
}

class _RewardsDrawer extends StatefulWidget {
  final CartState cartState;

  const _RewardsDrawer({required this.cartState});

  @override
  State<_RewardsDrawer> createState() => _RewardsDrawerState();
}

class _RewardsDrawerState extends State<_RewardsDrawer> {
  static const Color _burgundy = Color(0xFF78152F);
  static const Color _gold = Color(0xFFC58B35);
  static const Color _cream = Color(0xFFFAF8F3);

  bool _loading = false;
  int _points = 0;
  String _referralCode = '';
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final phone = widget.cartState.customerPhone;
    if (phone == null || phone.isEmpty) return;
    setState(() => _loading = true);
    try {
      final data = await ApiService.fetchRewards(phone);
      if (!mounted) return;
      setState(() {
        _points = data['points'] as int? ?? 0;
        _referralCode = data['referral_code'] as String? ?? '';
        _history = List<Map<String, dynamic>>.from(data['history'] ?? []);
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _redeem(int cost, String title) async {
    final phone = widget.cartState.customerPhone;
    if (phone == null) return;
    try {
      final res = await ApiService.redeemReward(
        phone: phone,
        pointsCost: cost,
        couponTitle: title,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coupon unlocked: ${res['coupon_code']}'),
          showCloseIcon: true,
        ),
      );
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final drawerWidth = width > 420 ? 390.0 : width * 0.92;

    return Material(
      color: _cream,
      child: SizedBox(
        width: drawerWidth,
        height: double.infinity,
        child: Column(
          children: [
            // Burgundy Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 12, 20),
              color: _burgundy,
              child: Row(
                children: [
                  const Icon(Icons.card_giftcard, color: _gold, size: 28),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GVTex Rewards',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Loyalty & Member Benefits',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: AnimatedBuilder(
                animation: widget.cartState,
                builder: (context, _) {
                  if (!widget.cartState.isLoggedIn) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _card(
                            child: Column(
                              children: [
                                const Icon(Icons.workspace_premium,
                                    color: _gold, size: 48),
                                const SizedBox(height: 12),
                                const Text(
                                  'Welcome to GVTex Rewards',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: _burgundy,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Become a member and enjoy exclusive shopping benefits.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 13, color: Colors.black54),
                                ),
                                const SizedBox(height: 18),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      await showLuxuryAuthDialog(
                                          context, widget.cartState);
                                      _load();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _burgundy,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Join Now / Sign In'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          _card(
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Ways to Earn',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: _burgundy)),
                                SizedBox(height: 6),
                                Text('• Earn 1 Reward Point per ₹100 spent'),
                                Text('• Refer friends & earn bonus points'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (_loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _card(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('My Reward Points',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.black54)),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$_points pts',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: _burgundy,
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(Icons.stars_rounded,
                                  color: _gold, size: 42),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Ways to Redeem',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: _burgundy)),
                              const SizedBox(height: 10),
                              _redeemRow(100, '₹50 Off Coupon'),
                              const Divider(),
                              _redeemRow(200, '₹120 Off Coupon'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Refer & Earn',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: _burgundy)),
                              const SizedBox(height: 6),
                              Text('Your Referral Code: $_referralCode',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Rewards History',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: _burgundy)),
                              const SizedBox(height: 8),
                              if (_history.isEmpty)
                                const Text('No reward activity yet.',
                                    style: TextStyle(color: Colors.black54))
                              else
                                ..._history.map((h) => Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${h['reason']}${h['coupon_code'] != null ? ' (${h['coupon_code']})' : ''}',
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                          ),
                                          Text(
                                            '${(h['points_delta'] as int) > 0 ? '+' : ''}${h['points_delta']} pts',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: (h['points_delta'] as int) >
                                                      0
                                                  ? Colors.green
                                                  : _burgundy,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _redeemRow(int cost, String title) {
    final canRedeem = _points >= cost;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('$cost points',
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
        ElevatedButton(
          onPressed: canRedeem ? () => _redeem(cost, title) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _burgundy,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          ),
          child: const Text('Redeem', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
