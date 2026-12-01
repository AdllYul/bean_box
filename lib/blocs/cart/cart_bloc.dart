import 'package:flutter_bloc/flutter_bloc.dart';

import 'cart_event.dart';
import 'cart_state.dart';

/// Event-driven cart:
/// `UI --add(event)--> CartBloc --on<Event>--> emit(new CartState) --> UI`
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddProductEvent>(_onAdd);
    on<RemoveProductEvent>(_onRemove);
    on<ClearCartEvent>(_onClear);
  }

  void _onAdd(AddProductEvent event, Emitter<CartState> emit) {
    if (state.contains(event.product.id)) return; // no duplicates
    emit(CartState.fromItems([...state.items, event.product]));
  }

  void _onRemove(RemoveProductEvent event, Emitter<CartState> emit) {
    emit(CartState.fromItems(
      state.items.where((p) => p.id != event.productId).toList(),
    ));
  }

  void _onClear(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartState());
  }
}
