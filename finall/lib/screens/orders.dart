import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/store.dart';
import '../widgets/ui.dart';

class Orders extends StatelessWidget {
  const Orders({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Мои заказы', style: bold),
        gap,
        const Text('История покупок на этом устройстве'),
        gap,
        if (s.history.isEmpty) const Text('Пока нет заказов'),
        for (final o in s.history) ...[
          Panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ЗАКАЗ  #${shortId(o['id'])}', style: label),
                gap,
                Text(o['items']),
                Text(money(o['total']), style: bold),
                TextButton(
                  onPressed: () async {
                    final info = await context.read<Store>().secret(o['id']);
                    if (!context.mounted) return;
                    showDialog<void>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('Получатель'),
                        content: Text(
                          info.isEmpty ? 'Контакты не сохранены' : info,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c),
                            child: const Text('Закрыть'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Данные получателя'),
                ),
              ],
            ),
          ),
          gap,
        ],
      ],
    );
  }
}
