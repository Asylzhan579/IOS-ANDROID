class Product {
  final int id;
  final String title, description;
  final double price;
  final List<String> images;
  final String? manufacturer, asset;
  String get link => 'narxoz://store/product/$id';
  bool get isCollection => asset != null;
  const Product(
    this.id,
    this.title,
    this.description,
    this.price,
    this.images, {
    this.manufacturer,
    this.asset,
  });
  factory Product.fromJson(Map<String, dynamic> json) => Product(
    json['id'] as int,
    json['title'] as String,
    json['description'] as String,
    (json['price'] as num).toDouble(),
    List<String>.from(json['images']),
    asset: json['asset'] as String?,
    manufacturer: json['brand'] as String?,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'brand': manufacturer,
    'asset': asset,
    'price': price,
    'description': description,
    'images': images,
  };
  int get tenge => (price * 500).round();
  String get name =>
      const {
        88: 'Air Jordan 1',
        89: 'Baseball Cleats',
        90: 'Future Rider',
        91: 'Off White Red',
        92: 'Red Runner',
      }[id] ??
      title;
  String get brand => manufacturer ?? title.split(' ').first.toUpperCase();
}
