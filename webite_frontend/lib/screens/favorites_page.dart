import 'package:flutter/material.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gvtex_footer.dart';
import '../widgets/gvtex_header.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class FavoritesPage extends StatelessWidget {
  final CartState cartState;

  const FavoritesPage({super.key, required this.cartState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GvtexHeader(activeRoute: 'favorites', cartState: cartState),
      body: AnimatedBuilder(
        animation: cartState,
        builder: (context, _) {
          final favs = cartState.favorites;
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
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'YOUR WISHLIST',
                              style: TextStyle(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Saved Favorites (${favs.length})',
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (favs.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(48),
                                child: Center(
                                  child: Text(
                                    'No favorite items yet. Tap the heart icon on any product to save it here!',
                                    style: TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 15),
                                  ),
                                ),
                              )
                            else
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final w = constraints.maxWidth;
                                  final cols = w >= 900
                                      ? 3
                                      : w >= 550
                                          ? 2
                                          : 1;
                                  return GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: favs.length,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: cols,
                                      mainAxisSpacing: 16,
                                      crossAxisSpacing: 16,
                                      childAspectRatio: 0.80,
                                    ),
                                    itemBuilder: (context, idx) {
                                      final p = favs[idx];
                                      return PremiumProductCard(
                                        product: p,
                                        isWishlisted: true,
                                        onToggleWishlist: () =>
                                            cartState.toggleFavorite(p),
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ProductDetailScreen(
                                                product: p,
                                                cartState: cartState,
                                              ),
                                            ),
                                          );
                                        },
                                        onAdd: () => cartState.addToCart(p),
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
                ),
                GvtexFooter(cartState: cartState),
              ],
            ),
          );
        },
      ),
    );
  }
}
