import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/cart_item.dart';
import 'models/user_note.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/vault_provider.dart';
import 'router/app_router.dart';
import 'services/api_service.dart';
import 'services/secure_vault_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pre-load persistent theme, cart, notes, profile, and encrypted Campus Pass
  // BEFORE runApp() so there is zero theme flash and instant offline restoration.
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  const secureVault = SecureVaultService();

  final initialIsDark = storage.loadIsDarkMode();
  final initialCart = storage.loadCart();
  final initialNotes = storage.loadNotes();
  final initialUserName = storage.loadUserName();
  final initialVipToken = await secureVault.readVipToken();

  runApp(
    NarxozStoreApp(
      storage: storage,
      secureVault: secureVault,
      apiService: ApiService(),
      initialIsDark: initialIsDark,
      initialCart: initialCart,
      initialNotes: initialNotes,
      initialUserName: initialUserName,
      initialVipToken: initialVipToken,
    ),
  );
}

class NarxozStoreApp extends StatefulWidget {
  final StorageService storage;
  final SecureVaultService secureVault;
  final ApiService apiService;
  final bool initialIsDark;
  final List<CartItem> initialCart;
  final List<UserNote> initialNotes;
  final String initialUserName;
  final String? initialVipToken;
  final String initialLocation;

  const NarxozStoreApp({
    super.key,
    required this.storage,
    required this.secureVault,
    required this.apiService,
    required this.initialIsDark,
    this.initialCart = const [],
    this.initialNotes = const [],
    this.initialUserName = 'Narxoz Student',
    this.initialVipToken,
    this.initialLocation = '/',
  });

  @override
  State<NarxozStoreApp> createState() => _NarxozStoreAppState();
}

class _NarxozStoreAppState extends State<NarxozStoreApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(initialLocation: widget.initialLocation);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(
            storage: widget.storage,
            initialIsDark: widget.initialIsDark,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(apiService: widget.apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider(
            storage: widget.storage,
            initialItems: widget.initialCart,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => VaultProvider(
            storage: widget.storage,
            secureVault: widget.secureVault,
            initialUserName: widget.initialUserName,
            initialNotes: widget.initialNotes,
            initialVipToken: widget.initialVipToken,
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp.router(
            title: 'Narxoz Store',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const _AppScrollBehavior(),
            themeMode: themeProvider.themeMode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
