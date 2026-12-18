import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/gpa_store.dart';
import 'screens/dashboard.dart';
import 'screens/settings.dart';
import 'screens/statistics.dart';
import 'screens/target.dart';
import 'widgets/cards.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ChangeNotifierProvider(
      create: (_) => GpaStore(prefs),
      child: const GradeUp(),
    ),
  );
}

class GradeUp extends StatelessWidget {
  const GradeUp({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = context.watch<GpaStore>().dark;
    final surface = dark ? const Color(0xff282327) : Colors.white;
    final scheme = ColorScheme.fromSeed(
      seedColor: red,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(primary: dark ? const Color(0xffff8797) : red);
    return MaterialApp(
      title: 'GradeUp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: dark
            ? const Color(0xff171416)
            : const Color(0xfffbf7f8),
        appBarTheme: AppBarTheme(
          backgroundColor: surface,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surface,
          indicatorColor: dark
              ? const Color(0xff812238)
              : const Color(0xffffdce1),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final count = context.watch<GpaStore>().subjects.length;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.trending_up_rounded, color: red, size: 34),
            SizedBox(width: 6),
            Flexible(
              child: Text(
                'GradeUp',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  fontSize: 25,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Настройки',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const Settings()),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: [
              const Dashboard(),
              const Dashboard(key: ValueKey(1), all: true),
              const Statistics(),
              const Target(),
            ][tab],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: count,
              isLabelVisible: count > 0,
              child: const Icon(Icons.menu_book_outlined),
            ),
            label: 'Предметы',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Анализ',
          ),
          const NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            label: 'Цель',
          ),
        ],
      ),
    );
  }
}
