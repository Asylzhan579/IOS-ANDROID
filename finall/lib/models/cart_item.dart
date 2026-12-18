import 'product.dart';

class CartItem {
  final Product product;
  final int size;
  int quantity;

  CartItem(this.product, this.size, {this.quantity = 1});

  int get subtotal => product.tenge * quantity;
  String get summary => '${product.name} · EU $size × $quantity';

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'size': size,
    'qty': quantity,
  };
}
