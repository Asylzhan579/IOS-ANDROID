import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui.dart';

class LinkButton extends StatelessWidget {
  final String link;
  const LinkButton(this.link, {super.key});

  Future<void> copy(BuildContext context) async {
    try {
      await Clipboard.setData(ClipboardData(text: link));
      if (context.mounted) notice(context, 'Ссылка скопирована');
    } on PlatformException {
      if (context.mounted) {
        notice(context, 'Выделите ссылку и скопируйте вручную');
      }
    }
  }

  @override
  Widget build(BuildContext context) => Panel(
    pad: 12,
    Column(
      children: [
        SelectableText(
          link,
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
        TextButton.icon(
          onPressed: () => copy(context),
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: const Text('Скопировать ссылку'),
        ),
      ],
    ),
  );
}
