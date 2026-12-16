import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../models/product.dart';
import '../rewards/rewards_cubit.dart';
import '../rewards/widgets/checkout_sheet.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('All items will be removed from your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<CartBloc>().add(const ClearCartEvent());
    }
  }

  /// Checkout: sheet -> pay (simulated) -> cashback -> empty cart.
  Future<void> _checkout(BuildContext context, CartState cart) async {
    final useBalance = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          CheckoutSheet(total: cart.totalPrice, itemCount: cart.count),
    );
    if (useBalance == null || !context.mounted) return; // sheet dismissed

    final result = context.read<RewardsCubit>().checkout(
          total: cart.totalPrice,
          itemCount: cart.count,
          useBalance: useBalance,
        );
    context.read<CartBloc>().add(const ClearCartEvent());

    await showDialog<void>(
      context: context,
      builder: (_) => OrderSuccessDialog(result: result),
    );
  }

  void _removeItem(BuildContext context, Product product) {
    final cartBloc = context.read<CartBloc>();
    cartBloc.add(RemoveProductEvent(product.id));

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${product.name} removed'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => cartBloc.add(AddProductEvent(product)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // context.watch in build -> title updates on every cart change
        title: Text('Cart (${context.watch<CartBloc>().state.count})'),
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, cart) {
          if (cart.isEmpty) {
            return _EmptyCart(onBack: () => Navigator.pop(context));
          }

          final items = cart.items;
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final product = items[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _CartThumbnail(image: product.image),
                      ),
                      title: Text(product.name),
                      subtitle:
                          Text('\$${product.price.toStringAsFixed(2)}'),
                      trailing: IconButton(
                        key: ValueKey('cart-remove-${product.id}'),
                        tooltip: 'Remove',
                        icon: const Icon(Icons.delete_outline),
                        color: Theme.of(context).colorScheme.error,
                        onPressed: () => _removeItem(context, product),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${cart.totalPrice.toStringAsFixed(2)}',
                            key: const ValueKey('cart-total'),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          key: const ValueKey('cart-checkout'),
                          onPressed: () => _checkout(context, cart),
                          icon: const Icon(Icons.payments_outlined),
                          label: const Text('Checkout'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey('cart-clear-all'),
                          onPressed: () => _confirmClearAll(context),
                          icon: const Icon(Icons.delete_sweep),
                          label: const Text('Clear All'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  final VoidCallback onBack;

  const _EmptyCart({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.remove_shopping_cart_outlined,
              size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Your cart is empty',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to catalog'),
          ),
        ],
      ),
    );
  }
}

/// Coffee items use asset images, Cloud Store items use network images.
class _CartThumbnail extends StatelessWidget {
  final String image;

  const _CartThumbnail({required this.image});

  @override
  Widget build(BuildContext context) {
    Widget fallback(BuildContext context, Object error, StackTrace? stack) {
      return Container(
        width: 56,
        height: 56,
        color: Colors.brown.shade100,
        child: const Icon(Icons.shopping_bag_outlined),
      );
    }

    if (image.startsWith('http')) {
      return Container(
        width: 56,
        height: 56,
        color: Colors.white,
        padding: const EdgeInsets.all(4),
        child: Image.network(
          image,
          fit: BoxFit.contain,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          errorBuilder: fallback,
        ),
      );
    }
    return Image.asset(
      image,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
      errorBuilder: fallback,
    );
  }
}
