import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class Base extends ChangeNotifier {
  final SharedPreferences prefs;
  Base(this.prefs);
  bool get dark => prefs.getBool('dark') ?? false;
  void theme() {
    prefs.setBool('dark', !dark);
    notifyListeners();
  }

  bool loading = true, failed = false, busy = false;
  String query = '';
  Timer? _delay;
  void search(String text) {
    _delay?.cancel();
    _delay = Timer(const Duration(milliseconds: 300), () {
      query = text.trim().toLowerCase();
      notifyListeners();
    });
  }

  List<dynamic> read(String key) {
    try {
      return jsonDecode(prefs.getString(key) ?? '[]') as List;
    } catch (_) {
      return [];
    }
  }

  Future<bool> save(String key, Object value) =>
      prefs.setString(key, jsonEncode(value));
  Future<void> load();
  final vault = const FlutterSecureStorage();
  Future<String> secret(String key) async {
    try {
      return await vault.read(key: key) ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<bool> remember(String key, String value) async {
    try {
      await vault.write(key: key, value: value);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    super.dispose();
  }
}
