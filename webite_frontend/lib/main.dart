import 'package:flutter/material.dart';
import 'screens/about_page.dart';
import 'screens/collections_page.dart';
import 'screens/contact_page.dart';
import 'screens/home_screen.dart';
import 'screens/shop_page.dart';
import 'state/cart_state.dart';
import 'theme/app_theme.dart';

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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'gvtex — Quality Textiles & Handlooms',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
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
