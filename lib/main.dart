import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'blocs/auth/auth_cubit.dart';
import 'blocs/auth/auth_state.dart';
import 'blocs/cart/cart_bloc.dart';
import 'blocs/cart/cart_storage.dart';
import 'providers/settings_provider.dart';
import 'rewards/rewards_cubit.dart';
import 'rewards/rewards_storage.dart';
import 'screens/login_screen.dart';
import 'screens/root_screen.dart';
import 'services/auth_storage.dart';
import 'services/deep_link_service.dart';
import 'diary/services/diary_storage.dart';
import 'vault/services/vault_storage.dart';

Future<void> main() async {
  // Needed before using plugins (SharedPreferences) ahead of runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Load everything from disk BEFORE the first frame is drawn.
  // This is what prevents the white flash when the saved theme is dark.
  final prefs = await SharedPreferences.getInstance();
  final storage = VaultStorage(prefs);

  // "Remember me": restore the session from encrypted storage.
  final authStorage = AuthStorage();
  String? savedEmail;
  try {
    savedEmail = await authStorage.readSessionEmail();
  } catch (_) {
    savedEmail = null; // never block the app start because of this
  }
  final authCubit = AuthCubit(
    storage: authStorage,
    initialState: savedEmail == null
        ? const AuthInitial()
        : AuthSuccess(
            username: AuthCubit.usernameFrom(savedEmail),
            email: savedEmail,
          ),
  );

  // Deep links: narxoz://store/product/{id}
  final navigatorKey = GlobalKey<NavigatorState>();
  DeepLinkService(navigatorKey: navigatorKey, authCubit: authCubit).start();

  runApp(
    // BLoCs and providers sit ABOVE MaterialApp,
    // so every route (Login, Catalog, Cart...) can read them.
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authCubit),
        // cart and rewards are loaded from disk -> survive Kill & Restart
        BlocProvider(create: (_) => CartBloc(storage: CartStorage(prefs))),
        BlocProvider(
          create: (_) => RewardsCubit(storage: RewardsStorage(prefs)),
        ),
      ],
      child: MultiProvider(
        providers: [
          Provider<VaultStorage>.value(value: storage),
          Provider<DiaryStorage>.value(value: DiaryStorage(prefs)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ],
        child: MyApp(
          navigatorKey: navigatorKey,
          startLoggedIn: savedEmail != null,
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  /// Lets code outside the widget tree (deep links) navigate.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Saved session found in secure storage -> skip the login screen.
  final bool startLoggedIn;

  const MyApp({super.key, this.navigatorKey, this.startLoggedIn = false});

  @override
  Widget build(BuildContext context) {
    // watch in build: MaterialApp rebuilds when the theme setting changes
    final isDarkMode = context.watch<SettingsProvider>().isDarkMode;

    return MaterialApp(
      title: 'BeanBox',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScrollBehavior(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.brown,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: startLoggedIn ? const RootScreen() : const LoginScreen(),
    );
  }
}
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}