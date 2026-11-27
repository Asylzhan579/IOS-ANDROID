import 'package:flutter_bloc/flutter_bloc.dart';

import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddProductEvent>(_onAdd);
    on<RemoveProductEvent>(_onRemove);
    on<ClearCartEvent>(_onClear);
  }

  void _onAdd(AddProductEvent event, Emitter<CartState> emit) {
    emit(CartState.fromItems([...state.items, event.product]));
  }

  void _onRemove(RemoveProductEvent event, Emitter<CartState> emit) {
    final items = [...state.items];
    final index = items.indexWhere((p) => p.id == event.productId);
    if (index == -1) return;
    items.removeAt(index);
    emit(CartState.fromItems(items));
  }

  void _onClear(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartState());
  }
}
