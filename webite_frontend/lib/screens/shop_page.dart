import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_dialog.dart';
import '../widgets/gvtex_footer.dart';
import '../widgets/gvtex_header.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

class ShopPage extends StatefulWidget {
  final CartState cartState;
  final String initialCategory;

  const ShopPage({
    super.key,
    required this.cartState,
    this.initialCategory = 'All',
  });

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  late String _selectedCategory;
  String _selectedSize = 'All Sizes';
  String _pillowCoverFilter = 'All';
  String _marriageSubFilter = 'All';
  String _searchQuery = '';
  String _sortBy = 'Newest';
  final _searchCtrl = TextEditingController();
  List<Product> _products = [];
  List<String> _categories = ['All'];
  final Set<String> _wishlistIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final prods = await ApiService.fetchProducts();
      final cats = await ApiService.fetchCategories();
      if (!mounted) return;
      setState(() {
        _products = prods;
        _categories = ['All', ...cats];
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    final list = _products.where((p) {
      final catOk =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      final sizeOk = _selectedSize == 'All Sizes' ||
          p.sizes.any((s) =>
              s.toLowerCase().contains(_selectedSize.toLowerCase()));
      final pillowOk = _pillowCoverFilter == 'All' ||
          (_pillowCoverFilter == 'With Pillow Covers' &&
              (p.description.toLowerCase().contains('pillow') ||
                  p.name.toLowerCase().contains('pillow'))) ||
          (_pillowCoverFilter == 'Without Pillow Covers' &&
              !p.description.toLowerCase().contains('pillow') &&
              !p.name.toLowerCase().contains('pillow'));
      final marriageOk = _selectedCategory != 'Marriage Items' ||
          _marriageSubFilter == 'All' ||
          p.name.toLowerCase().contains(_marriageSubFilter.toLowerCase()) ||
          p.description
              .toLowerCase()
              .contains(_marriageSubFilter.toLowerCase());
      final q = _searchQuery.trim().toLowerCase();
      final qOk = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
      return catOk && sizeOk && pillowOk && marriageOk && qOk;
    }).toList();

    if (_sortBy == 'Price: Low to High') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortBy == 'Price: High to Low') {
      list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Scaffold(
      appBar: GvtexHeader(
        activeRoute: 'shop',
        cartState: widget.cartState,
        categories: _categories,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'GVTEX STORE',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Shop All Textiles & Handlooms',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: (v) =>
                                  setState(() => _searchQuery = v),
                              decoration: InputDecoration(
                                hintText: 'Search all gvtex products...',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _searchCtrl.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          DropdownButton<String>(
                            value: _sortBy,
                            items: const [
                              'Newest',
                              'Price: Low to High',
                              'Price: High to Low',
                            ]
                                .map((s) => DropdownMenuItem(
                                    value: s, child: Text(s)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _sortBy = v);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final cat = _categories[idx];
                            final selected = cat == _selectedCategory;
                            return ChoiceChip(
                              label: Text(cat),
                              selected: selected,
                              selectedColor: AppTheme.primary,
                              backgroundColor: Colors.white,
                              side: const BorderSide(
                                  color: AppTheme.mutedBeige),
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppTheme.textPrimary,
                              ),
                              onSelected: (_) => setState(() {
                                _selectedCategory = cat;
                                _selectedSize = 'All Sizes';
                                _pillowCoverFilter = 'All';
                                _marriageSubFilter = 'All';
                              }),
                            );
                          },
                        ),
                      ),
                      if (_selectedCategory == 'Marriage Items') ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Type:',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13)),
                            for (final sub in const [
                              'All',
                              'Dhoti',
                              'Velvet Shawl',
                              'Wedding Ceremony Screen (Tera Chapalu)',
                            ])
                              ChoiceChip(
                                label: Text(sub),
                                selected: _marriageSubFilter == sub,
                                selectedColor: AppTheme.accent,
                                labelStyle: TextStyle(
                                  color: _marriageSubFilter == sub
                                      ? Colors.white
                                      : AppTheme.textPrimary,
                                  fontSize: 12,
                                ),
                                onSelected: (_) =>
                                    setState(() => _marriageSubFilter = sub),
                              ),
                          ],
                        ),
                      ],
                      if (_selectedCategory == 'Towels') ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Size:',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13)),
                            for (final sz in const ['All Sizes', '30x60', '36x72'])
                              ChoiceChip(
                                label: Text(sz),
                                selected: _selectedSize == sz,
                                selectedColor: AppTheme.accent,
                                labelStyle: TextStyle(
                                  color: _selectedSize == sz
                                      ? Colors.white
                                      : AppTheme.textPrimary,
                                  fontSize: 12,
                                ),
                                onSelected: (_) =>
                                    setState(() => _selectedSize = sz),
                              ),
                          ],
                        ),
                      ],
                      if (_selectedCategory == 'Bedsheets' ||
                          _selectedCategory == 'Bed Covers') ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Size:',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13)),
                            for (final sz in (_selectedCategory == 'Bedsheets'
                                ? ['All Sizes', '6x4', '6x5', '6x6', '7x7', '9x9']
                                : ['All Sizes', '6x4', '6x5', '6x6']))
                              ChoiceChip(
                                label: Text(sz),
                                selected: _selectedSize == sz,
                                selectedColor: AppTheme.accent,
                                labelStyle: TextStyle(
                                  color: _selectedSize == sz
                                      ? Colors.white
                                      : AppTheme.textPrimary,
                                  fontSize: 12,
                                ),
                                onSelected: (_) =>
                                    setState(() => _selectedSize = sz),
                              ),
                            if (_selectedCategory == 'Bedsheets') ...[
                              const SizedBox(width: 12),
                              DropdownButton<String>(
                                value: _pillowCoverFilter,
                                items: const [
                                  'All',
                                  'With Pillow Covers',
                                  'Without Pillow Covers',
                                ]
                                    .map((e) => DropdownMenuItem(
                                        value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _pillowCoverFilter = v);
                                  }
                                },
                              ),
                            ],
                          ],
                        ),
                      ],
                      const SizedBox(height: 24),
                      if (_loading)
                        const Padding(
                          padding: EdgeInsets.all(48),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(48),
                          child: Center(child: Text('No products found.')),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final w = constraints.maxWidth;
                            final cols = w >= 1100
                                ? 4
                                : w >= 800
                                    ? 3
                                    : w >= 520
                                        ? 2
                                        : 1;
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: 0.68,
                              ),
                              itemBuilder: (context, idx) {
                                final p = items[idx];
                                final wish =
                                    widget.cartState.favoriteIds.contains(p.id);
                                return PremiumProductCard(
                                  product: p,
                                  isWishlisted: wish,
                                  onToggleWishlist: () async {
                                    if (!widget.cartState.isLoggedIn) {
                                      await showLuxuryAuthDialog(
                                          context, widget.cartState);
                                      if (!widget.cartState.isLoggedIn) return;
                                    }
                                    await widget.cartState.toggleFavorite(p);
                                  },
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailScreen(
                                          product: p,
                                          cartState: widget.cartState,
                                        ),
                                      ),
                                    );
                                  },
                                  onAdd: () async {
                                    if (!widget.cartState.isLoggedIn) {
                                      await showLuxuryAuthDialog(
                                          context, widget.cartState);
                                      if (!widget.cartState.isLoggedIn) return;
                                    }
                                    await widget.cartState.addToCart(p);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text('${p.name} added to cart'),
                                        showCloseIcon: true,
                                        action: SnackBarAction(
                                          label: 'VIEW CART',
                                          onPressed: () {
                                            ScaffoldMessenger.of(context)
                                                .hideCurrentSnackBar();
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => CartScreen(
                                                    cartState:
                                                        widget.cartState),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
            GvtexFooter(cartState: widget.cartState),
          ],
        ),
      ),
    );
  }
}
