import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String title;
  final double price;
  final String emoji;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.emoji,
  });

  @override
  List<Object?> get props => [id, title, price, emoji];
}

const kProducts = <Product>[
  Product(id: 1, title: 'Laptop', price: 899.99, emoji: '💻'),
  Product(id: 2, title: 'Headphones', price: 59.50, emoji: '🎧'),
  Product(id: 3, title: 'Smartphone', price: 649.00, emoji: '📱'),
  Product(id: 4, title: 'Keyboard', price: 45.90, emoji: '⌨️'),
  Product(id: 5, title: 'Mouse', price: 24.99, emoji: '🖱️'),
  Product(id: 6, title: 'Smart Watch', price: 129.00, emoji: '⌚'),
  Product(id: 7, title: 'Backpack', price: 39.90, emoji: '🎒'),
  Product(id: 8, title: 'Camera', price: 420.00, emoji: '📷'),
];
