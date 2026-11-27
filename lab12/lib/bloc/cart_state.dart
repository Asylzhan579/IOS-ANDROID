import 'package:equatable/equatable.dart';

import '../models/product.dart';

class CartState extends Equatable {
  final List<Product> items;
  final double totalPrice;
  final int count;

  const CartState({
    this.items = const [],
    this.totalPrice = 0,
    this.count = 0,
  });

  factory CartState.fromItems(List<Product> items) => CartState(
        items: List.unmodifiable(items),
        totalPrice: items.fold<double>(0, (sum, p) => sum + p.price),
        count: items.length,
      );

  @override
  List<Object?> get props => [items, totalPrice, count];
}
