import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

Future<dynamic> fetch(Uri uri) async {
  final r = await http.get(uri).timeout(const Duration(seconds: 8));
  if (r.statusCode != 200) throw const HttpException('Unavailable');
  return jsonDecode(utf8.decode(r.bodyBytes));
}
