import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pre-load persistent theme, cart, notes, and profile BEFORE runApp()
  // so there is zero theme flash and instant offline state restoration.
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final initialIsDark = storage.loadIsDarkMode();
  final initialCart = storage.loadCart();
  final initialNotes = storage.loadNotes();
  final initialUserName = storage.loadUserName();

  runApp(
    NarxozStoreApp(
      storage: storage,
      secureVault: const SecureVaultService(),
      apiService: ApiService(),
      initialIsDark: initialIsDark,
      initialCart: initialCart,
      initialNotes: initialNotes,
      initialUserName: initialUserName,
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
    const seedColor = Color(0xFF02569B);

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
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp.router(
            title: 'Narxoz Store',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: seedColor,
                brightness: Brightness.light,
              ),
              appBarTheme: const AppBarTheme(
                centerTitle: false,
                scrolledUnderElevation: 1,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: seedColor,
                brightness: Brightness.dark,
              ),
              appBarTheme: const AppBarTheme(
                centerTitle: false,
                scrolledUnderElevation: 1,
              ),
            ),
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
