import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/gpa_store.dart';
import '../widgets/cards.dart';

class Statistics extends StatelessWidget {
  const Statistics({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<GpaStore>();
    final ranked = [...s.subjects]..sort((a, b) => b.score.compareTo(a.score));
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'GPA по семестрам',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        gap,
        if (ranked.isEmpty)
          const Text('Добавьте предмет, чтобы увидеть статистику.'),
        for (final n in s.terms)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Семестр $n    ·    GPA ${gpaOf(s.term(n)).toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  gap,
                  LinearProgressIndicator(
                    value: gpaOf(s.term(n)) / 4,
                    minHeight: 10,
                    color: red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ),
          ),
        gap,
        if (ranked.isNotEmpty) ...[
          const Text('Высший балл'),
          CourseTile(ranked.first),
          gap,
          const Text('Низший балл'),
          CourseTile(ranked.last),
          gap,
        ],
        const Text('GPA = сумма (оценка по шкале × кредиты) / сумма кредитов.'),
        gap,
        const Text(
          'Шкала оценок',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        for (final grade in scale)
          ListTile(
            leading: Text(grade.$2),
            title: Text('От ${grade.$1} баллов'),
            trailing: Text(grade.$3.toStringAsFixed(2)),
          ),
        const Text(
          'Учебный расчёт. Все введённые дисциплины учитываются, включая повторные.',
        ),
      ],
    );
  }
}
