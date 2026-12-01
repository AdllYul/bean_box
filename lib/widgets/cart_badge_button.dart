import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';

/// AppBar cart icon with a live item counter.
/// Every screen that shows it reads the SAME CartBloc, so the badge
/// is always in sync across routes.
class CartBadgeButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const CartBadgeButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    // context.watch in build: this widget rebuilds on every new CartState
    final count = context.watch<CartBloc>().state.count;

    return IconButton(
      tooltip: 'Cart',
      onPressed: onPressed,
      icon: Badge(
        label: Text('$count'),
        isLabelVisible: count > 0,
        child: const Icon(Icons.shopping_cart),
      ),
    );
  }
}
