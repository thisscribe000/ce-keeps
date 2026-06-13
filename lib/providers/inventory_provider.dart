import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/models/inventory_item.dart';
import 'package:ce_keeps/services/database_service.dart';
import 'package:ce_keeps/core/constants/app_constants.dart';
import 'package:uuid/uuid.dart';

final dbServiceProvider = Provider<DatabaseService>((ref) => DatabaseService());

final inventoryProvider =
    StateNotifierProvider<InventoryNotifier, List<InventoryItem>>((ref) {
  final db = ref.read(dbServiceProvider);
  return InventoryNotifier(db);
});

class InventoryNotifier extends StateNotifier<List<InventoryItem>> {
  final DatabaseService _db;

  InventoryNotifier(this._db) : super(_db.items) {
    _load();
  }

  Future<void> _load() async {
    await _db.load();
    state = _db.items;
  }

  void init() => _load();

  void addItem({
    required String name,
    required ItemCategory category,
    String? brand,
    String? modelNumber,
    String? serialNumber,
    String location = 'Main Storage',
    int quantity = 1,
    String? notes,
  }) {
    final item = InventoryItem(
      id: const Uuid().v4(),
      name: name,
      category: category,
      brand: brand,
      modelNumber: modelNumber,
      serialNumber: serialNumber,
      location: location,
      quantity: quantity,
      availableQuantity: quantity,
      notes: notes,
    );
    _db.addItem(item);
    state = _db.items;
  }

  void updateItem(InventoryItem item) {
    _db.updateItem(item.copyWith(updatedAt: DateTime.now()));
    state = _db.items;
  }

  void deleteItem(String id) {
    _db.deleteItem(id);
    state = _db.items;
  }

  void checkOutItem(String id) {
    final index = state.indexWhere((i) => i.id == id);
    if (index != -1) {
      final item = state[index];
      if (item.availableQuantity > 0) {
        _db.updateItem(item.copyWith(
          availableQuantity: item.availableQuantity - 1,
          updatedAt: DateTime.now(),
        ));
        state = _db.items;
      }
    }
  }

  void checkInItem(String id) {
    final index = state.indexWhere((i) => i.id == id);
    if (index != -1) {
      final item = state[index];
      if (item.availableQuantity < item.quantity) {
        _db.updateItem(item.copyWith(
          availableQuantity: item.availableQuantity + 1,
          updatedAt: DateTime.now(),
        ));
        state = _db.items;
      }
    }
  }
}
