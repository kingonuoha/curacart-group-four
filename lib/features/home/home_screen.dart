import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../core/models/news_article_model.dart';
import '../../core/services/news_service.dart';
import '../../features/catalog/medicine_details_screen.dart';
import '../../shared/widgets/app_widgets.dart';
import '../../shared/widgets/news_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onTabChange});

  final ValueChanged<int> onTabChange;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<NewsArticle> _news = [];
  bool _fetched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_fetched) {
      _fetched = true;
      _fetchNews();
    }
  }

  Future<void> _fetchNews() async {
    final news = await NewsService().fetchHealthNews();
    if (mounted) setState(() => _news = news);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser;
    final popular = state.medicines
        .where((medicine) => medicine.isPopular)
        .take(4)
        .toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${user?.fullName.split(' ').first ?? 'there'}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'What do you need today?',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Stack(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const Positioned(
                    right: 11,
                    top: 10,
                    child: CircleAvatar(
                      radius: 4,
                      backgroundColor: AppColors.error,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => widget.onTabChange(3),
                child: CircleAvatar(
                  backgroundColor: AppColors.surfaceContainerHigh,
                  child: Text(
                    user?.avatarInitials ?? 'CC',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 34),
          TextField(
            readOnly: true,
                    onTap: () => widget.onTabChange(1),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary),
              hintText: 'Search medicines...',
            ),
          ),
          const SizedBox(height: 34),
          // Promotional banner with decorative blur circles
          Container(
            height: 196,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [AppColors.primaryContainer, AppColors.secondary],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Stack(
              children: [
                // Decorative blur circles in banner background
                Positioned(
                  top: -30,
                  left: -20,
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  right: 30,
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -10,
                  right: -10,
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                ),
                // Banner content
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SPECIAL OFFER',
                              style: TextStyle(
                                color: AppColors.onPrimaryContainer,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '20% off\nVitamins',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const Spacer(),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                              ),
                              onPressed: () => widget.onTabChange(1),
                              child: const Text('Shop Now'),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.medication_liquid_rounded,
                        color: Colors.white,
                        size: 78,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 34),
          const Text(
            'Categories',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final category in state.categories.take(5))
                  CategoryPill(
                    category: category,
                    selected: category.id == 'all',
            onTap: () => widget.onTabChange(1),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          if (_news.isNotEmpty) ...[
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Health News',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 280,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _news.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, index) => NewsCard(article: _news[index]),
              ),
            ),
            const SizedBox(height: 28),
          ],
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Popular Medicines',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: () => widget.onTabChange(1),
                child: const Text('See All'),
              ),
            ],
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: popular.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.63,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final medicine = popular[index];
              return MedicineCard(
                medicine: medicine,
                onTap: () async {
                  final result = await Navigator.of(context).pushNamed(
                    MedicineDetailsScreen.route,
                    arguments: medicine.id,
                  );
                  if (result == 'cart') {
                    widget.onTabChange(2);
                  }
                },
                onAdd: () async {
                  await state.addToCart(medicine.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${medicine.name} added to cart.'),
                      ),
                    );
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
