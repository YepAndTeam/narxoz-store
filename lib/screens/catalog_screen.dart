import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/vault_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ProductProvider>();
      if (provider.allProducts.isEmpty && !provider.isLoading) {
        provider.fetchProducts();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<ProductProvider>().setSearchQuery(value);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    context.read<ProductProvider>().setSearchQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final hasCampusPass = context.watch<VaultProvider>().hasCampusPass;
    final theme = Theme.of(context);

    final filtered = productProvider.filteredProducts;
    final categories = productProvider.categories;
    final showBanner =
        productProvider.selectedCategory == 'All' &&
        productProvider.searchQuery.trim().isEmpty &&
        productProvider.allProducts.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.narxozCrimson,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Text(
                'N',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'NARXOZ STORE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, child) {
                return TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search Narxoz merch...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: value.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    filled: true,
                    fillColor: isDark
                        ? AppTheme.darkSurface
                        : AppTheme.lightSurface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                );
              },
            ),
          ),
          if (categories.length > 1)
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final selected =
                      productProvider.selectedCategory == category;
                  return ChoiceChip(
                    label: Text(
                      category,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? Colors.white
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    selectedColor: AppTheme.narxozCrimson,
                    backgroundColor: isDark
                        ? AppTheme.darkSurface
                        : AppTheme.lightSurface,
                    selected: selected,
                    onSelected: (_) {
                      context.read<ProductProvider>().setCategory(category);
                    },
                  );
                },
              ),
            ),
          if (productProvider.errorMessage != null &&
              productProvider.allProducts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Material(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi_off_rounded,
                        size: 18,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          productProvider.errorMessage!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.read<ProductProvider>().fetchProducts(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          Expanded(
            child: _buildFeedBody(
              context,
              productProvider,
              filtered,
              showBanner: showBanner,
              hasCampusPass: hasCampusPass,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedBody(
    BuildContext context,
    ProductProvider provider,
    List<Product> filtered, {
    required bool showBanner,
    required bool hasCampusPass,
  }) {
    // State 1: Loading Spinner
    if (provider.isLoading && provider.allProducts.isEmpty) {
      return const LoadingFeedView(message: 'Loading Narxoz Drop \'26...');
    }

    // State 2: Error with Retry Button
    if (provider.errorMessage != null && provider.allProducts.isEmpty) {
      return ErrorFeedView(
        message: provider.errorMessage!,
        onRetry: () => context.read<ProductProvider>().fetchProducts(),
      );
    }

    // State 3: Success Feed with Pull-to-Refresh
    return RefreshIndicator(
      color: AppTheme.narxozCrimson,
      onRefresh: () => context.read<ProductProvider>().fetchProducts(),
      child: filtered.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: 360,
                  child: EmptyFeedView(
                    title: 'Nothing found',
                    subtitle:
                        'Try another keyword or clear your category filter.',
                    actionLabel: 'Reset Filters',
                    onAction: () {
                      _clearSearch();
                      context.read<ProductProvider>().clearFilters();
                    },
                  ),
                ),
              ],
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final crossAxisCount = width >= 960
                    ? 4
                    : width >= 640
                    ? 3
                    : 2;
                final aspectRatio = width < 360 ? 0.62 : 0.70;

                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (showBanner)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                        sliver: SliverToBoxAdapter(
                          child: _DropHeroCarousel(
                            products: provider.allProducts,
                            hasCampusPass: hasCampusPass,
                            onOpenProduct: (id) => context.push('/product/$id'),
                            onCampusPass: () => context.go('/profile'),
                          ),
                        ),
                      ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              ProductCard(product: filtered[index]),
                          childCount: filtered.length,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: aspectRatio,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _DropHeroCarousel extends StatefulWidget {
  final List<Product> products;
  final bool hasCampusPass;
  final ValueChanged<int> onOpenProduct;
  final VoidCallback onCampusPass;

  const _DropHeroCarousel({
    required this.products,
    required this.hasCampusPass,
    required this.onOpenProduct,
    required this.onCampusPass,
  });

  @override
  State<_DropHeroCarousel> createState() => _DropHeroCarouselState();
}

class _DropHeroCarouselState extends State<_DropHeroCarousel> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (!_controller.hasClients) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Product? _findProduct(int id) {
    for (final p in widget.products) {
      if (p.id == id) return p;
    }
    return widget.products.isNotEmpty ? widget.products.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final varsity = _findProduct(2);
    final hoodie = _findProduct(1);

    final slides = [
      _HeroSlideData(
        eyebrow: 'ALMATY CAPSULE • 2026',
        title: 'Narxoz Campus Essentials',
        subtitle:
            'Heavyweight hoodies, varsity jackets & studio gear built for campus life.',
        ctaLabel: 'Shop Varsity Drop',
        badgeText: widget.hasCampusPass ? '-15% PASS ACTIVE' : 'NEW DROP',
        badgeColor: widget.hasCampusPass
            ? const Color(0xFF16A34A)
            : AppTheme.narxozCrimson,
        imageUrl: varsity?.image,
        gradient: const [
          Color(0xFF171923),
          Color(0xFF2B121B),
          Color(0xFF8B1328),
        ],
        onTap: () => widget.onOpenProduct(varsity?.id ?? 2),
      ),
      _HeroSlideData(
        eyebrow: 'MOST LOVED • 480 GSM',
        title: 'Heavyweight Studio Hoodie',
        subtitle:
            'Oversized organic fleece with embroidered NARXOZ crest and woven cuff tag.',
        ctaLabel: 'View Hoodie',
        badgeText: 'BESTSELLER',
        badgeColor: AppTheme.narxozCrimson,
        imageUrl: hoodie?.image,
        gradient: const [
          Color(0xFF11131B),
          Color(0xFF1E2230),
          Color(0xFF391521),
        ],
        onTap: () => widget.onOpenProduct(hoodie?.id ?? 1),
      ),
      _HeroSlideData(
        eyebrow: 'STUDENT PERKS',
        title: widget.hasCampusPass
            ? 'Campus Pass Active'
            : 'Unlock 15% Student Pass',
        subtitle: widget.hasCampusPass
            ? 'Your 15% Narxoz discount is automatically applied across the store & checkout.'
            : 'Activate your encrypted Narxoz Campus Pass to save 15% on every merch order.',
        ctaLabel: widget.hasCampusPass ? 'View My Pass' : 'Activate Pass',
        badgeText: '15% OFF',
        badgeColor: const Color(0xFF16A34A),
        imageUrl: null,
        gradient: const [
          Color(0xFF18121B),
          Color(0xFF471222),
          Color(0xFFC41935),
        ],
        onTap: widget.onCampusPass,
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 212,
          child: Stack(
            children: [
              PageView.builder(
                controller: _controller,
                itemCount: slides.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) =>
                    _HeroSlideCard(data: slides[index]),
              ),
              if (_page > 0)
                Positioned(
                  left: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _CarouselArrowButton(
                      icon: Icons.chevron_left_rounded,
                      onPressed: () => _goTo(_page - 1),
                    ),
                  ),
                ),
              if (_page < slides.length - 1)
                Positioned(
                  right: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _CarouselArrowButton(
                      icon: Icons.chevron_right_rounded,
                      onPressed: () => _goTo(_page + 1),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (index) {
            final active = _page == index;
            return GestureDetector(
              onTap: () => _goTo(index),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: active ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active
                        ? AppTheme.narxozCrimson
                        : Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _HeroSlideData {
  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String badgeText;
  final Color badgeColor;
  final String? imageUrl;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _HeroSlideData({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.badgeText,
    required this.badgeColor,
    required this.imageUrl,
    required this.gradient,
    required this.onTap,
  });
}

class _HeroSlideCard extends StatelessWidget {
  final _HeroSlideData data;

  const _HeroSlideCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showThumb =
            constraints.maxWidth >= 340 &&
            data.imageUrl != null &&
            data.imageUrl!.isNotEmpty;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: data.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            data.eyebrow,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: data.badgeColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            data.badgeText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.80),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: data.onTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF111218),
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      child: Text(data.ctaLabel),
                    ),
                  ],
                ),
              ),
              if (showThumb) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: 112,
                    height: 112,
                    color: AppTheme.studioBackdrop,
                    child: Image.network(
                      data.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.checkroom_rounded,
                        color: Colors.white38,
                        size: 36,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CarouselArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _CarouselArrowButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
