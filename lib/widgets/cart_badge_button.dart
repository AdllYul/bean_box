import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_state.dart';

/// AppBar cart icon with a live item counter.
/// Every screen that shows it reads the SAME CartBloc, so the badge
/// is always in sync across routes.
class CartBadgeButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const CartBadgeButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      // rebuild only when the number changes
      buildWhen: (previous, current) => previous.count != current.count,
      builder: (context, cart) {
        return IconButton(
          tooltip: 'Cart',
          onPressed: onPressed,
          icon: Badge(
            label: Text('${cart.count}'),
            isLabelVisible: cart.count > 0,
            child: const Icon(Icons.shopping_cart),
          ),
        );
      },
    );
  }
}
