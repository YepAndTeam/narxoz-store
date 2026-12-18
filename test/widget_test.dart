import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narxoz_store/main.dart';
import 'package:narxoz_store/models/product.dart';
import 'package:narxoz_store/services/api_service.dart';
import 'package:narxoz_store/services/secure_vault_service.dart';
import 'package:narxoz_store/services/storage_service.dart';

class _InMemorySecureVault extends SecureVaultService {
  String? _token;

  @override
  Future<String?> readVipToken() async => _token;

  @override
  Future<void> writeVipToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteVipToken() async {
    _token = null;
  }
}

final List<Map<String, dynamic>> _sampleProductsJson = [
  {
    'id': 1,
    'title': 'Narxoz Backpack Pro',
    'price': 55, // int price verifies (json['price'] as num).toDouble()
    'description': 'Durable campus backpack for laptops and textbooks.',
    'category': 'bags',
    'image': '',
    'rating': {'rate': 4.8, 'count': 120},
  },
  {
    'id': 2,
    'title': 'Wireless Noise-Canceling Headphones',
    'price': 129.95,
    'description': 'Studio sound for focused study sessions.',
    'category': 'electronics',
    'image': '',
    'rating': {'rate': 4.6, 'count': 84},
  },
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Product.fromJson safely parses both int and double prices', () {
    final intPriceProduct = Product.fromJson(_sampleProductsJson[0]);
    final doublePriceProduct = Product.fromJson(_sampleProductsJson[1]);

    expect(intPriceProduct.price, 55.0);
    expect(doublePriceProduct.price, 129.95);
    expect(intPriceProduct.ratingRate, 4.8);
    expect(Product.fromJson(intPriceProduct.toJson()).id, intPriceProduct.id);
  });

  testWidgets('Handles Error state -> Retry -> Success feed and debounced search', (
    tester,
  ) async {
    var attempts = 0;
    final mockClient = MockClient((request) async {
      attempts++;
      if (attempts == 1) {
        return http.Response('Internal Server Error', 500);
      }
      return http.Response(jsonEncode(_sampleProductsJson), 200);
    });

    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);

    await tester.pumpWidget(
      NarxozStoreApp(
        storage: storage,
        secureVault: _InMemorySecureVault(),
        apiService: ApiService(client: mockClient),
        initialIsDark: false,
      ),
    );
    await tester.pumpAndSettle();

    // Error state with Retry button must appear on first failed request.
    expect(find.text('Connection Problem'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    // Tap Retry -> transitions to Success state with products.
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Narxoz Backpack Pro'), findsOneWidget);
    expect(find.text('Wireless Noise-Canceling Headphones'), findsOneWidget);

    // Debounced real-time search filter (350ms).
    await tester.enterText(find.byType(TextField), 'Headphones');
    await tester.pump(const Duration(milliseconds: 100));
    // Before debounce finishes, both items are still visible.
    expect(find.text('Narxoz Backpack Pro'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Narxoz Backpack Pro'), findsNothing);
    expect(find.text('Wireless Noise-Canceling Headphones'), findsOneWidget);
  });

  testWidgets(
    'Zero overflow on 320px screen + real-time cart badge sync + Kill & Restart persistence',
    (tester) async {
      // Test small phone viewport (320x568) to guarantee zero RenderFlex overflow.
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/products/1')) {
          return http.Response(jsonEncode(_sampleProductsJson[0]), 200);
        }
        return http.Response(jsonEncode(_sampleProductsJson), 200);
      });

      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);

      await tester.pumpWidget(
        NarxozStoreApp(
          storage: storage,
          secureVault: _InMemorySecureVault(),
          apiService: ApiService(client: mockClient),
          initialIsDark: storage.loadIsDarkMode(),
          initialCart: storage.loadCart(),
        ),
      );
      await tester.pumpAndSettle();

      // Toggle dark mode from Catalog AppBar.
      await tester.tap(find.byTooltip('Switch to Dark Mode'));
      await tester.pumpAndSettle();

      // Navigate to Product Detail screen and add item to cart.
      await tester.tap(find.text('Narxoz Backpack Pro'));
      await tester.pumpAndSettle();

      expect(find.text('Product #1'), findsOneWidget);
      await tester.tap(find.textContaining('Add to Cart'));
      await tester.pumpAndSettle();

      // Return to Catalog and verify Screen A badge reflects Screen B update.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('1'), findsWidgets);

      // Simulate "Kill App & Restart" by creating a brand-new widget tree
      // initialized only from persisted SharedPreferences.
      final reloadedStorage = StorageService(prefs);
      expect(reloadedStorage.loadIsDarkMode(), isTrue);
      expect(reloadedStorage.loadCart().length, 1);
      expect(reloadedStorage.loadCart().first.product.id, 1);

      await tester.pumpWidget(
        NarxozStoreApp(
          storage: reloadedStorage,
          secureVault: _InMemorySecureVault(),
          apiService: ApiService(client: mockClient),
          initialIsDark: reloadedStorage.loadIsDarkMode(),
          initialCart: reloadedStorage.loadCart(),
        ),
      );
      await tester.pumpAndSettle();

      // Dark theme and cart badge restored immediately on cold start.
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
      expect(find.text('1'), findsWidgets);
    },
  );

  testWidgets('Deep link /store/product/1 loads ProductDetailScreen cleanly', (
    tester,
  ) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/products/1')) {
        return http.Response(jsonEncode(_sampleProductsJson[0]), 200);
      }
      return http.Response(jsonEncode(_sampleProductsJson), 200);
    });

    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);

    await tester.pumpWidget(
      NarxozStoreApp(
        storage: storage,
        secureVault: _InMemorySecureVault(),
        apiService: ApiService(client: mockClient),
        initialIsDark: false,
        initialLocation: '/store/product/1',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Product #1'), findsOneWidget);
    expect(find.text('Narxoz Backpack Pro'), findsOneWidget);
  });
}
