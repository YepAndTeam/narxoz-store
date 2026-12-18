import 'package:go_router/go_router.dart';

import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/profile_screen.dart';

GoRouter createAppRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) {
      final uri = state.uri;
      // Normalize custom scheme deep links: narxoz://store/product/42
      if (uri.scheme == 'narxoz') {
        final segments = uri.pathSegments;
        if (uri.host == 'store' &&
            segments.length >= 2 &&
            segments[0] == 'product') {
          final id = int.tryParse(segments[1]);
          if (id != null && id > 0) {
            return '/product/$id';
          }
          return '/';
        }
        if (segments.length >= 3 &&
            segments[0] == 'store' &&
            segments[1] == 'product') {
          final id = int.tryParse(segments[2]);
          if (id != null && id > 0) {
            return '/product/$id';
          }
          return '/';
        }
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'catalog',
        builder: (context, state) => const CatalogScreen(),
      ),
      GoRoute(
        path: '/product/:id',
        name: 'product-detail',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) {
            return const CatalogScreen();
          }
          return ProductDetailScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/store/product/:id',
        name: 'store-product-deep-link',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) {
            return const CatalogScreen();
          }
          return ProductDetailScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => const CatalogScreen(),
  );
}
