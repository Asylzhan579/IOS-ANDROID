import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';
import 'ui.dart';

const tones = [
  Color(0xffffded8),
  Color(0xffdce8ff),
  Color(0xffd1f2e6),
  Color(0xfff7e5c6),
  Color(0xffe4defe),
];

Color shoeColor(Product p) =>
    p.isCollection ? const Color(0xfff2f2f2) : tones[(p.id - 88) % 5];

class Shoe extends StatelessWidget {
  final Product p;
  final int index;
  const Shoe(this.p, {super.key, this.index = 0});
  @override
  Widget build(BuildContext context) {
    final file = p.asset ?? 'assets/${p.id}.webp';
    final fallback = Image.asset(
      file,
      fit: BoxFit.contain,
      errorBuilder: (_, a, b) => const Icon(Icons.image_outlined),
    );
    final local = index == 0 && (p.isCollection || (p.id >= 88 && p.id <= 92));
    final photo = local
        ? fallback
        : Image.network(
            p.images[index],
            fit: BoxFit.contain,
            errorBuilder: (_, a, b) => fallback,
          );
    if (p.isCollection) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ColoredBox(
          color: shoeColor(p),
          child: Center(child: photo),
        ),
      );
    }
    return Transform.rotate(angle: -.21, child: photo);
  }
}

class Heart extends StatelessWidget {
  final int id;
  const Heart(this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final saved = context.watch<FavoritesProvider>().ids.contains(id);
    return IconButton(
      tooltip: 'Избранное',
      onPressed: () => context.read<FavoritesProvider>().toggle(id),
      icon: Icon(
        saved ? Icons.favorite : Icons.favorite_border,
        color: saved ? Colors.red : Colors.black87,
      ),
    );
  }
}

class Tile extends StatelessWidget {
  final Product p;
  final VoidCallback onTap;
  const Tile(this.p, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Panel(
      pad: 9,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Panel(
              pad: 0,
              color: shoeColor(p),
              Stack(
                children: [
                  Positioned.fill(
                    child: Hero(tag: p.id, child: Shoe(p)),
                  ),
                  Positioned(right: 0, child: Heart(p.id)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.brand,
                  style: label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  p.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  money(p.tenge),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
