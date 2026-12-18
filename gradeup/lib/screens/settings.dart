import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/gpa_store.dart';
import '../widgets/cards.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<GpaStore>();

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SwitchListTile(
            title: const Text('Тёмная тема'),
            value: s.dark,
            onChanged: (_) => context.read<GpaStore>().toggle(),
          ),
          gap,
          TextFormField(
            initialValue: s.name,
            maxLength: 40,
            decoration: const InputDecoration(labelText: 'Имя студента'),
            onChanged: (value) => context.read<GpaStore>().rename(value),
          ),
          gap,
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Готово'),
          ),
          gap,
          const Text(
            'Данные остаются на этом устройстве. GradeUp — студенческий проект, неофициальный калькулятор GPA.',
          ),
        ],
      ),
    );
  }
}
