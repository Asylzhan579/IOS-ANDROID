import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/product.dart';
import 'api.dart';

Future<List<Product>> bundledProducts(String file) async {
  final text = await rootBundle.loadString('assets/$file.json');
  final rows = jsonDecode(text) as List;
  return rows.map((row) => Product.fromJson(row)).toList();
}

Future<List<Product>> fetchProducts() async {
  final data = await fetch(
    Uri.parse('https://dummyjson.com/products/category/mens-shoes'),
  );
  final rows = data['products'] as List;
  if (rows.isEmpty) throw const FormatException();
  return rows.map((row) => Product.fromJson(row)).toList();
}
