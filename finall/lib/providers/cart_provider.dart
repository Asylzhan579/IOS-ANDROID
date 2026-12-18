import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  final List<CartItem> items = [];

  CartProvider(this.prefs) {
    try {
      final saved = jsonDecode(prefs.getString('cart') ?? '[]') as List;
      for (final row in saved) {
        final product = row['product'] ?? _legacyProduct(row['id']);
        if (product != null) {
          items.add(
            CartItem(
              Product.fromJson(product),
              row['size'],
              quantity: row['qty'],
            ),
          );
        }
      }
    } catch (_) {
      items.clear();
    }
  }

  Map<String, dynamic>? _legacyProduct(int id) {
    final catalog = jsonDecode(prefs.getString('catalog') ?? '[]') as List;
    return catalog.where((p) => p['id'] == id).firstOrNull;
  }

  int get count => items.fold(0, (sum, item) => sum + item.quantity);
  int get total => items.fold(0, (sum, item) => sum + item.subtotal);

  void add(Product product, int size) {
    final existing = items
        .where((item) => item.product.id == product.id && item.size == size)
        .firstOrNull;
    if (existing == null) {
      items.add(CartItem(product, size));
    } else {
      existing.quantity++;
    }
    _save();
  }

  void changeQuantity(CartItem item, int delta) {
    item.quantity += delta;
    if (item.quantity <= 0) items.remove(item);
    _save();
  }

  Future<void> clear() async {
    items.clear();
    await _save();
  }

  Future<void> _save() async {
    final write = prefs.setString('cart', jsonEncode(items));
    notifyListeners();
    await write;
  }
}
