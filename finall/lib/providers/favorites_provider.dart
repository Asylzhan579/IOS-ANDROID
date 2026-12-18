import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  final Set<int> ids = {};

  FavoritesProvider(this.prefs) {
    try {
      final saved = jsonDecode(prefs.getString('favorites') ?? '[]') as List;
      ids.addAll(saved.cast<int>());
    } catch (_) {
      ids.clear();
    }
  }

  void toggle(int id) {
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    prefs.setString('favorites', jsonEncode(ids.toList()));
    notifyListeners();
  }
}
