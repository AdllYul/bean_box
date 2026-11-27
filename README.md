# BeanBox

Coffee shop mobile app built with Flutter.

## Problem and user
Helps coffee lovers quickly browse drinks, see details and save favorites.

## Features (Milestone 1)
- Home screen with a list of products (Card, Row, Column)
- Detail screen with Stack banner, tags and bottom bar
- Favorite button (StatefulWidget + setState)

## Project structure
- lib/models - data classes
- lib/screens - app screens
- lib/widgets - reusable widgets

## Run
flutter pub get
flutter run -d chrome

## Lab 7: Navigation
- BottomNavigationBar with 3 tabs: Feed, Favorites, Profile
- Navigator.push with the Product object passed to DetailScreen
- Navigator.pop (AppBar arrow and in-body "Back to menu" button)
- Shared favorites list managed in RootScreen with setState
## Lab 9: Provider – Multi-Screen Global Cart

- `CartProvider` (`lib/providers/cart_provider.dart`) extends `ChangeNotifier`: `add`, `remove`, `toggle`, `clear`, `count`, `totalPrice`
- `ChangeNotifierProvider` wraps `MaterialApp` in `main.dart`, so every route shares one cart
- Catalog (Feed tab): 6 coffees, each with an "Add to Cart" / "In Cart" toggle; live badge on the AppBar cart icon (`CartBadgeButton`)
- Cart screen: list of selected items, remove button per item (with UNDO), total price, "Clear All" with confirmation
- Removing items in Cart instantly updates the toggles and the badge in Catalog — no `setState` or callbacks needed
- `flutter test` covers the provider logic and the Cart → Catalog sync

## Lab 10: Cloud Product Explorer & Detail Carousel

New **Store** tab that loads products from `https://fakestoreapi.com/products`.

- `lib/store/models/product.dart` — `Product` with `fromJson`: null-safe fallbacks and `(json['price'] as num? ?? 0).toDouble()` so int prices like `695` don't crash
- `lib/store/services/product_api.dart` — `http.get` with a 10-second timeout and `try-catch`; handles `200`, `404`, `5xx`, offline (`ClientException`) and timeout with user-friendly `ApiException` messages
- `lib/store/screens/store_screen.dart` — 3 UI states: loading spinner, `ListView.separated` feed with `RefreshIndicator`, error screen with **Retry Connection**
- `lib/store/screens/product_detail_screen.dart` — `Hero(tag: 'product_image_${id}')`, `PageView.builder` carousel with `1 / 3` counter and animated dots, category badge, description, sticky **Add to Cart** (uses the global Provider cart)
- `lib/store/widgets/share_link_sheet.dart` — bottom sheet with the deep link `narxoz://store/product/{id}` and a copy button
- `test/store_test.dart` — JSON parsing, status codes, offline, timeout, and error → retry → success

Offline test in Chrome: DevTools → Network → **Offline**, then pull to refresh / Retry Connection. On a phone or emulator: airplane mode.

## Lab 11: Local Data Storage & Offline Persistence

The **Profile** tab is now an offline-first Notes & Settings Vault (`shared_preferences: ^2.2.2`).

- `main.dart` — `WidgetsFlutterBinding.ensureInitialized()` + `await SharedPreferences.getInstance()` **before** `runApp()`, so the saved theme is applied on the first frame (no white flash)
- `lib/vault/services/vault_storage.dart` — all disk access: `getBool/setBool('app_theme_dark_mode')` with `?? false`, `getString/setString('user_display_name')` with `?? 'Guest User'`, notes as one JSON string
- `lib/providers/settings_provider.dart` — dark mode for the whole app (`themeMode`)
- `lib/vault/models/note_item.dart` — `NoteItem` (`id`, `title`, `dateText`, `isCompleted`) with `toJson()` / `fromJson()`
- `lib/screens/profile_screen.dart` — name field + Save, dark mode switch, notes: add (prepend), toggle, delete; every change re-encodes the list with `jsonEncode` and saves it
- `test/vault_test.dart` — JSON round trip, defaults, values surviving a new instance, and the add/toggle/delete flow

Cold restart test: add 2 notes, turn on dark mode, fully close the app (swipe it away / stop the run), reopen — everything is restored.
Note: SharedPreferences is plain, unencrypted storage. Secrets (passwords, tokens) belong in Keychain (iOS) / KeyStore (Android), e.g. via `flutter_secure_storage`.

## Lab 12: Advanced State Management with BLoC & Cubit

`flutter_bloc: ^8.1.3` + `equatable: ^2.0.5`. The app now starts on a Login screen, and the Lab 9 Provider cart is replaced by an event-driven `CartBloc`.

- `lib/blocs/auth/auth_state.dart` — sealed, immutable `Equatable` states: `AuthInitial`, `AuthLoading`, `AuthSuccess(username, email)`, `AuthError(message)`
- `lib/blocs/auth/auth_cubit.dart` — `login(email, password)`: emits `AuthLoading`, waits 1.5 s, then `AuthSuccess` (`student@narxoz.kz` / `123456`) or `AuthError`; `logout()`
- `lib/screens/login_screen.dart` — `BlocConsumer`: **listener** shows a red floating SnackBar on error and navigates to the catalog on success; **builder** swaps the button for a `CircularProgressIndicator` while loading
- `lib/blocs/cart/` — `AddProductEvent(product)`, `RemoveProductEvent(productId)`, `ClearCartEvent()`; `CartState(items, totalPrice, count)`; `CartBloc` with `on<Event>` handlers
- Catalog "Add to Cart" buttons (`BlocSelector`) dispatch events; AppBar badge uses `BlocBuilder<CartBloc, CartState>` and stays in sync on every screen
- Cart screen: remove (with UNDO), total price, Clear All
- Profile: "Signed in as ..." and **Log out**
- Tests: `test/lw12_bloc_test.dart` (Equatable, cubit and bloc logic), `test/widget_test.dart` (login error/spinner, login → cart sync)

## Lab 13: Multimedia & Device Hardware — Geotagged Photo Diary

New **Diary** tab (Android / iOS only — camera, GPS and `Image.file` don't exist on the web).

Packages: `image_picker`, `geolocator`, `permission_handler`, `path_provider`.

- **Permissions** — `android/app/src/main/AndroidManifest.xml`: `CAMERA`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `READ_MEDIA_IMAGES` (+ `READ_EXTERNAL_STORAGE` for Android ≤ 12). `ios/Runner/Info.plist`: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSLocationWhenInUseUsageDescription`
- `lib/diary/services/photo_service.dart` — camera permission (Android), `pickImage` from camera or gallery with `imageQuality: 80, maxWidth: 1080`, copies the photo into the app's documents folder
- `lib/diary/services/location_service.dart` — GPS on? → `checkPermission` → `requestPermission` → `getCurrentPosition` (high accuracy, 20 s limit); throws a typed `LocationException`
- `lib/diary/screens/diary_screen.dart` — preview (`ClipRRect` + `Image.file`, or a camera placeholder), Take Photo / Pick Gallery, Fetch GPS with a spinner (also runs automatically after a photo), latitude / longitude / accuracy / altitude / timestamp, caption + Save, scrollable list of entries (swipe to delete)
  - GPS off → dialog with `Geolocator.openLocationSettings()`
  - permission permanently denied → dialog with `openAppSettings()`
- `lib/diary/services/diary_storage.dart` — entries saved as JSON in SharedPreferences, so the diary survives a restart
- `test/diary_test.dart` — JSON, storage, formatting

### Defense answers
- **Why is `NSCameraUsageDescription` mandatory on iOS?** iOS shows this text in the permission prompt so the user knows why the app wants the camera. If the key is missing, iOS terminates the app the moment it tries to access the camera, and App Store review rejects the app.
- **What happens after "Don't ask again" on Android?** The permission becomes *permanently denied*: `requestPermission()` returns immediately without showing any dialog. The app can't ask again — it must explain why and send the user to the app's system settings (`openAppSettings()`), where they can enable it manually.
