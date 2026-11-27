import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../models/product.dart';

/// "Add to Cart" / "In Cart" toggle for a single product.
class AddToCartButton extends StatelessWidget {
  final Product product;

  const AddToCartButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // BlocSelector: rebuild only when THIS product's in-cart flag changes
    return BlocSelector<CartBloc, CartState, bool>(
      selector: (state) => state.contains(product.id),
      builder: (context, inCart) {
        final cartBloc = context.read<CartBloc>();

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
