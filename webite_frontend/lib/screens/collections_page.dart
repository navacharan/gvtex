import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../state/cart_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gvtex_footer.dart';
import '../widgets/gvtex_header.dart';
import 'shop_page.dart';

class CollectionsPage extends StatefulWidget {
  final List<String> categories;
  final CartState cartState;

  const CollectionsPage({
    super.key,
    required this.categories,
    required this.cartState,
  });

  @override
  State<CollectionsPage> createState() => _CollectionsPageState();
}

class _CollectionsPageState extends State<CollectionsPage> {
  late List<String> _liveCategories;

  @override
  void initState() {
    super.initState();
    _liveCategories = widget.categories.where((c) => c != 'All').toList();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await ApiService.fetchCategories();
      if (!mounted || cats.isEmpty) return;
      setState(() => _liveCategories = cats);
    } catch (_) {}
  }

  static const Map<String, String> _images = {
    'Blankets':
        'https://images.unsplash.com/photo-1580301762395-21ce84d00bc6?auto=format&fit=crop&w=800&q=80',
    'Towels':
        'https://images.unsplash.com/photo-1616627561950-9f746e330187?auto=format&fit=crop&w=800&q=80',
    'Lungies':
        'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?auto=format&fit=crop&w=800&q=80',
    'Dhoti':
        'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?auto=format&fit=crop&w=800&q=80',
    'Panchas':
        'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=800&q=80',
    'Kerchiefs':
        'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?auto=format&fit=crop&w=800&q=80',
    'Bedsheets':
        'https://images.unsplash.com/photo-1580301762395-21ce84d00bc6?auto=format&fit=crop&w=800&q=80',
    'Pillows':
        'https://images.unsplash.com/photo-1616627561950-9f746e330187?auto=format&fit=crop&w=800&q=80',
    'Diwan Sets':
        'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=800&q=80',
    'Sofa Sets':
        'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=800&q=80',
    'Doormats':
        'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?auto=format&fit=crop&w=800&q=80',
    'Marriage Items':
        'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?auto=format&fit=crop&w=800&q=80',
  };

  static const Map<String, String> _descriptions = {
    'Blankets': 'Plush mink & breathable cotton warmth for every season.',
    'Towels': '500 GSM combed cotton bath & hand towels with rich absorbency.',
    'Lungies': 'Authentic handloom checks & stripes woven for daily comfort.',
    'Dhoti': 'Traditional Kasavu zari-border & easy-wear cotton dhotis.',
    'Panchas': 'South Indian temple-border weaves crafted with care.',
    'Kerchiefs': 'Crisp Egyptian cotton handkerchief value packs.',
    'Marriage Items':
        'Dhoti, Velvet Shawl & Wedding Ceremony Screen (Tera Chapalu).',
  };

  @override
  Widget build(BuildContext context) {
    final list = _liveCategories;

    return Scaffold(
      appBar: GvtexHeader(
        activeRoute: 'collections',
        cartState: widget.cartState,
        categories: ['All', ...list],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CURATED COLLECTIONS',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Discover Our Signature Textile Categories',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select any collection below to browse handcrafted products tailored for everyday comfort and tradition.',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 28),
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
                            itemCount: list.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              mainAxisSpacing: 20,
                              crossAxisSpacing: 20,
                              childAspectRatio: 0.92,
                            ),
                            itemBuilder: (context, idx) {
                              final cat = list[idx];
                              final img = _images[cat] ??
                                  'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=800&q=80';
                              final desc = _descriptions[cat] ??
                                  'Explore quality $cat from gvtex.';
                              return InkWell(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ShopPage(
                                        cartState: widget.cartState,
                                        initialCategory: cat,
                                      ),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border:
                                        Border.all(color: AppTheme.mutedBeige),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 6,
                                        child: Image.network(
                                          img,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 4,
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                cat,
                                                style: const TextStyle(
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.primary,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                desc,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.textSecondary,
                                                ),
                                              ),
                                              const Spacer(),
                                              const Text(
                                                'Explore Collection →',
                                                style: TextStyle(
                                                  color: AppTheme.accent,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13,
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
            ),
            GvtexFooter(cartState: widget.cartState),
          ],
        ),
      ),
    );
  }
}
