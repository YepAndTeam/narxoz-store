import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/profile_screen.dart';
import '../widgets/main_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>();

GoRouter createAppRouter({String initialLocation = '/'}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    redirect: (context, state) {
      final uri = state.uri;
      // Normalize custom scheme deep links: narxoz://store/product/1
      if (uri.scheme == 'narxoz') {
        final segments = uri.pathSegments;
        if (uri.host == 'store' &&
            segments.length >= 2 &&
            segments[0] == 'product') {
          final id = int.tryParse(segments[1]);
          if (id != null && id > 0) return '/product/$id';
          return '/';
        }
        if (segments.length >= 3 &&
            segments[0] == 'store' &&
            segments[1] == 'product') {
          final id = int.tryParse(segments[2]);
          if (id != null && id > 0) return '/product/$id';
          return '/';
        }
        return '/';
      }
      return null;
    },
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainShell(
            location: state.uri.path,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'catalog',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CatalogScreen()),
          ),
          GoRoute(
            path: '/cart',
            name: 'cart',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CartScreen()),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/product/:id',
        name: 'product-detail',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) return const CatalogScreen();
          return ProductDetailScreen(productId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/store/product/:id',
        name: 'store-product-deep-link',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) return const CatalogScreen();
          return ProductDetailScreen(productId: id);
        },
      ),
    ],
    errorBuilder: (context, state) => const CatalogScreen(),
  );
}
