import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/gpa_store.dart';
import 'catalog.dart';

class Editor extends StatefulWidget {
  final Subject? subject;
  const Editor({super.key, this.subject});
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.subject?.title);
  late int semester = widget.subject?.semester ?? 1;
  late int? credits = widget.subject?.credits ?? 5;
  late int? score = widget.subject?.score;
  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  Future<void> delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Удалить дисциплину?'),
        content: Text(widget.subject!.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<GpaStore>().remove(widget.subject!);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final grade = score == null || score! < 0 || score! > 100
        ? null
        : Subject.grade(score!);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.subject == null ? 'Новая дисциплина' : 'Редактирование',
        ),
        actions: [
          if (widget.subject != null)
            IconButton(
              onPressed: delete,
              tooltip: 'Удалить',
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: title,
                decoration: const InputDecoration(
                  labelText: 'Название предмета',
                ),
                validator: (v) => v!.trim().isEmpty ? 'Введите название' : null,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Выбрать из справочника'),
                  onPressed: () async {
                    final result = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(builder: (_) => const Catalog()),
                    );
                    if (mounted && result != null) title.text = result;
                  },
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: semester,
                decoration: const InputDecoration(labelText: 'Семестр'),
                items: [
                  for (int i = 1; i <= 12; i++)
                    DropdownMenuItem(value: i, child: Text('Семестр $i')),
                ],
                onChanged: (v) => semester = v!,
              ),
              const SizedBox(height: 18),
              TextFormField(
                initialValue: credits.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Кредиты'),
                onChanged: (v) => credits = int.tryParse(v),
                validator: (_) =>
                    credits == null || credits! < 1 || credits! > 100
                    ? 'Введите целое число от 1 до 100'
                    : null,
              ),
              const SizedBox(height: 18),
              TextFormField(
                initialValue: score?.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Баллы от 0 до 100',
                ),
                onChanged: (v) => setState(() => score = int.tryParse(v)),
                validator: (_) =>
                    grade == null ? 'Введите целое число от 0 до 100' : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  grade == null
                      ? 'Введите баллы для расчёта'
                      : 'Оценка  ${grade.$2}   ·   ${grade.$3.toStringAsFixed(2)} GPA',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              FilledButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  context.read<GpaStore>().save(
                    Subject(
                      title.text.trim(),
                      credits!,
                      score!,
                      semester,
                      favorite: widget.subject?.favorite ?? false,
                    ),
                    widget.subject,
                  );
                  Navigator.pop(context);
                },
                child: const Text('Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
