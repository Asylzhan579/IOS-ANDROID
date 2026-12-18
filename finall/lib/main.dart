import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/store.dart';
import 'screens/bag.dart';
import 'screens/catalog.dart';
import 'screens/detail.dart';
import 'screens/orders.dart';
import 'widgets/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider(prefs)),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(prefs)),
        ChangeNotifierProvider(create: (_) => Store(prefs)..load()),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: design(context.watch<Store>().dark, const Color(0xff4735ed)),
    home: const Home(),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  StreamSubscription<Uri>? links;
  String? pending;
  @override
  void initState() {
    super.initState();
    links = AppLinks().uriLinkStream.listen((uri) {
      if (uri.host == 'store' &&
          uri.pathSegments.length == 2 &&
          uri.pathSegments.first == 'product') {
        setState(() => pending = uri.pathSegments.last);
      }
    }, onError: (_) {});
  }

  @override
  void dispose() {
    links?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final count = context.watch<CartProvider>().count;
    if (!s.loading && pending != null) {
      final item = s.products
          .where((p) => p.id.toString() == pending)
          .firstOrNull;
      pending = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (item != null) {
          open(context, Detail(item));
        } else {
          notice(context, 'Товар не найден');
        }
      });
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '/// STRIDE',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
            fontSize: 25,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Сменить тему',
            onPressed: () => context.read<Store>().theme(),
            icon: Icon(
              s.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: [
        const Catalog(),
        const Catalog(saved: true),
        Bag(() => setState(() => tab = 3)),
        const Orders(),
      ][tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Каталог',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Любимые',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: count,
              isLabelVisible: count > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Корзина',
          ),
          const NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            label: 'Заказы',
          ),
        ],
      ),
    );
  }
}
