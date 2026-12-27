class Product {
  const Product({
    this.id,
    required this.name,
    required this.price,
    this.description = '',
    this.active = true,
  });

  final int? id;
  final String name;
  final int price;
  final String description;
  final bool active;

  Product copyWith({
    int? id,
    String? name,
    int? price,
    String? description,
    bool? active,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      active: active ?? this.active,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'description': description,
        'active': active ? 1 : 0,
      };

  factory Product.fromMap(Map<String, Object?> m) {
    return Product(
      id: m['id'] as int?,
      name: m['name'] as String,
      price: m['price'] as int,
      description: (m['description'] as String?) ?? '',
      active: (m['active'] as int? ?? 1) == 1,
    );
  }
}
