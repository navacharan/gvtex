import 'package:flutter/material.dart';
import 'screens/about_page.dart';
import 'screens/collections_page.dart';
import 'screens/contact_page.dart';
import 'screens/home_screen.dart';
import 'screens/shop_page.dart';
import 'state/cart_state.dart';
import 'theme/app_theme.dart';
import 'widgets/gvtex_chat_widget.dart';
import 'widgets/gvtex_rewards_widget.dart';

void main() {
  runApp(const GvtexApp());
}

class GvtexApp extends StatefulWidget {
  const GvtexApp({super.key});

  @override
  State<GvtexApp> createState() => _GvtexAppState();
}

class _GvtexAppState extends State<GvtexApp> {
  final CartState _cartState = CartState();
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  double _chatRight = 20;
  double _chatBottom = 20;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      title: 'gvtex — Quality Textiles & Handlooms',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            Positioned(
              right: 20,
              bottom: 88,
              child: GvtexRewardsButton(
                cartState: _cartState,
                navigatorKey: _navKey,
              ),
            ),
            Positioned(
              right: _chatRight,
              bottom: _chatBottom,
              child: Listener(
                onPointerMove: (event) {
                  setState(() {
                    _chatRight = (_chatRight - event.delta.dx).clamp(8.0, 1200.0);
                    _chatBottom = (_chatBottom - event.delta.dy).clamp(8.0, 800.0);
                  });
                },
                child: const Material(
                  type: MaterialType.transparency,
                  child: GvtexChatWidget(),
                ),
              ),
            ),
          ],
        );
      },
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/collections':
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => CollectionsPage(
                categories: const [
                  'All',
                  'Blankets',
                  'Towels',
                  'Lungies',
                  'Dhoti',
                  'Panchas',
                  'Kerchiefs',
                ],
                cartState: _cartState,
              ),
            );
          case '/shop':
            final initialCat =
                settings.arguments is String ? settings.arguments as String : 'All';
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => ShopPage(
                cartState: _cartState,
                initialCategory: initialCat,
              ),
            );
          case '/about':
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => AboutPage(cartState: _cartState),
            );
          case '/contact':
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => ContactPage(cartState: _cartState),
            );
          case '/':
          default:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => HomeScreen(cartState: _cartState),
            );
        }
      },
    );
  }
}
