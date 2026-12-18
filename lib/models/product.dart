class Product {
  final int id;
  final String title;
  final String subtitle;
  final double price;
  final String description;
  final String category;
  final String? badge;
  final List<String> sizes;
  final String image;
  final double ratingRate;
  final int ratingCount;

  const Product({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.price,
    required this.description,
    required this.category,
    this.badge,
    this.sizes = const ['One Size'],
    required this.image,
    required this.ratingRate,
    required this.ratingCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingMap = json['rating'] as Map<String, dynamic>?;
    final rawSizes = json['sizes'] as List<dynamic>?;
    return Product(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? 'Narxoz Item',
      subtitle: (json['subtitle'] as String?) ?? '',
      // Safe num-to-double cast handles both int (e.g. 68) and double (e.g. 119.50)
      price: (json['price'] as num).toDouble(),
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'Merch',
      badge: json['badge'] as String?,
      sizes: rawSizes != null && rawSizes.isNotEmpty
          ? rawSizes.map((e) => e.toString()).toList()
          : const ['One Size'],
      image: (json['image'] as String?) ?? '',
      ratingRate:
          (ratingMap?['rate'] as num?)?.toDouble() ??
          (json['ratingRate'] as num?)?.toDouble() ??
          4.8,
      ratingCount:
          (ratingMap?['count'] as num?)?.toInt() ??
          (json['ratingCount'] as num?)?.toInt() ??
          0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'price': price,
      'description': description,
      'category': category,
      if (badge != null) 'badge': badge,
      'sizes': sizes,
      'image': image,
      'rating': {
        'rate': ratingRate,
        'count': ratingCount,
      },
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Product && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
