class ServiceModel {
  final int id;
  final String name;
  final String category;
  final String description;
  final int price;
  final int durationMinutes;
  final String imageAsset;
  final bool isFeatured;
  final bool isPopular;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const ServiceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.imageAsset,
    this.isFeatured = false,
    this.isPopular = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      id: map['id'] as int,
      name: map['name'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      price: map['price'] as int,
      durationMinutes: map['duration_minutes'] as int,
      imageAsset: map['image_asset'] as String,
      isFeatured: (map['is_featured'] as int? ?? 0) == 1,
      isPopular: (map['is_popular'] as int? ?? 0) == 1,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'duration_minutes': durationMinutes,
      'image_asset': imageAsset,
      'is_featured': isFeatured ? 1 : 0,
      'is_popular': isPopular ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  ServiceModel copyWith({
    int? id,
    String? name,
    String? category,
    String? description,
    int? price,
    int? durationMinutes,
    String? imageAsset,
    bool? isFeatured,
    bool? isPopular,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      imageAsset: imageAsset ?? this.imageAsset,
      isFeatured: isFeatured ?? this.isFeatured,
      isPopular: isPopular ?? this.isPopular,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
