class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.history,
    required this.specifications,
    required this.material,
    required this.materialGroup,
    required this.shapeGroup,
    required this.rating,
    required this.stock,
    required this.soldCount,
    required this.releaseDate,
  });

  final String id;
  final String name;
  final String subtitle;
  final double price;
  final String imageUrl;
  final String description;
  final String history;
  final List<String> specifications;
  final String material;
  final String materialGroup;
  final String shapeGroup;
  final double rating;
  final int stock;
  final int soldCount;
  final DateTime releaseDate;

  ProductModel copyWith({
    String? id,
    String? name,
    String? subtitle,
    double? price,
    String? imageUrl,
    String? description,
    String? history,
    List<String>? specifications,
    String? material,
    String? materialGroup,
    String? shapeGroup,
    double? rating,
    int? stock,
    int? soldCount,
    DateTime? releaseDate,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      history: history ?? this.history,
      specifications: specifications ?? this.specifications,
      material: material ?? this.material,
      materialGroup: materialGroup ?? this.materialGroup,
      shapeGroup: shapeGroup ?? this.shapeGroup,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      soldCount: soldCount ?? this.soldCount,
      releaseDate: releaseDate ?? this.releaseDate,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      description: json['description'] as String? ?? '',
      history: json['history'] as String? ?? '',
      specifications: (json['specifications'] as List<dynamic>? ?? <dynamic>[])
          .map((spec) => spec.toString())
          .toList(),
      material: json['material'] as String? ?? '',
      materialGroup: json['materialGroup'] as String? ?? 'Kombinasi',
      shapeGroup: json['shapeGroup'] as String? ?? 'Lainnya',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      stock: json['stock'] as int? ?? 0,
      soldCount: json['soldCount'] as int? ?? 0,
      releaseDate:
          DateTime.tryParse(json['releaseDate'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subtitle': subtitle,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
      'history': history,
      'specifications': specifications,
      'material': material,
      'materialGroup': materialGroup,
      'shapeGroup': shapeGroup,
      'rating': rating,
      'stock': stock,
      'soldCount': soldCount,
      'releaseDate': releaseDate.toIso8601String(),
    };
  }
}
