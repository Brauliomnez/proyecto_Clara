class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final double cost;
  final int stock;
  final int minStock;
  final String? description;
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.cost,
    required this.stock,
    required this.minStock,
    this.description,
    this.isActive = true,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'],
      name: json['name'],
      category: json['category'],
      price: (json['price'] ?? 0).toDouble(),
      cost: (json['cost'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      minStock: json['minStock'] ?? 5,
      description: json['description'],
      isActive: json['isActive'] ?? true,
    );
  }

  double get profitPerUnit => price - cost;
  double get totalValue => stock * cost;
  bool get isLowStock => stock <= minStock;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'price': price,
      'cost': cost,
      'stock': stock,
      'minStock': minStock,
      'description': description,
      'isActive': isActive,
    };
  }
}
