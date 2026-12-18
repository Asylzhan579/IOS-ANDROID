import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/gpa_store.dart';

import '../models/subject.dart';
import '../screens/editor.dart';

const red = Color(0xffd60026);
const gap = SizedBox(height: 16);

class GpaCard extends StatelessWidget {
  final List<Subject> list;
  const GpaCard(this.list, {super.key});
  @override
  Widget build(BuildContext context) {
    final gpa = gpaOf(list);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffee1032), Color(0xffb80024)],
        ),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: Colors.white, fontSize: 15),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ОБЩИЙ GPA',
                        style: TextStyle(
                          fontSize: 13,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        child: Text(
                          gpa.toStringAsFixed(2),
                          style: const TextStyle(
                            fontSize: 62,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox.square(
                  dimension: 88,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: gpa / 4),
                          duration: const Duration(milliseconds: 600),
                          builder: (_, v, child) => CircularProgressIndicator(
                            value: v,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            color: Colors.white,
                            backgroundColor: Colors.white24,
                          ),
                        ),
                      ),
                      const Text(
                        'из 4.0',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white30, height: 36),
            Row(
              children: [
                Expanded(child: Text('Предметов\n${list.length}')),
                Expanded(child: Text('Кредитов\n${creditsOf(list)}')),
                Expanded(
                  child: Text(
                    'Семестров\n${list.map((s) => s.semester).toSet().length}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CourseTile extends StatelessWidget {
  final Subject s;
  const CourseTile(this.s, {super.key});
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: const Color(0xffffe6e9),
        foregroundColor: red,
        child: Text(
          s.letter,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('Кредиты: ${s.credits} · Семестр ${s.semester}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${s.score}', style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            tooltip: s.favorite ? 'Убрать из любимых' : 'Добавить в любимые',
            icon: Icon(
              s.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: s.favorite ? red : null,
            ),
            onPressed: () => context.read<GpaStore>().toggleFavorite(s),
          ),
        ],
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => Editor(subject: s)),
      ),
    ),
  );
}
