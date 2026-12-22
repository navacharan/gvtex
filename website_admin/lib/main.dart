import 'package:flutter/material.dart';
import 'services/admin_api_service.dart';

void main() {
  runApp(const GvtexAdminApp());
}

class GvtexAdminApp extends StatelessWidget {
  const GvtexAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'gvtex Admin — E-Commerce Platform',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3A8A),
          primary: const Color(0xFF0F172A),
          secondary: const Color(0xFF2563EB),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      home: const AdminAuthGate(),
    );
  }
}

class AdminAuthGate extends StatefulWidget {
  const AdminAuthGate({super.key});

  @override
  State<AdminAuthGate> createState() => _AdminAuthGateState();
}

class _AdminAuthGateState extends State<AdminAuthGate> {
  bool _authenticated = false;

  @override
  Widget build(BuildContext context) {
    if (_authenticated) {
      return AdminDashboard(
        onLogout: () => setState(() => _authenticated = false),
      );
    }
    return AdminLoginScreen(
      onLoginSuccess: () => setState(() => _authenticated = true),
    );
  }
}

class AdminLoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const AdminLoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_userCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Please enter both username and password');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ok = await AdminApiService.login(
        _userCtrl.text.trim(),
        _passCtrl.text,
      );
      if (!mounted) return;
      if (ok) {
        widget.onLoginSuccess();
      } else {
        setState(() {
          _error = 'Invalid username or password';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Cannot reach backend ($e)';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 880;

    return Scaffold(
      body: isDesktop
          ? Stack(
              children: [
                // Right light-blue & white background
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFEEF4FF), Color(0xFFFFFFFF)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                ),
                // Left half-curved S-wave navy & royal blue background
                Positioned.fill(
                  child: CustomPaint(
                    painter: _WaveDividerPainter(),
                  ),
                ),
                Positioned.fill(
                  child: ClipPath(
                    clipper: _WaveClipper(),
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.22,
                        child: Image.network(
                          'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=900&q=80',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(flex: 5, child: _buildLeftBrandSection()),
                    Expanded(flex: 5, child: _buildRightLoginSection(transparent: true)),
                  ],
                ),
              ],
            )
          : _buildRightLoginSection(transparent: false),
    );
  }

  Widget _buildLeftBrandSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shopping_bag, color: Colors.white, size: 36),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'GVTEX',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    'Shop Smart • Live Better',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(width: 48, height: 3, color: const Color(0xFFFFA526)),
          const Spacer(),
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
              children: [
                TextSpan(
                    text: 'Welcome ', style: TextStyle(color: Colors.white)),
                TextSpan(
                    text: 'Back!',
                    style: TextStyle(color: Color(0xFFFFA526))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Access your admin panel to manage orders, track sales and grow your business.',
            style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 32),
          const _LoginFeatureRow(
            icon: Icons.analytics_outlined,
            title: 'Real-Time Analytics',
            subtitle: 'Track your business growth',
          ),
          const SizedBox(height: 16),
          const _LoginFeatureRow(
            icon: Icons.verified_user_outlined,
            title: 'Secure Access',
            subtitle: 'Your data is safe with us',
          ),
          const SizedBox(height: 16),
          const _LoginFeatureRow(
            icon: Icons.bolt,
            title: 'Powerful Management',
            subtitle: 'Control everything easily',
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildRightLoginSection({bool transparent = false}) {
    return Container(
      decoration: transparent
          ? null
          : const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFEEF4FF), Color(0xFFFFFFFF)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(34),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E3A8A).withOpacity(0.10),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_bag,
                          color: Color(0xFF1D4ED8), size: 34),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'GVTEX',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0F172A),
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            'Admin Panel',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                      width: 40, height: 3, color: const Color(0xFFF59E0B)),
                  const SizedBox(height: 20),
                  const Text(
                    'Admin Login',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Sign in to continue to your dashboard',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _userCtrl,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
                        icon: Icon(_obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: const TextStyle(color: Colors.redAccent)),
                  ],
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: _loading
                          ? const SizedBox.shrink()
                          : const Icon(Icons.login),
                      label: _loading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Login',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_user_outlined,
                          size: 15, color: Color(0xFF64748B)),
                      SizedBox(width: 6),
                      Text(
                        'Secure & Encrypted Access',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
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

class _WaveDividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF071B49), Color(0xFF124FD6), Color(0xFF087BFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.56, 0)
      ..cubicTo(
        size.width * 0.44,
        size.height * 0.30,
        size.width * 0.60,
        size.height * 0.70,
        size.width * 0.46,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.56, 0)
      ..cubicTo(
        size.width * 0.44,
        size.height * 0.30,
        size.width * 0.60,
        size.height * 0.70,
        size.width * 0.46,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _LoginFeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _LoginFeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: Colors.white.withOpacity(0.14),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}

class AdminDashboard extends StatefulWidget {
  final VoidCallback onLogout;

  const AdminDashboard({super.key, required this.onLogout});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _navIndex = 0;
  bool _sidebarCollapsed = false;
  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _carts = [];
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _favorites = [];

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future<void> _refreshAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        AdminApiService.fetchOrders(),
        AdminApiService.fetchActiveCarts(),
        AdminApiService.fetchProducts(),
        AdminApiService.fetchCategories(),
        AdminApiService.fetchFavorites(),
      ]);
      if (!mounted) return;
      setState(() {
        _orders = results[0];
        _carts = results[1];
        _products = results[2];
        _categories = results[3];
        _favorites = results[4];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Cannot reach backend at http://localhost:8000\n$e';
        _loading = false;
      });
    }
  }

  double get _totalRevenue => _orders.fold(
      0.0, (sum, o) => sum + ((o['grand_total'] as num?)?.toDouble() ?? 0.0));

  int get _pendingOrders =>
      _orders.where((o) => (o['status'] ?? '') == 'Pending').length;

  int get _completedOrders =>
      _orders.where((o) => (o['status'] ?? '') == 'Delivered').length;

  Future<void> _showAddProductDialog() async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: '1 Piece');
    final fabricCtrl = TextEditingController(text: '100% Pure Cotton');
    final imageCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final catNames = _categories.isNotEmpty
        ? _categories.map((c) => c['name'] as String).toList()
        : ['Blankets', 'Towels', 'Lungies', 'Kerchiefs'];
    String category = catNames.first;

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add New Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Product Name'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: catNames
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => category = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price (₹)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: unitCtrl,
                  decoration: const InputDecoration(labelText: 'Unit / Pack'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: fabricCtrl,
                  decoration: const InputDecoration(labelText: 'Fabric'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: imageCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Image URL (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final price = double.tryParse(priceCtrl.text.trim());
                if (nameCtrl.text.trim().isEmpty ||
                    price == null ||
                    price <= 0) {
                  return;
                }
                await AdminApiService.createProduct({
                  'name': nameCtrl.text.trim(),
                  'category': category,
                  'price': price,
                  'unit': unitCtrl.text.trim(),
                  'fabric': fabricCtrl.text.trim(),
                  'image_url': imageCtrl.text.trim().isEmpty
                      ? null
                      : imageCtrl.text.trim(),
                  'description': descCtrl.text.trim().isEmpty
                      ? 'Quality gvtex $category'
                      : descCtrl.text.trim(),
                  'sizes': ['Standard'],
                  'colors': ['Assorted'],
                });
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (created == true) _refreshAll();
  }

  Future<void> _showAddCategoryDialog() async {
    final ctrl = TextEditingController();
    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Filter / Category'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Category Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              await AdminApiService.createCategory(ctrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (added == true) _refreshAll();
  }

  static const _navItems = [
    (Icons.dashboard_outlined, 'Dashboard'),
    (Icons.receipt_long_outlined, 'Orders'),
    (Icons.local_shipping_outlined, 'Order Tracking'),
    (Icons.inventory_2_outlined, 'Products'),
    (Icons.shopping_cart_outlined, 'Live Carts'),
    (Icons.favorite_outline, 'Favorites'),
    (Icons.people_outline, 'Customers'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      drawer: isDesktop ? null : Drawer(child: _buildSidebar(isDrawer: true)),
      appBar: isDesktop
          ? null
          : AppBar(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              title: Text(_navItems[_navIndex].$2),
              actions: [
                IconButton(
                  onPressed: _refreshAll,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
      floatingActionButton: _navIndex == 3
          ? FloatingActionButton.extended(
              onPressed: _showAddProductDialog,
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            )
          : null,
      body: Row(
        children: [
          if (isDesktop) _buildSidebar(isDrawer: false),
          Expanded(
            child: Column(
              children: [
                if (isDesktop) _buildTopBar(),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_error!, textAlign: TextAlign.center),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: _refreshAll,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          : IndexedStack(
                              index: _navIndex,
                              children: [
                                _buildDashboardTab(),
                                _buildOrdersTab(),
                                _buildTrackingTab(),
                                _buildProductsTab(),
                                _buildCartsTab(),
                                _buildFavoritesTab(),
                                _buildCustomersTab(),
                              ],
                            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          Text(
            _navItems[_navIndex].$2,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: _refreshAll,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Refresh Data'),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar({required bool isDrawer}) {
    final collapsed = !isDrawer && _sidebarCollapsed;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: collapsed ? 76 : 240,
      color: const Color(0xFF0F172A),
      child: Column(
        children: [
          Container(
            height: 64,
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 8 : 16),
            child: Row(
              mainAxisAlignment: collapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                const Icon(Icons.storefront, color: Color(0xFF60A5FA)),
                if (!collapsed) ...[
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'GVTEX ADMIN',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
                if (!isDrawer)
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () =>
                        setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                    icon: Icon(
                      collapsed ? Icons.chevron_right : Icons.chevron_left,
                      color: Colors.white70,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: _navItems.length,
              itemBuilder: (context, idx) {
                final item = _navItems[idx];
                final active = _navIndex == idx;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  child: InkWell(
                    onTap: () {
                      setState(() => _navIndex = idx);
                      if (isDrawer) Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFF2563EB)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(item.$1,
                              color: active ? Colors.white : Colors.white70,
                              size: 20),
                          if (!collapsed) ...[
                            const SizedBox(width: 12),
                            Text(
                              item.$2,
                              style: TextStyle(
                                color: active ? Colors.white : Colors.white70,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: collapsed
                ? null
                : const Text('Logout',
                    style: TextStyle(color: Colors.redAccent)),
            onTap: widget.onLogout,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    final kpis = [
      (
        'Total Revenue',
        '₹${_totalRevenue.toStringAsFixed(0)}',
        Icons.currency_rupee,
        [const Color(0xFF059669), const Color(0xFF10B981)],
      ),
      (
        'Total Orders',
        '${_orders.length}',
        Icons.shopping_bag_outlined,
        [const Color(0xFF1D4ED8), const Color(0xFF3B82F6)],
      ),
      (
        'Pending Orders',
        '$_pendingOrders',
        Icons.pending_actions,
        [const Color(0xFFD97706), const Color(0xFFF59E0B)],
      ),
      (
        'Completed Orders',
        '$_completedOrders',
        Icons.check_circle_outline,
        [const Color(0xFF15803D), const Color(0xFF22C55E)],
      ),
      (
        'Total Products',
        '${_products.length}',
        Icons.inventory_2_outlined,
        [const Color(0xFF6D28D9), const Color(0xFF8B5CF6)],
      ),
      (
        'Live Carts',
        '${_carts.length}',
        Icons.shopping_cart_outlined,
        [const Color(0xFF0891B2), const Color(0xFF06B6D4)],
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 1000
                  ? 3
                  : constraints.maxWidth >= 600
                      ? 2
                      : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kpis.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 2.3,
                ),
                itemBuilder: (context, idx) {
                  final k = kpis[idx];
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: k.$4),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: k.$4.first.withOpacity(0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                k.$1,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                k.$2,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(k.$3, color: Colors.white54, size: 38),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 28),
          const Text(
            'Recent Orders',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: _orders.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No orders yet.')),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Order')),
                        DataColumn(label: Text('Customer')),
                        DataColumn(label: Text('Payment')),
                        DataColumn(label: Text('Total')),
                        DataColumn(label: Text('Status')),
                      ],
                      rows: _orders.take(6).map((o) {
                        return DataRow(cells: [
                          DataCell(Text('#${o['id']}')),
                          DataCell(Text('${o['customer_name']}')),
                          DataCell(Text('${o['payment_status'] ?? 'Unpaid'}')),
                          DataCell(Text('₹${o['grand_total']}')),
                          DataCell(Text('${o['status']}')),
                        ]);
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    if (_orders.isEmpty) {
      return const Center(child: Text('No orders placed yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final o = _orders[index];
        final items = List<Map<String, dynamic>>.from(o['items'] ?? []);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Order #${o['id']}  •  ${o['customer_name']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    DropdownButton<String>(
                      value: const [
                        'Pending',
                        'Confirmed',
                        'Processing',
                        'Shipped',
                        'Out for Delivery',
                        'Delivered',
                        'Cancelled',
                      ].contains(o['status'])
                          ? o['status'] as String
                          : 'Pending',
                      items: const [
                        'Pending',
                        'Confirmed',
                        'Processing',
                        'Shipped',
                        'Out for Delivery',
                        'Delivered',
                        'Cancelled',
                      ]
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (newStatus) async {
                        if (newStatus == null) return;
                        await AdminApiService.updateOrderStatus(
                            o['id'] as int, newStatus);
                        _refreshAll();
                      },
                    ),
                  ],
                ),
                Text(
                    'Phone: ${o['customer_phone']}  •  ${o['payment_method']}  •  ${o['payment_status'] ?? 'Unpaid'}${o['payment_id'] != null ? ' (${o['payment_id']})' : ''}'),
                Text('Address: ${o['address']}, ${o['city']} - ${o['pincode']}'),
                const Divider(),
                ...items.map((i) => Text(
                    '• ${i['product_name']} (${i['selected_size']}, ${i['selected_color']}) x${i['quantity']} — ₹${i['unit_price']}')),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total: ₹${o['grand_total']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _navIndex = 2),
                      icon: const Icon(Icons.local_shipping_outlined, size: 17),
                      label: const Text('View Order Tracking →'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrackingTab() {
    if (_orders.isEmpty) {
      return const Center(child: Text('No orders to track.'));
    }
    const steps = [
      'Pending',
      'Confirmed',
      'Processing',
      'Shipped',
      'Out for Delivery',
      'Delivered',
    ];
    const allStatuses = [
      'Pending',
      'Confirmed',
      'Processing',
      'Shipped',
      'Out for Delivery',
      'Delivered',
      'Cancelled',
    ];
    Color statusColor(String s) {
      switch (s) {
        case 'Pending':
          return Colors.orange;
        case 'Confirmed':
          return Colors.blue;
        case 'Processing':
          return Colors.indigo;
        case 'Shipped':
          return Colors.purple;
        case 'Out for Delivery':
          return Colors.cyan;
        case 'Delivered':
          return Colors.green;
        case 'Cancelled':
          return Colors.red;
        default:
          return Colors.grey;
      }
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, idx) {
        final o = _orders[idx];
        final status = (o['status'] as String?) ?? 'Pending';
        final current = steps.indexOf(status);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Order #${o['id']} — ${o['customer_name']} (${o['customer_phone']})',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor(status).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: statusColor(status),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        DropdownButton<String>(
                          value: allStatuses.contains(status)
                              ? status
                              : 'Pending',
                          items: allStatuses
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (newStatus) async {
                            if (newStatus == null) return;
                            await AdminApiService.updateOrderStatus(
                                o['id'] as int, newStatus);
                            _refreshAll();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  'Address: ${o['address']}, ${o['city']} - ${o['pincode']}  •  Payment: ${o['payment_status'] ?? 'Unpaid'}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                if (status != 'Cancelled') ...[
                  const SizedBox(height: 16),
                  Row(
                    children: List.generate(steps.length, (i) {
                      final done = i <= current;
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
                                        : (done
                                            ? const Color(0xFF16A34A)
                                            : Colors.grey.shade300),
                                  ),
                                ),
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: done
                                      ? const Color(0xFF16A34A)
                                      : Colors.grey.shade300,
                                  child: Icon(
                                    done ? Icons.check : Icons.circle,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 3,
                                    color: i == steps.length - 1
                                        ? Colors.transparent
                                        : (i < current
                                            ? const Color(0xFF16A34A)
                                            : Colors.grey.shade300),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              steps[i],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight:
                                    done ? FontWeight.w700 : FontWeight.normal,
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
      },
    );
  }

  Widget _buildCartsTab() {
    if (_carts.isEmpty) {
      return const Center(child: Text('No active customer carts right now.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _carts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final c = _carts[index];
        final p = c['product'] as Map<String, dynamic>?;
        return Card(
          child: ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: Text(p?['name'] ?? c['product_id']),
            subtitle: Text(
              'Customer: ${c['customer_name'] ?? 'Guest'} (${c['customer_phone'] ?? 'No phone'})\n'
              'Address: ${c['customer_address'] ?? 'Not entered yet'}\n'
              'Size: ${c['selected_size']}  •  Color: ${c['selected_color']}',
            ),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Qty: ${c['quantity']}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent),
                  onPressed: () async {
                    await AdminApiService.deleteCartItem(c['id'] as int);
                    _refreshAll();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFavoritesTab() {
    if (_favorites.isEmpty) {
      return const Center(child: Text('No customer favorites yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _favorites.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final f = _favorites[index];
        final p = f['product'] as Map<String, dynamic>?;
        return Card(
          child: ListTile(
            leading: const Icon(Icons.favorite, color: Colors.redAccent),
            title: Text(p?['name'] ?? f['product_id']),
            subtitle: Text(
              'Customer: ${f['customer_name'] ?? 'Guest'} (${f['customer_phone'] ?? f['session_id']})',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () async {
                await AdminApiService.deleteFavorite(f['id'] as int);
                _refreshAll();
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCustomersTab() {
    final seen = <String, Map<String, String>>{};
    for (final o in _orders) {
      final phone = '${o['customer_phone'] ?? ''}';
      if (phone.isNotEmpty) {
        seen[phone] = {
          'name': '${o['customer_name'] ?? ''}',
          'phone': phone,
          'city': '${o['city'] ?? ''}',
        };
      }
    }
    final list = seen.values.toList();
    if (list.isEmpty) {
      return const Center(child: Text('No customer orders yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final c = list[idx];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            title: Text(c['name']!),
            subtitle: Text('Phone: ${c['phone']}  •  City: ${c['city']}'),
          ),
        );
      },
    );
  }

  Widget _buildProductsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Row(
            children: [
              const Text(
                'Filters: ',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories
                        .map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InputChip(
                              label: Text(c['name'] as String),
                              onDeleted: () async {
                                await AdminApiService.deleteCategory(
                                    c['id'] as int);
                                _refreshAll();
                              },
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              IconButton(
                onPressed: _showAddCategoryDialog,
                tooltip: 'Add Filter',
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: _products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final p = _products[index];
              return Card(
                child: ListTile(
                  title: Text('${p['name']} (${p['category']})'),
                  subtitle: Text(
                      '₹${p['price']}  •  ${p['unit']}  •  ${p['fabric']}\n${p['description'] ?? ''}'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    onPressed: () async {
                      await AdminApiService.deleteProduct(p['id'] as String);
                      _refreshAll();
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
