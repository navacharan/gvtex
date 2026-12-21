import 'package:flutter/material.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../screens/about_page.dart';
import '../screens/collections_page.dart';
import '../screens/contact_page.dart';
import '../screens/shop_page.dart';

class GvtexFooter extends StatelessWidget {
  final CartState cartState;

  const GvtexFooter({super.key, required this.cartState});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 48,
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
                        label: 'Home',
                        onTap: () => Navigator.of(context)
                            .pushNamedAndRemoveUntil('/', (r) => false),
                      ),
                      _FooterLink(
                        label: 'Collections',
                        onTap: () =>
                            Navigator.of(context).pushNamed('/collections'),
                      ),
                      _FooterLink(
                        label: 'Shop',
                        onTap: () => Navigator.of(context).pushNamed('/shop'),
                      ),
                      _FooterLink(
                        label: 'About Us',
                        onTap: () => Navigator.of(context).pushNamed('/about'),
                      ),
                      _FooterLink(
                        label: 'Contact',
                        onTap: () =>
                            Navigator.of(context).pushNamed('/contact'),
                      ),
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
                          label: c,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ShopPage(
                                cartState: cartState,
                                initialCategory: c,
                              ),
                            ),
                          ),
                        ),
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
                          'Shop No 186, MGC Market,\nNear Boys High School, Chirala,\nBapatla District, Andhra Pradesh - 523155',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 13, height: 1.5),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Call: +91 8297610921 / +91 9291759532\nWhatsApp: +91 6300868164',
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
