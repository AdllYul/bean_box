<p align="center">
  <img src="assets/branding/icon.png" width="96" alt="BeanBox icon">
</p>

<h1 align="center">BeanBox</h1>

A cross-platform **Flutter** coffee shop app built step by step during the *Cross-Platform Mobile Application Development* course (Narxoz University, School of Digital Technologies).

It brings together a coffee menu with a shared cart, a cloud product store, an offline notes vault, BLoC-based login, and a geotagged photo diary that uses the device camera and GPS.

**Platforms:** Android · iOS · Web (the photo diary needs a real device).

**Demo login:** `student@narxoz.kz` / `123456`

---

## 📱 Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/login.jpg" width="200"><br><b>Login</b><br><sub>AuthCubit + BlocConsumer</sub></td>
    <td align="center"><img src="docs/screenshots/feed_list.jpg" width="200"><br><b>Feed — list</b><br><sub>live cart badge</sub></td>
    <td align="center"><img src="docs/screenshots/feed_grid.jpg" width="200"><br><b>Feed — grid</b><br><sub>list / grid switch</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/cart.jpg" width="200"><br><b>Cart</b><br><sub>CartBloc, total, Clear All</sub></td>
    <td align="center"><img src="docs/screenshots/store.jpg" width="200"><br><b>Cloud Store</b><br><sub>REST API, pull-to-refresh</sub></td>
    <td align="center"><img src="docs/screenshots/search.jpg" width="200"><br><b>Search</b><br><sub>400 ms debounce</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/product.jpg" width="200"><br><b>Product</b><br><sub>Hero + PageView carousel</sub></td>
    <td align="center"><img src="docs/screenshots/share.jpg" width="200"><br><b>Share</b><br><sub>deep link narxoz://</sub></td>
    <td align="center"><img src="docs/screenshots/error_retry.jpg" width="200"><br><b>Offline</b><br><sub>Error state + Retry</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/profile.jpg" width="200"><br><b>Profile</b><br><sub>saved theme & name</sub></td>
    <td align="center"><img src="docs/screenshots/notes.jpg" width="200"><br><b>My notes</b><br><sub>JSON on disk</sub></td>
    <td align="center"><img src="docs/screenshots/diary.jpg" width="200"><br><b>Photo diary</b><br><sub>camera + GPS → place name</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/checkout.jpg" width="200"><br><b>Checkout</b><br><sub>pay + cashback preview</sub></td>
    <td align="center"><img src="docs/screenshots/rewards_card.jpg" width="200"><br><b>Rewards card</b><br><sub>balance, level, progress</sub></td>
    <td align="center"><img src="docs/screenshots/rewards.jpg" width="200"><br><b>BeanBox Rewards</b><br><sub>levels, stats, achievements</sub></td>
  </tr>
</table>

---

## ✨ Features

| Area | What it does |
|---|---|
| 🔐 **Login** | `AuthCubit` state machine (Initial → Loading → Success / Error), `BlocConsumer` for SnackBar + navigation, session kept in **encrypted storage** (Keychain / KeyStore) so you stay logged in |
| ☕ **Coffee menu (Feed)** | 6 drinks, list / grid switch, pull-to-refresh, *Add to Cart* toggles, detail screen with `Stack` banner, favorites |
| 🛒 **Global cart** | Event-driven `CartBloc` (`AddProductEvent`, `RemoveProductEvent`, `ClearCartEvent`), live badge synced on every screen, remove with UNDO, total, *Clear All*; **saved to disk** in `onChange`, so it survives *Kill App & Restart* |
| 🎁 **BeanBox Rewards** | Checkout with simulated payment, **cashback** on every order, levels Bronze 3 % → Silver 5 % → Gold 7 %, pay with cashback, progress to the next level, achievements; `RewardsCubit` + SharedPreferences |
| ☁️ **Cloud Store** | Live REST API ([fakestoreapi.com](https://fakestoreapi.com/products)), type-safe `fromJson`, Loading / Success / Error + *Retry*, pull-to-refresh, **search with 400 ms debounce** |
| 🖼️ **Product details** | `Hero` image transition, `PageView` photo carousel with `1 / 3` counter and animated dots, sticky *Add to Cart*, share sheet with deep link |
| 🫘 **Branding** | Custom icon, native splash screen and a spinning-bean loading indicator instead of the default spinner |
| 🔗 **Deep links** | `narxoz://store/product/{id}` opens the product (also from a cold start; after login if needed) |
| 👤 **Profile & notes** | Profile card with edit-name sheet, dark mode pre-loaded **before `runApp()`** (no white flash), separate *My notes* screen stored as JSON — everything survives a force-quit |
| 📸 **Photo diary** | Camera / gallery (`imageQuality: 80`, `maxWidth: 1080`), GPS fix turned into a place name (*Almaty, Kazakhstan*), raw GPS in *details*, *Open in Maps*, delete with confirmation, runtime permission handling, entries saved to disk |

## 🧱 Architecture

```
lib/
├── main.dart                  # pre-loads storage, providers above MaterialApp
├── models/                    # coffee Product
├── blocs/
│   ├── auth/                  # AuthCubit + Equatable states
│   └── cart/                  # CartBloc, events, state
├── providers/                 # SettingsProvider (theme, ChangeNotifier)
├── rewards/                   # loyalty: RewardsState + levels, RewardsCubit, storage, card, checkout
├── services/                  # AuthStorage (secure storage), DeepLinkService
├── screens/                   # login, root tabs, catalog, detail, cart, favorites, profile
├── widgets/                   # reusable UI: product cards, cart badge, add-to-cart button, BeanLoader
├── store/                     # Cloud Store feature: models, services (http), screens, widgets
├── vault/                     # notes: model, SharedPreferences storage, notes screen
└── diary/                     # photo diary: model, camera/GPS/storage services, screen, widgets
```

**State management**

- `flutter_bloc` — `AuthCubit` (methods) and `CartBloc` (events); widgets use `BlocConsumer`, `BlocBuilder`, `BlocSelector`
- `provider` — app settings (`ChangeNotifier`) and storage services
- Rule of thumb in the code: **`context.watch` in `build`, `context.read` in callbacks**

**Data flow:** UI → event / method → Bloc / Cubit → `emit(newState)` → UI rebuilds.

## 🛠️ Tech stack

`flutter_bloc` · `equatable` · `provider` · `http` · `shared_preferences` · `flutter_secure_storage` · `app_links` · `image_picker` · `geolocator` · `geocoding` · `url_launcher` · `permission_handler` · `path_provider`

Branding: custom app icon and native splash screen generated with `flutter_launcher_icons` and `flutter_native_splash` from `assets/branding/`.

## 🚀 Getting started

```bash
flutter pub get
flutter run                                  # pick a device
flutter run -d chrome --web-port 8080        # web (keep the same port: storage is per address)
flutter run --release -d <device-id>         # install a fast build on a phone
```

**Demo login:** `student@narxoz.kz` / `123456`

**Try a deep link on Android** (phone connected via USB):

```bash
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/5"
```

## ✅ Tests

```bash
flutter analyze
flutter test
```

Covered: cart and auth logic, Equatable states, login flow (spinner, error SnackBar, navigation), Catalog ↔ Cart sync, JSON parsing with int/double safety, HTTP status codes / offline / timeout, retry flow, local storage and cold restart, diary model and storage, deep link parsing, secure session, search debounce.

## 🔒 Security notes

- `SharedPreferences` is **plain text** (XML on Android, NSUserDefaults on iOS, localStorage on the web) — used only for the theme, name, notes and diary metadata.
- The login session goes to **`flutter_secure_storage`**: Keychain on iOS, KeyStore-encrypted storage on Android.
- Camera, photo and location access are requested at runtime; if a permission is permanently denied (*"Don't ask again"*), the app explains why and opens the system settings. iOS requires `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` and `NSLocationWhenInUseUsageDescription` in `Info.plist` — without them the app is terminated when it asks for access.

## 📚 Course progress

| Lab | Topic | Where in the code |
|---|---|---|
| Milestone 1 | Layout: `Card`, `Row`, `Column`, `Stack` | `screens/home_screen.dart`, `screens/detail_screen.dart` |
| Lab 7 | Navigation, tabs, favorites | `screens/root_screen.dart`, `screens/favorites_screen.dart` |
| Lab 8 | List / grid switch, pull-to-refresh *(merged into the Feed)* | `screens/home_screen.dart`, `widgets/catalog_grid_card.dart` |
| Lab 9 | Global cart with Provider *(later migrated to BLoC)* | `widgets/cart_badge_button.dart`, `screens/cart_screens.dart` |
| Lab 10 | REST API, 3 UI states, Hero, carousel, deep link sheet | `store/` |
| Lab 11 | SharedPreferences, JSON persistence, theme pre-load | `main.dart`, `vault/`, `screens/profile_screen.dart` |
| Lab 12 | BLoC & Cubit, Equatable, `BlocConsumer` | `blocs/`, `screens/login_screen.dart` |
| Lab 13 | Camera, GPS, permissions, photo diary | `diary/`, `AndroidManifest.xml`, `ios/Runner/Info.plist` |
| Final | Secure storage, deep linking, search with debounce, app icon & splash | `services/`, `store/screens/`, `assets/branding/` |

## 📄 License

MIT — see [LICENSE](LICENSE).
