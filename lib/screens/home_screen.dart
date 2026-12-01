import 'package:flutter/material.dart';

import '../models/product.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/catalog_grid_card.dart';
import '../widgets/product_card.dart';
import 'cart_screens.dart';

/// Feed: the coffee menu. List or grid view, pull to refresh,
/// "Add to Cart" on every product and a live cart badge.
class HomeScreen extends StatefulWidget {
  final List<Product> favorites;
  final void Function(Product) onToggleFavorite;

  const HomeScreen({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isGrid = false;

  /// The menu is local, so "refresh" just reloads it.
  /// (With a real backend this would be an HTTP request.)
  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('Menu is up to date'),
        behavior: SnackBarBehavior.floating,
      ));
  }

  Widget _buildList() {
    return ListView.builder(
      // scrollable even when short, so pull-to-refresh always works
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          isFavorite: widget.favorites.contains(product),
          onToggleFavorite: widget.onToggleFavorite,
        );
      },
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      // as many columns as fit: 2 on phones, more on tablets / desktop
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return CatalogGridCard(
          product: product,
          isFavorite: widget.favorites.contains(product),
          onToggleFavorite: widget.onToggleFavorite,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BeanBox Menu'),
        actions: [
          IconButton(
            key: const ValueKey('feed-view-toggle'),
            tooltip: _isGrid ? 'Show list' : 'Show grid',
            icon: Icon(_isGrid ? Icons.view_agenda_outlined : Icons.grid_view),
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
          CartBadgeButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CartScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _isGrid ? _buildGrid() : _buildList(),
      ),
    );
  }
}
