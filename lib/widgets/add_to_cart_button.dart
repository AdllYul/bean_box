import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../models/product.dart';

/// "Add to Cart" / "In Cart" toggle for a single product.
class AddToCartButton extends StatelessWidget {
  final Product product;

  /// Icon-only version for narrow places (grid cards).
  final bool compact;

  const AddToCartButton({
    super.key,
    required this.product,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    // BlocSelector: rebuild only when THIS product's in-cart flag changes
    return BlocSelector<CartBloc, CartState, bool>(
      selector: (state) => state.contains(product.id),
      builder: (context, inCart) {
        final cartBloc = context.read<CartBloc>();

        if (compact) {
          return inCart
              ? IconButton.filled(
                  key: ValueKey('cart-toggle-${product.id}'),
                  tooltip: 'In cart (tap to remove)',
                  onPressed: () => cartBloc.add(RemoveProductEvent(product.id)),
                  icon: const Icon(Icons.check),
                )
              : IconButton.outlined(
                  key: ValueKey('cart-toggle-${product.id}'),
                  tooltip: 'Add to cart',
                  onPressed: () => cartBloc.add(AddProductEvent(product)),
                  icon: const Icon(Icons.add_shopping_cart),
                );
        }

        if (inCart) {
          return FilledButton.icon(
            key: ValueKey('cart-toggle-${product.id}'),
            onPressed: () => cartBloc.add(RemoveProductEvent(product.id)),
            icon: const Icon(Icons.check),
            label: const Text('In Cart'),
          );
        }
        return OutlinedButton.icon(
          key: ValueKey('cart-toggle-${product.id}'),
          onPressed: () => cartBloc.add(AddProductEvent(product)),
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Add to Cart'),
        );
      },
    );
  }
}
