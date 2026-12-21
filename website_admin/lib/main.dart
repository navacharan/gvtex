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
      title: 'gvtex Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B2A4A),
          primary: const Color(0xFF1B2A4A),
          secondary: const Color(0xFFD97706),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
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
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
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
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline,
                      size: 48, color: Color(0xFF1B2A4A)),
                  const SizedBox(height: 12),
                  const Text(
                    'gvtex Admin Login',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _userCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    obscureText: true,
                    onSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.key_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!,
                        style: const TextStyle(color: Colors.redAccent)),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Unlock Admin'),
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

class AdminDashboard extends StatefulWidget {
  final VoidCallback onLogout;

  const AdminDashboard({super.key, required this.onLogout});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _tabIndex = 0;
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

  Future<void> _showAddProductDialog() async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: '1 Piece');
    final fabricCtrl = TextEditingController(text: '100% Pure Cotton');
    final imageCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final catNames = _categories.isNotEmpty
        ? _categories.map((c) => c['name'] as String).toList()
        : ['Blankets', 'Towels', 'Lungies', 'Dhoti', 'Panchas', 'Kerchiefs'];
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
                if (nameCtrl.text.trim().isEmpty || price == null || price <= 0) {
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

    if (created == true) {
      _refreshAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B2A4A),
        foregroundColor: Colors.white,
        title: const Text('gvtex Admin Panel'),
        actions: [
          IconButton(
            onPressed: _refreshAll,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: widget.onLogout,
            tooltip: 'Lock / Logout',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: _tabIndex == 2
          ? FloatingActionButton.extended(
              onPressed: _showAddProductDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.local_shipping_outlined),
            label: 'Orders (${_orders.length})',
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_cart_outlined),
            label: 'Live Carts (${_carts.length})',
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            label: 'Products (${_products.length})',
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            label: 'Favorites (${_favorites.length})',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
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
                  ),
                )
              : IndexedStack(
                  index: _tabIndex,
                  children: [
                    _buildOrdersTab(),
                    _buildCartsTab(),
                    _buildProductsTab(),
                    _buildFavoritesTab(),
                  ],
                ),
    );
  }

  Widget _buildOrdersTab() {
    if (_orders.isEmpty) {
      return const Center(child: Text('No orders placed yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final o = _orders[index];
        final items = List<Map<String, dynamic>>.from(o['items'] ?? []);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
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
                      value: o['status'] as String,
                      items: const [
                        'Pending',
                        'Confirmed',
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
                if (o['latitude'] != null && o['longitude'] != null)
                  Text(
                    'Map Pin: ${o['latitude']}, ${o['longitude']}',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.blueGrey),
                  ),
                const Divider(),
                ...items.map((i) => Text(
                    '• ${i['product_name']} (${i['selected_size']}, ${i['selected_color']}) x${i['quantity']} — ₹${i['unit_price']}')),
                const SizedBox(height: 6),
                Text(
                  'Total: ₹${o['grand_total']}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15),
                ),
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
      padding: const EdgeInsets.all(16),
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

  Widget _buildFavoritesTab() {
    if (_favorites.isEmpty) {
      return const Center(child: Text('No customer favorites yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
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

  Widget _buildProductsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
            padding: const EdgeInsets.all(16),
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
