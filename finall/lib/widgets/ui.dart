import 'package:flutter/material.dart';

import '../providers/base.dart';

String money(num n) {
  final digits = n.round().toString();
  var result = '';
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) result += ' ';
    result += digits[i];
  }
  return '$result ₸';
}

String shortId(String id) => id.length > 6 ? id.substring(id.length - 6) : id;
void notice(BuildContext c, String text) => ScaffoldMessenger.of(c)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));
Future<T?> open<T>(BuildContext c, Widget page) =>
    Navigator.push<T>(c, MaterialPageRoute(builder: (_) => page));
const gap = SizedBox(height: 16);
const bold = TextStyle(
  fontWeight: FontWeight.w800,
  fontSize: 21,
  letterSpacing: -.6,
);
const label = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w800,
  letterSpacing: 1.4,
);
ThemeData design(bool dark, Color seed) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(primary: dark ? null : seed);
  final bg = dark ? const Color(0xff101316) : const Color(0xfff5f6f8);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarThemeData(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: bold.copyWith(color: scheme.onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      height: 72,
      indicatorColor: scheme.primaryContainer,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double pad;
  const Panel(this.child, {super.key, this.color, this.pad = 18});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(pad),
    decoration: BoxDecoration(
      color: color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(24),
    ),
    child: child,
  );
}

class Feed extends StatelessWidget {
  final Base state;
  final List<Widget> children;
  const Feed(this.state, this.children, {super.key});
  @override
  Widget build(BuildContext context) => state.loading
      ? const Center(child: CircularProgressIndicator())
      : RefreshIndicator(
          onRefresh: state.load,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: [
                  if (state.failed) ...[
                    Panel(
                      Column(
                        children: [
                          const Text(
                            'Не удалось обновить ленту. Доступны сохранённые данные.',
                          ),
                          TextButton(
                            onPressed: state.load,
                            child: const Text('Повторить'),
                          ),
                        ],
                      ),
                    ),
                    gap,
                  ],
                  ...children,
                ],
              ),
            ),
          ),
        );
}

class FilterBox extends StatelessWidget {
  final Base state;
  final String hint;
  const FilterBox(this.state, this.hint, {super.key});
  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: state.query,
    onChanged: state.search,
    decoration: InputDecoration(
      prefixIcon: const Icon(Icons.search_rounded),
      hintText: hint,
    ),
  );
}
