import 'package:equatable/equatable.dart';

import '../../models/product.dart';

/// Immutable snapshot of the cart. Every change creates a NEW CartState.
class CartState extends Equatable {
  final List<Product> items;
  final double totalPrice;
  final int count;

  const CartState({
    this.items = const [],
    this.totalPrice = 0,
    this.count = 0,
  });

  /// Builds a state from a list, calculating total and count.
  factory CartState.fromItems(List<Product> items) {
    return CartState(
      items: List.unmodifiable(items),
      totalPrice: items.fold(0.0, (sum, product) => sum + product.price),
      count: items.length,
    );
  }

  bool get isEmpty => items.isEmpty;

  bool contains(int productId) => items.any((p) => p.id == productId);

  @override
  List<Object?> get props => [items.map((p) => p.id).toList(), totalPrice, count];
}
