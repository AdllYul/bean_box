import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'blocs/auth/auth_cubit.dart';
import 'blocs/cart/cart_bloc.dart';
import 'providers/settings_provider.dart';
import 'screens/login_screen.dart';
import 'diary/services/diary_storage.dart';
import 'vault/services/vault_storage.dart';

Future<void> main() async {
  // Needed before using plugins (SharedPreferences) ahead of runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Load everything from disk BEFORE the first frame is drawn.
  // This is what prevents the white flash when the saved theme is dark.
  final prefs = await SharedPreferences.getInstance();
  final storage = VaultStorage(prefs);

  runApp(
    // BLoCs and providers sit ABOVE MaterialApp,
    // so every route (Login, Catalog, Cart...) can read them.
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => CartBloc()),
      ],
      child: MultiProvider(
        providers: [
          Provider<VaultStorage>.value(value: storage),
          Provider<DiaryStorage>.value(value: DiaryStorage(prefs)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.select<SettingsProvider, bool>(
      (settings) => settings.isDarkMode,
    );

    return MaterialApp(
      title: 'BeanBox',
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
      home: const LoginScreen(),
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