import 'package:ce_keeps/core/constants/app_constants.dart';

class ShowItem {
  final String itemId;
  final String itemName;
  final ItemCategory category;
  final int quantity;
  final bool isChecked;
  final String? notes;

  const ShowItem({
    required this.itemId,
    required this.itemName,
    this.category = ItemCategory.other,
    this.quantity = 1,
    this.isChecked = false,
    this.notes,
  });

  ShowItem copyWith({
    String? itemId,
    String? itemName,
    ItemCategory? category,
    int? quantity,
    bool? isChecked,
    String? notes,
  }) {
    return ShowItem(
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      isChecked: isChecked ?? this.isChecked,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'itemName': itemName,
        'category': category.name,
        'quantity': quantity,
        'isChecked': isChecked,
        'notes': notes,
      };

  factory ShowItem.fromJson(Map<String, dynamic> json) => ShowItem(
        itemId: json['itemId'] as String,
        itemName: json['itemName'] as String,
        category: ItemCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => ItemCategory.other,
        ),
        quantity: json['quantity'] as int? ?? 1,
        isChecked: json['isChecked'] as bool? ?? false,
        notes: json['notes'] as String?,
      );
}
