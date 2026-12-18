import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/gpa_store.dart';
import '../widgets/cards.dart';

class Target extends StatefulWidget {
  const Target({super.key});
  @override
  State<Target> createState() => _TargetState();
}

class _TargetState extends State<Target> {
  final form = GlobalKey<FormState>();
  double? goal;
  int? left;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<GpaStore>();
    final required = requiredGpa(s.subjects, s.goal, s.left);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Целевой GPA', style: Theme.of(context).textTheme.headlineSmall),
        gap,
        Form(
          key: form,
          child: Column(
            children: [
              TextFormField(
                initialValue: s.goal.toString(),
                decoration: const InputDecoration(labelText: 'Желаемый GPA'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  goal = double.tryParse(v!.replaceAll(',', '.'));
                  return goal != null && goal! >= 0 && goal! <= 4
                      ? null
                      : 'Введите число от 0 до 4';
                },
              ),
              gap,
              TextFormField(
                initialValue: s.left.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Оставшиеся кредиты',
                ),
                validator: (v) {
                  left = int.tryParse(v!);
                  return left != null && left! > 0
                      ? null
                      : 'Введите целое число больше нуля';
                },
              ),
              gap,
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (form.currentState!.validate()) {
                      FocusScope.of(context).unfocus();
                      context.read<GpaStore>().target(goal!, left!);
                    }
                  },
                  child: const Text('Рассчитать'),
                ),
              ),
            ],
          ),
        ),
        gap,
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Цель ${s.goal}  ·  Кредитов: ${s.left}'),
                gap,
                Text(
                  required > 4.0000001
                      ? 'Цель недостижима'
                      : required <= 0
                      ? 'Цель обеспечена'
                      : ((required * 100 - 0.0000001).ceil() / 100)
                            .toStringAsFixed(2),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: red,
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                  ),
                ),
                gap,
                Text(
                  required > 4.0000001
                      ? 'Потребуется больше 4.0. Уменьшите цель или увеличьте число оставшихся кредитов.'
                      : required <= 0
                      ? 'Даже при нулевых оценках средний балл не опустится ниже цели.'
                      : 'Необходимый средний GPA за оставшиеся кредиты. Значение округлено вверх до сотых.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
