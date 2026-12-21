import 'package:flutter/material.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gvtex_footer.dart';
import '../widgets/gvtex_header.dart';

class AboutPage extends StatelessWidget {
  final CartState cartState;

  const AboutPage({super.key, required this.cartState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GvtexHeader(activeRoute: 'about', cartState: cartState),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 56),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'OUR STORY',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Direct From India’s Finest Weaving Hubs',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: AspectRatio(
                          aspectRatio: 21 / 9,
                          child: Image.network(
                            'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=1200&q=80',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'From our showroom at Mahatma Gandhi Cloth Market in Chirala, gvtex brings together authentic textiles sourced directly from trusted weavers and cooperative societies across India—so every home receives genuine quality at honest wholesale and retail prices.',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.75,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(color: AppTheme.mutedBeige),
                      const SizedBox(height: 24),
                      const Text(
                        'Our Sourcing & Craftsmanship',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Every textile at gvtex is thoughtfully sourced directly from India’s renowned weaving hubs—from Erode’s cooperative weaving societies and Panipat’s bedding looms to Tamil Nadu’s traditional handloom and cotton centres. By working closely with weavers and established mills, we ensure lasting quality, honest pricing, and everyday comfort for every family we serve.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.8,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            GvtexFooter(cartState: cartState),
          ],
        ),
      ),
    );
  }
}
