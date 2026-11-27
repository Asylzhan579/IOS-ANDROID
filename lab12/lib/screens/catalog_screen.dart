import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../models/product.dart';
import 'cart_screen.dart';
import 'login_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final username = auth is AuthSuccess ? auth.username : 'guest';

    return Scaffold(
      appBar: AppBar(
        title: Text('Catalog · $username'),
        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              return IconButton(
                tooltip: 'Cart',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
                icon: Badge(
                  label: Text('${state.count}'),
                  isLabelVisible: state.count > 0,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthCubit>().logout();
              context.read<CartBloc>().add(const ClearCartEvent());
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView.separated(
        itemCount: kProducts.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final p = kProducts[i];
          return ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: Text(p.emoji, style: const TextStyle(fontSize: 32)),
            title: Text(p.title),
            subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
            trailing: FilledButton.icon(
              icon: const Icon(Icons.add_shopping_cart, size: 18),
              label: const Text('Add'),
              onPressed: () =>
                  context.read<CartBloc>().add(AddProductEvent(p)),
            ),
          );
        },
      ),
    );
  }
}
