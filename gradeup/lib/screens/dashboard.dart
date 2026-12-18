import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/gpa_store.dart';
import '../widgets/cards.dart';
import 'editor.dart';

class Dashboard extends StatefulWidget {
  final bool all;
  const Dashboard({super.key, this.all = false});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  bool onlyFavorites = false;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<GpaStore>();
    final list = s.subjects;
    final all = widget.all;
    final favorites = list.where((item) => item.favorite).toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        if (!all) ...[
          Text(
            s.name.isEmpty ? 'Моя успеваемость' : 'Привет, ${s.name}!',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          gap,
          GpaCard(list),
          gap,
        ],
        FilledButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Добавить предмет'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const Editor()),
          ),
        ),
        gap,
        if (all)
          Wrap(
            spacing: 10,
            children: [
              ChoiceChip(
                label: const Text('Все'),
                selected: !onlyFavorites,
                onSelected: (_) => setState(() => onlyFavorites = false),
              ),
              ChoiceChip(
                label: Text('Любимые (${favorites.length})'),
                selected: onlyFavorites,
                onSelected: (_) => setState(() => onlyFavorites = true),
              ),
            ],
          )
        else
          Text(
            'Последние дисциплины',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        gap,
        if (list.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.school_outlined, color: red, size: 42),
                  gap,
                  Text(
                    'Добавьте первый предмет',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Укажите баллы и кредиты. GPA обновится автоматически.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        if (all && onlyFavorites && favorites.isEmpty && list.isNotEmpty)
          const Text(
            'Нажмите ☆ рядом с предметом во вкладке «Все», чтобы добавить его сюда.',
          ),
        if (!all) ...[
          for (final item in list.take(3)) CourseTile(item),
        ] else if (onlyFavorites) ...[
          for (final item in favorites) CourseTile(item),
        ] else ...[
          for (final n in s.terms) ...[
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                'Семестр $n',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            for (final item in s.term(n)) CourseTile(item),
          ],
        ],
      ],
    );
  }
}
