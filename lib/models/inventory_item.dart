import 'package:ce_keeps/core/constants/app_constants.dart';

class InventoryItem {
  final String id;
  final String name;
  final ItemCategory category;
  final String? brand;
  final String? modelNumber;
  final String? serialNumber;
  final String location;
  final int quantity;
  final int availableQuantity;
  final String? notes;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    this.brand,
    this.modelNumber,
    this.serialNumber,
    this.location = 'Main Storage',
    this.quantity = 1,
    this.availableQuantity = 1,
    this.notes,
    this.imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int get inUse => quantity - availableQuantity;

  bool get isLowStock => availableQuantity <= 1 && quantity > 0;

  InventoryItem copyWith({
    String? id,
    String? name,
    ItemCategory? category,
    String? brand,
    String? modelNumber,
    String? serialNumber,
    String? location,
    int? quantity,
    int? availableQuantity,
    String? notes,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      modelNumber: modelNumber ?? this.modelNumber,
      serialNumber: serialNumber ?? this.serialNumber,
      location: location ?? this.location,
      quantity: quantity ?? this.quantity,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'brand': brand,
        'modelNumber': modelNumber,
        'serialNumber': serialNumber,
        'location': location,
        'quantity': quantity,
        'availableQuantity': availableQuantity,
        'notes': notes,
        'imageUrl': imageUrl,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: ItemCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => ItemCategory.other,
        ),
        brand: json['brand'] as String?,
        modelNumber: json['modelNumber'] as String?,
        serialNumber: json['serialNumber'] as String?,
        location: json['location'] as String? ?? 'Main Storage',
        quantity: json['quantity'] as int? ?? 1,
        availableQuantity: json['availableQuantity'] as int? ?? 1,
        notes: json['notes'] as String?,
        imageUrl: json['imageUrl'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
