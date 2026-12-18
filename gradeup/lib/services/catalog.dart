import 'dart:convert';

import 'package:http/http.dart' as http;

Future<List<String>> fetchNames() async {
  final url = Uri.https('api.openalex.org', '/subfields', {
    'per_page': '100',
    'select': 'display_name',
  });
  final response = await http.get(url).timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) throw Exception('Справочник недоступен');
  final rows = jsonDecode(utf8.decode(response.bodyBytes))['results'] as List;
  final names = rows.map((row) => row['display_name'] as String).toList()
    ..sort();
  if (names.isEmpty) throw const FormatException();
  return names;
}
