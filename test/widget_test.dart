import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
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
    'title': 'Narxoz Heavyweight Hoodie',
    'subtitle': '480 GSM brushed fleece',
    'price': 68, // int price verifies (json['price'] as num).toDouble()
    'description': 'Oversized organic cotton hoodie crafted for campus.',
    'category': 'Apparel',
    'badge': 'BESTSELLER',
    'sizes': ['S', 'M', 'L', 'XL'],
    'image': '',
    'rating': {'rate': 4.9, 'count': 184},
  },
  {
    'id': 2,
    'title': 'Narxoz Insulated Tumbler',
    'subtitle': '500 ml double-wall steel',
    'price': 29.5,
    'description': 'Matte obsidian stainless steel thermal bottle.',
    'category': 'Accessories',
    'sizes': ['500 ml'],
    'image': '',
    'rating': {'rate': 4.8, 'count': 167},
  },
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Product.fromJson safely parses both int and double prices', () {
    final intPriceProduct = Product.fromJson(_sampleProductsJson[0]);
    final doublePriceProduct = Product.fromJson(_sampleProductsJson[1]);

    expect(intPriceProduct.price, 68.0);
    expect(doublePriceProduct.price, 29.5);
    expect(intPriceProduct.sizes, ['S', 'M', 'L', 'XL']);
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

    expect(find.text('Connection Problem'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Narxoz Heavyweight Hoodie'), findsOneWidget);
    expect(find.text('Narxoz Insulated Tumbler'), findsOneWidget);

    // Debounced search (350ms).
    await tester.enterText(find.byType(TextField), 'Tumbler');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Narxoz Heavyweight Hoodie'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Narxoz Heavyweight Hoodie'), findsNothing);
    expect(find.text('Narxoz Insulated Tumbler'), findsOneWidget);
  });

  testWidgets(
    'Zero overflow on 320px screen + real-time Bag badge sync + Kill & Restart persistence',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/products/1.json')) {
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

      // Scroll the vertical CustomScrollView so the product card is centered on 320x568.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Narxoz Heavyweight Hoodie'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Add to Bag'));
      await tester.pumpAndSettle();

      // Return to Catalog and verify bottom Bag badge synced immediately.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('1'), findsWidgets);

      // Simulate Kill App & Restart from SharedPreferences only.
      final reloadedStorage = StorageService(prefs);
      expect(reloadedStorage.loadIsDarkMode(), isTrue);
      expect(reloadedStorage.loadCart().length, 1);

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

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
      expect(find.text('1'), findsWidgets);
    },
  );

  testWidgets('Deep link /store/product/1 loads ProductDetailScreen cleanly', (
    tester,
  ) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/products/1.json')) {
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

    expect(find.text('Narxoz Heavyweight Hoodie'), findsOneWidget);
  });

  testWidgets('Profile Campus Pass and Edit Name modal sheets work without lifecycle crashes', (
    tester,
  ) async {
    final mockClient = MockClient(
      (_) async => http.Response(jsonEncode(_sampleProductsJson), 200),
    );
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);

    await tester.pumpWidget(
      NarxozStoreApp(
        storage: storage,
        secureVault: _InMemorySecureVault(),
        apiService: ApiService(client: mockClient),
        initialIsDark: true,
        initialLocation: '/profile',
      ),
    );
    await tester.pumpAndSettle();

    // Activate Campus Pass via modal sheet
    await tester.tap(find.text('Enter Pass Code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'NRX-2026-9901');
    await tester.tap(find.text('Save Pass'));
    await tester.pumpAndSettle();

    expect(find.text('15% OFF'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);

    // Reveal code & re-open Update modal
    await tester.tap(find.byTooltip('Show pass code'));
    await tester.pumpAndSettle();
    expect(find.text('NRX-2026-9901'), findsOneWidget);

    // Edit display name via modal sheet
    await tester.tap(find.byTooltip('Edit name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Bekassyl');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Bekassyl'), findsOneWidget);
  });
}
