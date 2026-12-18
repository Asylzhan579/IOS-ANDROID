import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../providers/store.dart';
import '../widgets/shoe.dart';
import '../widgets/ui.dart';
import 'detail.dart';

class Catalog extends StatelessWidget {
  final bool saved;
  const Catalog({super.key, this.saved = false});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final favorites = context.watch<FavoritesProvider>();
    if (s.loading) return const Center(child: CircularProgressIndicator());
    final list = s.products
        .where(
          (p) =>
              (!saved || favorites.ids.contains(p.id)) &&
              '${p.brand} ${p.name} ${p.title}'.toLowerCase().contains(s.query),
        )
        .toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: LayoutBuilder(
          builder: (context, box) {
            final columns = (box.maxWidth / 160).floor().clamp(1, 4);
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!saved &&
                      !s.failed &&
                      s.products.isNotEmpty &&
                      box.maxHeight > 600 &&
                      scale <= 1.3) ...[
                    featured(context, s.products.first),
                    gap,
                  ],
                  if (box.maxHeight > 110)
                    FilterBox(s, 'Найти модель или бренд'),
                  if (box.maxHeight > 190 * scale) ...[
                    gap,
                    Text(
                      saved
                          ? 'Избранное  ·  ${list.length}'
                          : 'Кроссовки  ·  ${list.length}',
                      style: bold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    gap,
                  ],
                  if (s.failed && box.maxHeight > 180)
                    TextButton(
                      onPressed: s.load,
                      child: const Text(
                        'Нет связи с каталогом · Повторить',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: s.load,
                      child: list.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                Text(
                                  saved && s.query.isEmpty
                                      ? 'Нажмите ♡ на карточке, чтобы сохранить пару.'
                                      : 'Ничего не найдено. Попробуйте другое название.',
                                ),
                              ],
                            )
                          : GridView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 24),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    mainAxisExtent:
                                        box.maxWidth / columns * .8 +
                                        130 * scale,
                                  ),
                              itemCount: list.length,
                              itemBuilder: (context, index) {
                                final product = list[index];
                                return Tile(
                                  product,
                                  () => open(context, Detail(product)),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget featured(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () => open(context, Detail(product)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Container(
          height: 188,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff24158b), Color(0xff6556ff)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -25,
                top: -60,
                child: Transform.rotate(
                  angle: .5,
                  child: const Text(
                    '///',
                    style: TextStyle(
                      fontSize: 210,
                      fontWeight: FontWeight.w900,
                      color: Colors.white12,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: .58,
                    child: Transform.scale(scale: 1.15, child: Shoe(product)),
                  ),
                ),
              ),
              const Positioned(
                left: 18,
                top: 22,
                child: Text(
                  'DROP   /   01',
                  style: TextStyle(
                    color: Color(0xffdbff78),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    fontSize: 11,
                  ),
                ),
              ),
              const Positioned(
                left: 18,
                top: 49,
                child: Text(
                  'Air\nJordan',
                  style: TextStyle(
                    height: .96,
                    color: Colors.white,
                    fontSize: 33,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.5,
                  ),
                ),
              ),
              const Positioned(
                left: 18,
                bottom: 14,
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.north_east, color: Colors.black, size: 19),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
