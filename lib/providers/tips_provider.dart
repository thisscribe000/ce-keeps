import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/models/tip_note.dart';
import 'package:ce_keeps/providers/inventory_provider.dart';
import 'package:ce_keeps/services/database_service.dart';
import 'package:uuid/uuid.dart';

final tipsProvider = StateNotifierProvider<TipsNotifier, List<TipNote>>((ref) {
  final db = ref.read(dbServiceProvider);
  return TipsNotifier(db);
});

class TipsNotifier extends StateNotifier<List<TipNote>> {
  final DatabaseService _db;

  TipsNotifier(this._db) : super(_db.tips) {
    _load();
  }

  Future<void> _load() async {
    await _db.load();
    state = _db.tips;
  }

  void addTip({
    required String title,
    required String content,
    String category = 'General',
  }) {
    final tip = TipNote(
      id: const Uuid().v4(),
      title: title,
      content: content,
      category: category,
    );
    _db.addTip(tip);
    state = _db.tips;
  }

  void deleteTip(String id) {
    _db.deleteTip(id);
    state = _db.tips;
  }
}
