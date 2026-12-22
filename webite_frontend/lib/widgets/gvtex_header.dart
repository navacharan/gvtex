import 'package:flutter/material.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../screens/cart_screen.dart';
import '../screens/favorites_page.dart';
import '../screens/shop_page.dart';
import '../screens/track_order_screen.dart';
import 'auth_dialog.dart';

class GvtexHeader extends StatelessWidget implements PreferredSizeWidget {
  final String activeRoute;
  final CartState cartState;
  final List<String> categories;
  final VoidCallback? onLoginTap;

  const GvtexHeader({
    super.key,
    required this.activeRoute,
    required this.cartState,
    this.categories = const [
      'All',
      'Blankets',
      'Towels',
      'Lungies',
      'Dhoti',
      'Panchas',
      'Kerchiefs',
    ],
    this.onLoginTap,
  });

  static const Color _maroon = Color(0xFF6B1D2F);
  static const Color _gold = Color(0xFFC58B35);
  static const Color _ivory = Color(0xFFFAF8F3);
  static const Color _charcoal = Color(0xFF252525);

  @override
  Size get preferredSize => const Size.fromHeight(98);

  void _navigate(BuildContext context, String route) {
    if (route == activeRoute) return;
    if (route == 'home') {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false);
      return;
    }
    switch (route) {
      case 'collections':
        Navigator.of(context).pushNamed('/collections');
        break;
      case 'shop':
        Navigator.of(context).pushNamed('/shop');
        break;
      case 'about':
        Navigator.of(context).pushNamed('/about');
        break;
      case 'contact':
        Navigator.of(context).pushNamed('/contact');
        break;
    }
  }

  void _openSearchDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Search gvtex'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          onSubmitted: (_) {
            Navigator.pop(ctx);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ShopPage(cartState: cartState),
              ),
            );
          },
          decoration: const InputDecoration(
            hintText: 'Blankets, towels, lungies, dhotis...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ShopPage(cartState: cartState),
                ),
              );
            },
            child: const Text('Search Shop'),
          ),
        ],
      ),
    );
  }

  void _openMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _ivory,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            for (final item in const [
              ('home', 'Home', Icons.home_outlined),
              ('collections', 'Collections', Icons.grid_view_outlined),
              ('shop', 'Shop', Icons.storefront_outlined),
              ('about', 'About Us', Icons.verified_outlined),
              ('contact', 'Contact', Icons.phone_outlined),
            ])
              ListTile(
                leading: Icon(item.$3, color: _maroon),
                title: Text(
                  item.$2,
                  style: TextStyle(
                    fontWeight: activeRoute == item.$1
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: activeRoute == item.$1 ? _maroon : _charcoal,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _navigate(context, item.$1);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1000;

    return Material(
      color: _ivory,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Slim Announcement Strip
          Container(
            height: 26,
            width: double.infinity,
            color: _maroon,
            alignment: Alignment.center,
            child: const Text(
              'FREE DELIVERY ON ORDERS ABOVE ₹999',
              style: TextStyle(
                color: _ivory,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
              ),
            ),
          ),

          // Main Luxury Navigation Bar
          Container(
            height: 72,
            decoration: BoxDecoration(
              color: _ivory,
              border: Border(
                bottom: BorderSide(color: _gold.withOpacity(0.35), width: 1),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 36 : 16),
            child: Row(
              children: [
                // Brand Logo & Tagline
                InkWell(
                  onTap: () => _navigate(context, 'home'),
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _maroon,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _gold, width: 1.5),
                            ),
                            child: const Text(
                              'G',
                              style: TextStyle(
                                color: _gold,
                                fontWeight: FontWeight.w900,
                                fontSize: 19,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'GVTEX',
                                style: TextStyle(
                                  color: _maroon,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                  letterSpacing: 3.5,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                height: 2,
                                width: 42,
                                color: _gold,
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (width >= 580) ...[
                        const SizedBox(width: 14),
                        Container(
                          height: 26,
                          width: 1,
                          color: _gold.withOpacity(0.45),
                        ),
                        const SizedBox(width: 14),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Quality Textiles & Handlooms',
                              style: TextStyle(
                                color: _charcoal,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              'Chirala • Andhra Pradesh',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 10,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Center Navigation
                if (isDesktop)
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LuxuryNavItem(
                          label: 'Home',
                          active: activeRoute == 'home',
                          onTap: () => _navigate(context, 'home'),
                        ),
                        _LuxuryNavItem(
                          label: 'Collections',
                          active: activeRoute == 'collections',
                          onTap: () => _navigate(context, 'collections'),
                        ),
                        _LuxuryNavItem(
                          label: 'Shop',
                          active: activeRoute == 'shop',
                          onTap: () => _navigate(context, 'shop'),
                        ),
                        _LuxuryNavItem(
                          label: 'About Us',
                          active: activeRoute == 'about',
                          onTap: () => _navigate(context, 'about'),
                        ),
                        _LuxuryNavItem(
                          label: 'Contact',
                          active: activeRoute == 'contact',
                          onTap: () => _navigate(context, 'contact'),
                        ),
                      ],
                    ),
                  )
                else
                  const Spacer(),

                // Right Actions
                if (isDesktop)
                  SizedBox(
                    width: 230,
                    height: 38,
                    child: TextField(
                      onSubmitted: (_) =>
                          Navigator.of(context).pushNamed('/shop'),
                      style: const TextStyle(fontSize: 12.5),
                      decoration: InputDecoration(
                        hintText: 'Search textiles...',
                        prefixIcon: const Icon(Icons.search,
                            color: _charcoal, size: 17),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 0),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: _gold.withOpacity(0.5)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: _gold.withOpacity(0.5)),
                        ),
                      ),
                    ),
                  )
                else
                  IconButton(
                    onPressed: () => _openSearchDialog(context),
                    tooltip: 'Search',
                    icon: const Icon(Icons.search, color: _charcoal, size: 20),
                  ),
                AnimatedBuilder(
                  animation: cartState,
                  builder: (context, _) {
                    if (cartState.isLoggedIn) {
                      final fullName = cartState.customerName ?? '';
                      final shortName = fullName.length > 5
                          ? '${fullName.substring(0, 5)}...'
                          : fullName;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person, color: _gold, size: 18),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Account'),
                                  content: Text(
                                      'Signed in as: $fullName\nMobile: +91 ${cartState.customerPhone ?? ''}'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Close'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            child: Text(
                              'Hi, $shortName',
                              style: const TextStyle(
                                color: _maroon,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Logout',
                            icon: const Icon(Icons.logout_rounded,
                                color: _maroon, size: 19),
                            onPressed: () {
                              showDialog(
                                context: context,
                                barrierDismissible: true,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  icon: const Icon(Icons.logout_rounded,
                                      color: _maroon, size: 36),
                                  title: const Text(
                                    'Confirm Logout',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  content: const Text(
                                    'Are you sure you want to log out of your account?',
                                    textAlign: TextAlign.center,
                                  ),
                                  actionsAlignment: MainAxisAlignment.center,
                                  actions: [
                                    OutlinedButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('No, Stay Logged In'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        cartState.logout();
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _maroon,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Yes, Logout'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    }
                    return TextButton.icon(
                      onPressed: onLoginTap ??
                          () => showLuxuryAuthDialog(context, cartState),
                      icon: const Icon(Icons.person_outline,
                          color: _charcoal, size: 19),
                      label: width >= 700
                          ? const Text(
                              'Login',
                              style: TextStyle(
                                color: _charcoal,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            )
                          : const SizedBox.shrink(),
                    );
                  },
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) =>
                              TrackOrderScreen(cartState: cartState)),
                    );
                  },
                  tooltip: 'Track Order',
                  icon: const Icon(Icons.local_shipping_outlined,
                      color: _charcoal, size: 23),
                ),
                AnimatedBuilder(
                  animation: cartState,
                  builder: (context, _) {
                    final favCount = cartState.favoriteIds.length;
                    return IconButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => FavoritesPage(cartState: cartState),
                          ),
                        );
                      },
                      tooltip: 'Favorites',
                      icon: Badge(
                        isLabelVisible: favCount > 0,
                        label: Text('$favCount'),
                        backgroundColor: _maroon,
                        child: Icon(
                          favCount > 0
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: favCount > 0 ? Colors.redAccent : _charcoal,
                          size: 23,
                        ),
                      ),
                    );
                  },
                ),
                AnimatedBuilder(
                  animation: cartState,
                  builder: (context, _) {
                    final count = cartState.totalItems;
                    return IconButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CartScreen(cartState: cartState),
                          ),
                        );
                      },
                      tooltip: 'Shopping Bag',
                      icon: Badge(
                        isLabelVisible: count > 0,
                        label: Text('$count'),
                        backgroundColor: _maroon,
                        child: const Icon(Icons.shopping_bag_outlined,
                            color: _charcoal, size: 23),
                      ),
                    );
                  },
                ),
                if (!isDesktop)
                  IconButton(
                    onPressed: () => _openMobileMenu(context),
                    tooltip: 'Menu',
                    icon: const Icon(Icons.menu, color: _maroon, size: 22),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LuxuryNavItem extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _LuxuryNavItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  State<_LuxuryNavItem> createState() => _LuxuryNavItemState();
}

class _LuxuryNavItemState extends State<_LuxuryNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    const maroon = Color(0xFF6B1D2F);
    const gold = Color(0xFFC58B35);
    const charcoal = Color(0xFF252525);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: widget.active
                ? gold.withOpacity(0.14)
                : (_hovered ? gold.withOpacity(0.07) : Colors.transparent),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.active ? maroon : (_hovered ? maroon : charcoal),
              fontWeight: widget.active ? FontWeight.w700 : FontWeight.w500,
              fontSize: 15,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}
