import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/subject.dart';

class GpaStore extends ChangeNotifier {
  final SharedPreferences prefs;
  final subjects = <Subject>[];
  GpaStore(this.prefs) {
    try {
      final rows = jsonDecode(prefs.getString('subjects') ?? '[]') as List;
      for (final row in rows) {
        final s = Subject.fromJson(row);
        if (s.score >= 0 &&
            s.score <= 100 &&
            s.credits > 0 &&
            s.semester >= 1 &&
            s.semester <= 12) {
          subjects.add(s);
        }
      }
    } catch (_) {
      subjects.clear();
    }
  }
  bool get dark => prefs.getBool('dark') ?? false;
  String get name => prefs.getString('name') ?? '';
  double get goal => prefs.getDouble('goal') ?? 3.5;
  int get left => prefs.getInt('left') ?? 30;
  List<int> get terms =>
      subjects.map((s) => s.semester).toSet().toList()..sort();
  List<Subject> term(int n) => subjects.where((s) => s.semester == n).toList();

  void toggle() {
    prefs.setBool('dark', !dark);
    notifyListeners();
  }

  void rename(String value) {
    prefs.setString('name', value.trim());
    notifyListeners();
  }

  void target(double value, int remaining) {
    prefs.setDouble('goal', value);
    prefs.setInt('left', remaining);
    notifyListeners();
  }

  void save(Subject value, [Subject? old]) {
    if (old == null) {
      subjects.insert(0, value);
    } else {
      subjects[subjects.indexOf(old)] = value;
    }
    persist();
  }

  void toggleFavorite(Subject s) {
    save(
      Subject(s.title, s.credits, s.score, s.semester, favorite: !s.favorite),
      s,
    );
  }

  void remove(Subject subject) {
    subjects.remove(subject);
    persist();
  }

  void persist() {
    prefs.setString('subjects', jsonEncode(subjects));
    notifyListeners();
  }
}
