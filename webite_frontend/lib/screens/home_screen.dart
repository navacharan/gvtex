import 'package:flutter/material.dart';
import '../data/mock_products.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import 'about_page.dart';
import 'cart_screen.dart';
import 'collections_page.dart';
import 'contact_page.dart';
import 'product_detail_screen.dart';
import 'shop_page.dart';
import '../widgets/auth_dialog.dart';
import '../widgets/gvtex_chat_widget.dart';
import '../widgets/gvtex_footer.dart';
import '../widgets/gvtex_header.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  final CartState cartState;

  const HomeScreen({super.key, required this.cartState});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _categoriesKey = GlobalKey();
  final GlobalKey _shopKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  List<Product> _allProducts = [];
  List<String> _categories = kCategories;
  final Set<String> _wishlistIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final products = await ApiService.fetchProducts();
      final cats = await ApiService.fetchCategories();
      await widget.cartState.loadFromBackend();
      if (!mounted) return;
      setState(() {
        _allProducts = products;
        if (cats.isNotEmpty) {
          _categories = ['All', ...cats];
        }
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _allProducts = kMockProducts;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  List<Product> get _filteredProducts {
    return _allProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          product.name.toLowerCase().contains(q) ||
          product.category.toLowerCase().contains(q) ||
          product.fabric.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CartScreen(cartState: widget.cartState),
      ),
    );
  }

  Future<void> _handleAddToCart(Product product) async {
    if (!widget.cartState.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please register or login to add items to cart'),
          duration: Duration(seconds: 2),
        ),
      );
      await _showAuthDialog();
      if (!widget.cartState.isLoggedIn) return;
    }
    await widget.cartState.addToCart(product);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 3),
        showCloseIcon: true,
        action: SnackBarAction(
          label: 'VIEW CART',
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            _openCart();
          },
        ),
      ),
    );
  }

  Future<void> _showAuthDialog() =>
      showLuxuryAuthDialog(context, widget.cartState);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 960;
    final products = _filteredProducts;

    return Scaffold(
      drawer: isDesktop ? null : _buildMobileDrawer(),
      appBar: GvtexHeader(
        activeRoute: 'home',
        cartState: widget.cartState,
        categories: _categories,
        onLoginTap: _showAuthDialog,
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // 1. Editorial Hero Section
          SliverToBoxAdapter(
            key: _heroKey,
            child: _EditorialHeroSection(
              isDesktop: isDesktop,
              onExplore: () => _scrollTo(_categoriesKey),
              onShopNow: () => _scrollTo(_shopKey),
            ),
          ),

          // 2. Product Categories Showcase
          SliverToBoxAdapter(
            key: _categoriesKey,
            child: _CategoryShowcaseSection(
              onSelectCategory: (cat) {
                setState(() => _selectedCategory = cat);
                _scrollTo(_shopKey);
              },
            ),
          ),

          // 3. Search & Filter Bar
          SliverToBoxAdapter(
            key: _shopKey,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FEATURED COLLECTIONS',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Curated Textiles for Everyday Living',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText:
                              'Search blankets, towels, lungies, dhotis, panchas...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            final selected = cat == _selectedCategory;
                            return ChoiceChip(
                              label: Text(cat),
                              selected: selected,
                              selectedColor: AppTheme.primary,
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: AppTheme.mutedBeige),
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppTheme.textPrimary,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 4. Product Grid
          if (_isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (products.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(48),
                child: Center(
                  child: Text(
                    'No products match your search.',
                    style:
                        TextStyle(fontSize: 16, color: AppTheme.textSecondary),
                  ),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final crossAxisCount = w >= 900
                            ? 3
                            : w >= 550
                                ? 2
                                : 1;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: products.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: w >= 750 ? 0.80 : 0.68,
                          ),
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final isWishlisted = widget.cartState.favoriteIds
                                .contains(product.id);
                            return _PremiumProductCard(
                              product: product,
                              isWishlisted: isWishlisted,
                              onToggleWishlist: () async {
                                if (!widget.cartState.isLoggedIn) {
                                  await _showAuthDialog();
                                  if (!widget.cartState.isLoggedIn) return;
                                }
                                await widget.cartState.toggleFavorite(product);
                              },
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ProductDetailScreen(
                                      product: product,
                                      cartState: widget.cartState,
                                    ),
                                  ),
                                );
                              },
                              onAdd: () => _handleAddToCart(product),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

          // 5. Promotional Editorial Banner
          SliverToBoxAdapter(
            child: _PromotionalBanner(
              onShopNow: () => _scrollTo(_shopKey),
            ),
          ),

          // 6. Why Choose gvtex?
          SliverToBoxAdapter(
            key: _aboutKey,
            child: const _WhyChooseSection(),
          ),

          // 7. Premium Footer
          SliverToBoxAdapter(
            key: _contactKey,
            child: GvtexFooter(cartState: widget.cartState),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppTheme.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'gvtex',
                  style: TextStyle(
                    color: AppTheme.accent,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Quality Textiles & Handlooms',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              _scrollTo(_heroKey);
            },
          ),
          ListTile(
            leading: const Icon(Icons.grid_view_outlined),
            title: const Text('Collections'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CollectionsPage(
                    categories: _categories,
                    cartState: widget.cartState,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: const Text('Shop'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ShopPage(cartState: widget.cartState),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.verified_outlined),
            title: const Text('About Us'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => AboutPage(cartState: widget.cartState)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Contact'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => ContactPage(cartState: widget.cartState)),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NavLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _EditorialHeroSection extends StatelessWidget {
  final bool isDesktop;
  final VoidCallback onExplore;
  final VoidCallback onShopNow;

  const _EditorialHeroSection({
    required this.isDesktop,
    required this.onExplore,
    required this.onShopNow,
  });

  @override
  Widget build(BuildContext context) {
    const heroImage =
        'https://images.unsplash.com/photo-1580301762395-21ce84d00bc6?auto=format&fit=crop&w=1000&q=80';

    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.accent.withOpacity(0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.accent),
          ),
          child: const Text(
            'COMPLIMENTARY DELIVERY ON ORDERS ABOVE ₹999',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Rooted in Tradition.\nWoven for Everyday Living.',
          style: TextStyle(
            color: AppTheme.primary,
            fontSize: isDesktop ? 40 : 28,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Discover thoughtfully selected textiles that bring comfort, quality and timeless Indian craftsmanship into every home.',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 15,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton(
              onPressed: onShopNow,
              child: const Text('Shop Now'),
            ),
            OutlinedButton(
              onPressed: onExplore,
              child: const Text('Explore Collection'),
            ),
          ],
        ),
      ],
    );

    final imageBlock = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: isDesktop ? 4 / 3 : 16 / 10,
        child: Image.network(
          heroImage,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppTheme.mutedBeige,
            child: const Icon(Icons.storefront,
                size: 64, color: AppTheme.primary),
          ),
        ),
      ),
    );

    return Container(
      color: AppTheme.mutedBeige.withOpacity(0.45),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 36 : 20,
        vertical: isDesktop ? 42 : 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: isDesktop
              ? Row(
                  children: [
                    Expanded(flex: 6, child: textBlock),
                    const SizedBox(width: 40),
                    Expanded(flex: 5, child: imageBlock),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    imageBlock,
                    const SizedBox(height: 20),
                    textBlock,
                  ],
                ),
        ),
      ),
    );
  }
}

class _CategoryShowcaseSection extends StatelessWidget {
  final ValueChanged<String> onSelectCategory;

  const _CategoryShowcaseSection({required this.onSelectCategory});

  static const List<Map<String, String>> _cards = [
    {
      'title': 'Blankets',
      'desc': 'Plush mink & breathable cotton warmth',
      'img':
          'https://images.unsplash.com/photo-1580301762395-21ce84d00bc6?auto=format&fit=crop&w=600&q=80',
    },
    {
      'title': 'Towels',
      'desc': '500 GSM combed cotton bath luxury',
      'img':
          'https://images.unsplash.com/photo-1616627561950-9f746e330187?auto=format&fit=crop&w=600&q=80',
    },
    {
      'title': 'Lungies',
      'desc': 'Pure handloom checks & stripes',
      'img':
          'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?auto=format&fit=crop&w=600&q=80',
    },
    {
      'title': 'Dhoti',
      'desc': 'Men’s traditional Kasavu & daily wear pancha',
      'img':
          'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?auto=format&fit=crop&w=600&q=80',
    },
    {
      'title': 'Panchas',
      'desc': 'Authentic temple-border weaves',
      'img':
          'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=600&q=80',
    },
    {
      'title': 'Kerchiefs',
      'desc': 'Crisp Egyptian cotton value packs',
      'img':
          'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?auto=format&fit=crop&w=600&q=80',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'EXPLORE BY CATEGORY',
                style: TextStyle(
                  color: AppTheme.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Text(
                      'Crafted for Every Home & Occasion',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/collections'),
                    icon: const Text(
                      'Show All Collections',
                      style: TextStyle(
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    label: const Icon(Icons.arrow_forward,
                        color: AppTheme.accent, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 900
                      ? 3
                      : constraints.maxWidth >= 550
                          ? 2
                          : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _cards.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 2.2,
                    ),
                    itemBuilder: (context, idx) {
                      final c = _cards[idx];
                      return InkWell(
                        onTap: () => onSelectCategory(c['title']!),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.mutedBeige),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(13),
                                ),
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: Image.network(
                                    c['img']!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: AppTheme.mutedBeige,
                                      child: const Icon(Icons.checkroom),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        c['title']!,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        c['desc']!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Explore Collection →',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumProductCard extends StatefulWidget {
  final Product product;
  final bool isWishlisted;
  final VoidCallback onToggleWishlist;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _PremiumProductCard({
    required this.product,
    required this.isWishlisted,
    required this.onToggleWishlist,
    required this.onTap,
    required this.onAdd,
  });

  @override
  State<_PremiumProductCard> createState() => _PremiumProductCardState();
}

class _PremiumProductCardState extends State<_PremiumProductCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered ? AppTheme.accent : AppTheme.mutedBeige,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [],
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _hovered ? 1.05 : 1.0,
                      duration: const Duration(milliseconds: 250),
                      child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                          ? Image.network(
                              p.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: AppTheme.mutedBeige.withOpacity(0.5),
                                child: Icon(p.icon,
                                    size: 48, color: p.swatchColor),
                              ),
                            )
                          : Container(
                              color: AppTheme.mutedBeige.withOpacity(0.5),
                              child: Icon(p.icon,
                                  size: 48, color: p.swatchColor),
                            ),
                    ),
                    if (p.discountPercent > 0)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${p.discountPercent}% OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white.withOpacity(0.9),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: 18,
                          icon: Icon(
                            widget.isWishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: widget.isWishlisted
                                ? Colors.redAccent
                                : AppTheme.primary,
                          ),
                          onPressed: widget.onToggleWishlist,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.category.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.accent,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                          height: 1.3,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            '₹${p.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary,
                            ),
                          ),
                          if (p.originalPrice != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              '₹${p.originalPrice!.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: widget.onAdd,
                          icon: const Icon(Icons.add_shopping_cart, size: 15),
                          label: const Text('Add to Cart'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            textStyle: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromotionalBanner extends StatelessWidget {
  final VoidCallback onShopNow;

  const _PromotionalBanner({required this.onShopNow});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 24,
            runSpacing: 16,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TRADITION WOVEN INTO EVERY THREAD',
                    style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Everyday Comfort. Exceptional Quality.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: onShopNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Explore Exclusive Collection'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhyChooseSection extends StatelessWidget {
  const _WhyChooseSection();

  static const List<Map<String, dynamic>> _features = [
    {
      'icon': Icons.verified_outlined,
      'title': 'Premium Quality Fabrics',
      'desc': '100% combed cotton, handloom weaves & plush mink.',
    },
    {
      'icon': Icons.sell_outlined,
      'title': 'Affordable Pricing',
      'desc': 'Direct-from-market Chirala wholesale & retail rates.',
    },
    {
      'icon': Icons.workspace_premium_outlined,
      'title': 'Trusted Textile Collection',
      'desc': 'Curated blankets, towels, lungies, dhotis & panchas.',
    },
    {
      'icon': Icons.local_shipping_outlined,
      'title': 'Fast & Reliable Delivery',
      'desc': 'Free delivery on orders above ₹999 across India.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            children: [
              const Text(
                'WHY CHOOSE GVTEX?',
                style: TextStyle(
                  color: AppTheme.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Our Promise of Craftsmanship',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 900
                      ? 4
                      : constraints.maxWidth >= 550
                          ? 2
                          : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _features.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 1.8,
                    ),
                    itemBuilder: (context, idx) {
                      final f = _features[idx];
                      return Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.mutedBeige),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(f['icon'] as IconData,
                                color: AppTheme.accent, size: 28),
                            const SizedBox(height: 10),
                            Text(
                              f['title'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppTheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              f['desc'] as String,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumFooter extends StatelessWidget {
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onScrollTo;

  const _PremiumFooter({
    required this.onSelectCategory,
    required this.onScrollTo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 40,
                runSpacing: 28,
                children: [
                  SizedBox(
                    width: 280,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.accent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'gvtex',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Quality Textiles & Handlooms — bringing authentic Chirala craftsmanship, comfort, and tradition to every home.',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 13, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('QUICK LINKS',
                          style: TextStyle(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              letterSpacing: 1)),
                      const SizedBox(height: 10),
                      _FooterLink(
                          label: 'Home', onTap: () => onScrollTo('home')),
                      _FooterLink(
                          label: 'Collections',
                          onTap: () => onScrollTo('collections')),
                      _FooterLink(
                          label: 'Shop', onTap: () => onScrollTo('shop')),
                      _FooterLink(
                          label: 'About Us', onTap: () => onScrollTo('about')),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CATEGORIES',
                          style: TextStyle(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              letterSpacing: 1)),
                      const SizedBox(height: 10),
                      for (final c in [
                        'Blankets',
                        'Towels',
                        'Lungies',
                        'Dhoti',
                        'Panchas',
                        'Kerchiefs'
                      ])
                        _FooterLink(
                            label: c, onTap: () => onSelectCategory(c)),
                    ],
                  ),
                  const SizedBox(
                    width: 320,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CONTACT US',
                            style: TextStyle(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                letterSpacing: 1)),
                        SizedBox(height: 10),
                        Text(
                          'Shop No 186, Near Railway Station,\nMahatma Gandhi Cloth Market, Hyerpet,\nChirala-523155, Andhra Pradesh',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 13, height: 1.5),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Phone / WhatsApp: +91 8297610921',
                          style: TextStyle(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 13),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Open Daily: 9:30 AM – 9:30 PM',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white24, height: 36),
              const Text(
                '© 2026 gvtex — Quality Textiles & Handlooms. All rights reserved.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ),
    );
  }
}
