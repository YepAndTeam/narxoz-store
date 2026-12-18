# Narxoz Store — Official Campus Merch Flutter App

A modern, offline-first Flutter e-commerce app built for the **Cross-Platform Mobile App Development (Narxoz University)** final project, powered by a custom cloud JSON REST API featuring original Narxoz Drop '26 studio merchandise.

## Highlights & Feature Checklist

| Category | Implementation |
| --- | --- |
| **Clean Architecture** | Modular `lib/` layout: `models/`, `providers/`, `screens/`, `widgets/`, `services/`, `router/`, `theme/` with sound null safety and `const` constructors |
| **UI/UX & Navigation** | 4 connected screens with `go_router` + persistent bottom `NavigationBar` (`Store`, `Bag`, `Profile`) & full-screen `Product Detail`, Narxoz Crimson & Charcoal Light/Dark design system, responsive `SliverGrid` (zero `RenderFlex` overflow), `Hero` transitions, 3-slide `PageView` carousel, size selector, and Pull-to-Refresh |
| **Global State (`Provider`)** | `MultiProvider` with `ThemeProvider`, `ProductProvider`, `CartProvider`, and `VaultProvider` (`ChangeNotifier`), real-time Bag badge sync across screens, strict `context.watch`/`select` in `build()` vs `context.read` in click handlers |
| **Custom Cloud REST API** | Live `http` requests to `https://raw.githubusercontent.com/YepAndTeam/narxoz-store/main/api/products.json` and `/products/:id.json` with 8 custom Narxoz merch items, type-safe `Product.fromJson` using `(json['price'] as num).toDouble()`, and all 3 UI states: **Loading → Success → Error with Retry** |
| **Local Storage & Offline Persistence** | Dark/Light theme and encrypted Campus Pass pre-loaded **before `runApp()`**, shopping bag & notes persisted via `jsonEncode`/`jsonDecode` in `SharedPreferences`, survives full **Kill App & Restart** |
| **Bonus: Hardware Encryption** | **Narxoz Campus Pass** (15% student discount across the store & checkout) backed by `flutter_secure_storage` (Android KeyStore / iOS Keychain) |
| **Bonus: Deep Linking** | Custom URI scheme `narxoz://store/product/:id` configured in `AndroidManifest.xml`, `Info.plist`, and `GoRouter` |
| **Bonus: Debounced Search** | Real-time catalog search with a 350ms `Timer` debounce and proper `dispose()` |
| **Bonus: Custom Branding** | Custom Crimson Narxoz App Icon (`flutter_launcher_icons`) and Light/Dark Native Splash Screen (`flutter_native_splash`) |

## Project Structure

```text
api/
├── products.json                     # Custom Narxoz Merch REST API feed
├── products/1.json .. 8.json         # Per-product endpoints (supports cold-start deep links)
└── images/*.jpg                      # 8 cohesive dark-studio Narxoz merch photos
lib/
├── main.dart                         # Pre-loads SharedPreferences & SecureStorage before runApp()
├── theme/app_theme.dart              # Narxoz Crimson & Obsidian Material 3 Light/Dark themes
├── models/
│   ├── product.dart                  # Type-safe Product.fromJson / toJson with sizes & badges
│   ├── cart_item.dart                # Cart line model (product + selectedSize + quantity)
│   └── user_note.dart                # Persistent shopping reminder model
├── services/
│   ├── api_service.dart              # Live HTTP client for custom Narxoz Cloud REST API
│   ├── storage_service.dart          # SharedPreferences wrapper (theme, cart JSON, notes JSON)
│   └── secure_vault_service.dart     # flutter_secure_storage wrapper for Narxoz Campus Pass
├── providers/
│   ├── theme_provider.dart           # Persistent Dark/Light ThemeMode
│   ├── product_provider.dart         # Live catalog state, 3 UI states, category & debounced search
│   ├── cart_provider.dart            # Global size-aware bag store with instant disk caching
│   └── vault_provider.dart           # Profile, shopping notes & encrypted Campus Pass (-15%)
├── router/
│   └── app_router.dart               # GoRouter ShellRoute + narxoz://store/product/:id deep links
├── screens/
│   ├── catalog_screen.dart           # Drop '26 hero banner, debounced search, Pull-to-Refresh grid
│   ├── product_detail_screen.dart    # Hero image, 3-slide PageView, size picker, live add-to-bag
│   ├── cart_screen.dart              # Dismissible bag items, 15% Campus Pass discount & checkout
│   └── profile_screen.dart           # Digital Narxoz Campus Pass card, Dark Mode & shopping list
└── widgets/
    ├── main_shell.dart               # Persistent bottom NavigationBar with live Bag badge
    ├── cart_badge_button.dart        # Live context.watch<CartProvider>() badge in Detail AppBar
    ├── product_card.dart             # Full-bleed dark-studio merch card with Hero & quick-add
    └── state_views.dart              # Loading, Error+Retry, and Empty views
```

## Getting Started

```bash
flutter pub get
flutter run
```

### Run Verification & Tests

```bash
flutter analyze
flutter test
```

### Testing Deep Linking on Android

```bash
adb shell am start -W -a android.intent.action.VIEW -d "narxoz://store/product/1" com.narxoz.narxoz_store
```
