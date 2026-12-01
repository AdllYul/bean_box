import 'package:flutter/material.dart';
import '../models/product.dart';
import 'home_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import '../store/screens/store_screen.dart';
import '../diary/screens/diary_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int currentIndex = 0;
  // The Store tab is built (and starts its network request)
  // only when the user opens it for the first time.
  bool storeOpened = false;
  bool diaryOpened = false;
  final List<Product> favorites = [];

  void toggleFavorite(Product product) {
    setState(() {
      if (favorites.contains(product)) {
        favorites.remove(product);
      } else {
        favorites.add(product);
      }
    });
  }

  // Tab order: Feed, Store, Favorites, Diary, Profile
  static const int storeTab = 1;
  static const int diaryTab = 3;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeScreen(favorites: favorites, onToggleFavorite: toggleFavorite),
      // Store and Diary are built only when opened for the first time
      // (Store starts a network request, Diary reads photos from disk).
      storeOpened ? const StoreScreen() : const SizedBox.shrink(),
      FavoritesScreen(favorites: favorites, onToggleFavorite: toggleFavorite),
      diaryOpened ? const DiaryScreen() : const SizedBox.shrink(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        // 4+ items default to 'shifting' (white icons) — keep them fixed
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            currentIndex = index;
            if (index == storeTab) storeOpened = true;
            if (index == diaryTab) diaryOpened = true;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Feed'),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Store',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_camera),
            label: 'Diary',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
