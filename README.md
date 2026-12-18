# Narxoz Store — Flutter Cross-Platform E-Commerce App

A clean, offline-first Flutter mobile application built for the **Cross-Platform Mobile App Development (Narxoz University)** final project.

## Highlights & Feature Checklist

| Category | Implementation |
| --- | --- |
| **Clean Architecture** | Modular `lib/` layout: `models/`, `providers/`, `screens/`, `widgets/`, `services/`, `router/` with sound null safety and `const` constructors |
| **UI/UX & Navigation** | 4 connected screens powered by `go_router` (`Catalog`, `Product Detail`, `Cart`, `Profile & Vault`), responsive `LayoutBuilder` grid (zero `RenderFlex` overflow), `Hero` transitions, `PageView` photo carousel, and `RefreshIndicator` (Pull-to-Refresh) |
| **Global State (`Provider`)** | `MultiProvider` with `ThemeProvider`, `ProductProvider`, `CartProvider`, and `VaultProvider` (`ChangeNotifier`), real-time badge sync across screens, strict `context.watch`/`select` in `build()` vs `context.read` in click handlers |
| **Live REST API** | Live `http` requests to `https://fakestoreapi.com/products` with type-safe `Product.fromJson` using `(json['price'] as num).toDouble()` and all 3 UI states: **Loading → Success → Error with Retry** |
| **Local Storage & Offline Persistence** | Dark/Light theme pre-loaded via `SharedPreferences` **before `runApp()`**, shopping cart & notes persisted via `jsonEncode`/`jsonDecode`, survives full **Kill App & Restart** |
| **Bonus: Hardware Encryption** | `flutter_secure_storage` (Android KeyStore / iOS Keychain) for VIP JWT tokens in `ProfileScreen` |
| **Bonus: Deep Linking** | Custom URI scheme `narxoz://store/product/:id` configured in `AndroidManifest.xml`, `Info.plist`, and `GoRouter` |
| **Bonus: Debounced Search** | Real-time catalog search with a 350ms `Timer` debounce and clean `dispose()` |
| **Bonus: Custom Branding** | Custom App Icon (`flutter_launcher_icons`) and Light/Dark Native Splash Screen (`flutter_native_splash`) |

## Project Structure

```text
lib/
├── main.dart                         # Pre-loads SharedPreferences before runApp() & MultiProvider root
├── models/
│   ├── product.dart                  # Type-safe Product.fromJson / toJson
│   ├── cart_item.dart                # Cart item model with subtotal & JSON serialization
│   └── user_note.dart                # Offline shopping note model
├── services/
│   ├── api_service.dart              # REST client for FakeStore API with timeout & status handling
│   ├── storage_service.dart          # SharedPreferences wrapper (theme, cart JSON, notes JSON)
│   └── secure_vault_service.dart     # flutter_secure_storage encrypted KeyStore/Keychain wrapper
├── providers/
│   ├── theme_provider.dart           # Persistent Dark/Light ThemeMode
│   ├── product_provider.dart         # Live catalog state, 3 UI states, category & debounced search
│   ├── cart_provider.dart            # Global cart store with instant disk caching
│   └── vault_provider.dart           # Profile, offline notes & encrypted VIP token state
├── router/
│   └── app_router.dart               # Declarative GoRouter routes + narxoz:// deep link handling
├── screens/
│   ├── catalog_screen.dart           # Main feed, debounced search, category chips, Pull-to-Refresh
│   ├── product_detail_screen.dart    # Hero image, PageView carousel, live cart stepper, deep link
│   ├── cart_screen.dart              # Dismissible cart items, totals & offline cache indicator
│   └── profile_screen.dart           # Theme toggle, profile form, Secure Vault & notes
└── widgets/
    ├── cart_badge_button.dart        # Live context.watch<CartProvider>() badge in AppBar
    ├── product_card.dart             # Responsive card with Hero transition & quick-add button
    └── state_views.dart              # Reusable Loading, Error+Retry, and Empty views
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

With the app installed on an Android device or emulator:

```bash
adb shell am start -W -a android.intent.action.VIEW -d "narxoz://store/product/1" com.narxoz.narxoz_store
```

### Testing "Kill App & Restart" Persistence

1. Switch to **Dark Mode**, add items to the **Cart**, and save a VIP token in **Profile & Vault**.
2. Swipe the app away completely from recent apps (force-quit).
3. Relaunch **Narxoz Store** — Dark Mode loads immediately with zero flash, and your Cart badge, items, notes, and encrypted token are restored.
