import 'package:flutter_bloc/flutter_bloc.dart';

import 'cart_event.dart';
import 'cart_storage.dart';
import 'cart_state.dart';

/// Event-driven cart:
/// `UI --add(event)--> CartBloc --on<Event>--> emit(new CartState) --> UI`
class CartBloc extends Bloc<CartEvent, CartState> {
  /// Disk storage for the cart. Null in tests -> cart lives only in memory.
  final CartStorage? storage;

  /// Starts with the cart saved on disk (empty if nothing was saved).
  CartBloc({this.storage})
      : super(CartState.fromItems(storage?.load() ?? const [])) {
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

  /// Called by Bloc after EVERY state change (add, remove, clear).
  /// One place to save -> the cart on disk can never get out of sync.
  @override
  void onChange(Change<CartState> change) {
    super.onChange(change);
    storage?.save(change.nextState.items);
  }
}
