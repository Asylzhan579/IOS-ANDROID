import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/store.dart';
import '../widgets/shoe.dart';
import '../widgets/ui.dart';
import 'checkout.dart';

class Bag extends StatelessWidget {
  final VoidCallback afterOrder;
  const Bag(this.afterOrder, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final cart = context.watch<CartProvider>();
    return Feed(s, [
      const Text('Корзина', style: bold),
      gap,
      if (cart.items.isEmpty)
        const Panel(Text('Здесь появятся выбранные пары.')),
      for (final e in cart.items) ...[
        Panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(width: 76, height: 76, child: Shoe(e.product)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${e.product.name}\nEU ${e.size}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    onPressed: s.busy
                        ? null
                        : () => context.read<CartProvider>().changeQuantity(
                            e,
                            -1,
                          ),
                    icon: Icon(
                      e.quantity == 1 ? Icons.delete_outline : Icons.remove,
                    ),
                  ),
                  Text('${e.quantity}'),
                  IconButton(
                    onPressed: s.busy
                        ? null
                        : () =>
                              context.read<CartProvider>().changeQuantity(e, 1),
                    icon: const Icon(Icons.add),
                  ),
                  Text(money(e.subtotal), style: bold),
                ],
              ),
            ],
          ),
        ),
        gap,
      ],
      if (cart.items.isNotEmpty) ...[
        Text('Итого  ${money(cart.total)}', style: bold),
        gap,
        const Text('Алматы · Бесплатная доставка\nОплата при получении'),
        gap,
        FilledButton(
          onPressed: () async {
            final address = await context.read<Store>().secret('address');
            if (context.mounted &&
                await open<bool>(context, Checkout(address)) == true &&
                context.mounted) {
              afterOrder();
            }
          },
          child: const Text('Оформить заказ'),
        ),
      ],
    ]);
  }
}
