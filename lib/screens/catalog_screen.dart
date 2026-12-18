import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/cart_badge_button.dart';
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
    final theme = Theme.of(context);

    final filtered = productProvider.filteredProducts;
    final categories = productProvider.categories;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            Icon(Icons.storefront_rounded, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Narxoz Store',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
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
          const CartBadgeButton(),
          IconButton(
            tooltip: 'Profile & Vault',
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, child) {
                return TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search products (debounced)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: value.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                    filled: true,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                );
              },
            ),
          ),
          if (categories.length > 1)
            SizedBox(
              height: 44,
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
                      category == 'All'
                          ? 'All'
                          : category[0].toUpperCase() + category.substring(1),
                    ),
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
            MaterialBanner(
              content: Text(
                productProvider.errorMessage!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              leading: Icon(
                Icons.wifi_off_rounded,
                color: theme.colorScheme.error,
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      context.read<ProductProvider>().fetchProducts(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          const SizedBox(height: 4),
          Expanded(
            child: _buildFeedBody(context, productProvider, filtered),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedBody(
    BuildContext context,
    ProductProvider provider,
    List filtered,
  ) {
    // State 1: Loading Spinner
    if (provider.isLoading && provider.allProducts.isEmpty) {
      return const LoadingFeedView();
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
      onRefresh: () => context.read<ProductProvider>().fetchProducts(),
      child: filtered.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: 360,
                  child: EmptyFeedView(
                    title: 'No matching products',
                    subtitle:
                        'Try a different search keyword or reset category filters.',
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
                final aspectRatio = width < 360 ? 0.60 : 0.68;

                return GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: filtered.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: aspectRatio,
                  ),
                  itemBuilder: (context, index) {
                    return ProductCard(product: filtered[index]);
                  },
                );
              },
            ),
    );
  }
}
