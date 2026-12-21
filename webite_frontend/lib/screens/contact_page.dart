import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gvtex_footer.dart';
import '../widgets/gvtex_header.dart';

class ContactPage extends StatelessWidget {
  final CartState cartState;

  const ContactPage({super.key, required this.cartState});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 850;

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'GET IN TOUCH',
          style: TextStyle(
            color: AppTheme.accent,
            fontWeight: FontWeight.w700,
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Visit Our Chirala Showroom',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(height: 24),
        const _ContactRow(
          icon: Icons.location_on_outlined,
          title: 'Shop Address',
          detail:
              'Shop No 186, MGC Market,\nNear Boys High School, Chirala,\nBapatla District, Andhra Pradesh - 523155',
        ),
        const SizedBox(height: 16),
        const _ContactRow(
          icon: Icons.phone_outlined,
          title: 'Phone & WhatsApp',
          detail:
              'Call: +91 8297610921 / +91 9291759532\nWhatsApp: +91 6300868164',
        ),
        const SizedBox(height: 16),
        const _ContactRow(
          icon: Icons.access_time,
          title: 'Business Hours',
          detail: 'Open Daily: 9:30 AM – 9:30 PM',
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {
            final msg = Uri.encodeComponent(
                'Hi gvtex, I would like to enquire about your textiles.');
            web.window.open('https://wa.me/916300868164?text=$msg', '_blank');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF15803D),
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.chat),
          label: const Text('Chat on WhatsApp'),
        ),
      ],
    );

    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.network(
          'https://images.unsplash.com/photo-1616627561950-9f746e330187?auto=format&fit=crop&w=900&q=80',
          fit: BoxFit.cover,
        ),
      ),
    );

    return Scaffold(
      appBar: GvtexHeader(activeRoute: 'contact', cartState: cartState),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 56),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(flex: 6, child: details),
                            const SizedBox(width: 40),
                            Expanded(flex: 5, child: photo),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            photo,
                            const SizedBox(height: 24),
                            details,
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

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _ContactRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.mutedBeige),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.accent, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
