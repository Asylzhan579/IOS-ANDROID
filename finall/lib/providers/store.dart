import '../models/product.dart';
import '../services/catalog.dart';
import 'base.dart';
import 'cart_provider.dart';

class Store extends Base {
  Store(super.prefs) {
    try {
      products = read('catalog').map((p) => Product.fromJson(p)).toList();
      history.addAll(read('history').cast<Map<String, dynamic>>());
    } catch (_) {
      products = [];
    }
  }
  List<Product> products = [];

  final history = <Map<String, dynamic>>[];
  @override
  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      products = await fetchProducts();
      failed = false;
      await save('catalog', products);
    } catch (_) {
      failed = true;
      if (products.isEmpty) products = await bundledProducts('shoes');
    }
    final extra = await bundledProducts('collection');
    products = [...products.where((p) => !p.isCollection), ...extra];
    loading = false;
    notifyListeners();
  }

  Future<bool> checkout(
    String address,
    CartProvider cart,
    String contact,
  ) async {
    if (busy || cart.items.isEmpty || address.trim().length < 5) return false;
    busy = true;
    notifyListeners();
    final items = cart.items.map((item) => item.summary).join(', ');
    try {
      final number = DateTime.now().millisecondsSinceEpoch.toString();
      final order = {'id': number, 'items': items, 'total': cart.total};
      if (!await save('history', [order, ...history])) return false;
      history.insert(0, order);
      await remember('address', address);
      await remember(number, '$contact\n$address');
      await cart.clear();
      return true;
    } catch (_) {
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
