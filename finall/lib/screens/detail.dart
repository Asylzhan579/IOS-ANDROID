import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/store.dart';
import '../widgets/link_button.dart';
import '../widgets/shoe.dart';
import '../widgets/ui.dart';

class Detail extends StatefulWidget {
  final Product product;
  const Detail(this.product, {super.key});
  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  int? size;
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final s = context.watch<Store>();
    final count = context.watch<CartProvider>().count;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.brand),
        actions: [
          Badge.count(
            count: count,
            isLabelVisible: count > 0,
            child: const Icon(Icons.shopping_bag_outlined),
          ),
          const SizedBox(width: 24),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Panel(
              color: shoeColor(p),
              pad: 0,
              Stack(
                children: [
                  SizedBox(
                    height: 300,
                    child: PageView.builder(
                      itemCount: p.images.length,
                      onPageChanged: (v) => setState(() => page = v),
                      itemBuilder: (_, i) => i == 0
                          ? Hero(tag: p.id, child: Shoe(p))
                          : Shoe(p, index: i),
                    ),
                  ),
                  Positioned(right: 6, top: 6, child: Heart(p.id)),
                  Positioned(
                    bottom: 12,
                    left: 18,
                    child: Text(
                      '${page + 1} / ${p.images.length}',
                      style: label.copyWith(color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            gap,
            Text(p.name, style: bold.copyWith(fontSize: 31)),
            Text(
              money(p.tenge),
              style: bold.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            gap,
            LinkButton(p.link),
            gap,
            const Text('РАЗМЕР  /  EU', style: label),
            gap,
            Wrap(
              spacing: 8,
              children: [
                for (int i = 36; i <= 45; i++)
                  ChoiceChip(
                    label: Text('$i'),
                    selected: size == i,
                    onSelected: (_) => setState(() => size = i),
                  ),
              ],
            ),
            gap,
            FilledButton(
              onPressed: size == null || s.busy
                  ? null
                  : () {
                      context.read<CartProvider>().add(p, size!);
                      Navigator.pop(context);
                      notice(context, '${p.name} · EU $size в корзине');
                    },
              child: Text(size == null ? 'Выберите размер' : 'В корзину'),
            ),
            gap,
            ExpansionTile(
              title: const Text('Описание модели'),
              children: [Text(p.description)],
            ),
          ],
        ),
      ),
    );
  }
}
