import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/constants/app_constants.dart';
import 'package:ce_keeps/models/show_program.dart';
import 'package:ce_keeps/models/show_item.dart';
import 'package:ce_keeps/providers/inventory_provider.dart';
import 'package:ce_keeps/services/database_service.dart';
import 'package:ce_keeps/services/ai_service.dart';
import 'package:uuid/uuid.dart';

final showProvider =
    StateNotifierProvider<ShowNotifier, List<ShowProgram>>((ref) {
  final db = ref.read(dbServiceProvider);
  return ShowNotifier(db, ref);
});

class ShowNotifier extends StateNotifier<List<ShowProgram>> {
  final DatabaseService _db;

  ShowNotifier(this._db, Ref ref) : super(_db.shows) {
    _load();
  }

  Future<void> _load() async {
    await _db.load();
    state = _db.shows;
  }

  List<ShowProgram> get upcoming =>
      state.where((s) => s.eventDate.isAfter(DateTime.now())).toList()
        ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

  void addShow({
    required String title,
    required DateTime eventDate,
    String? venue,
    String? notes,
    List<ShowItem> items = const [],
  }) {
    final show = ShowProgram(
      id: const Uuid().v4(),
      title: title,
      eventDate: eventDate,
      venue: venue,
      notes: notes,
      items: items,
    );
    _db.addShow(show);
    state = _db.shows;
  }

  void updateShow(ShowProgram show) {
    _db.updateShow(show.copyWith(updatedAt: DateTime.now()));
    state = _db.shows;
  }

  void deleteShow(String id) {
    _db.deleteShow(id);
    state = _db.shows;
  }

  void toggleItemCheck(String showId, String itemId) {
    final show = state.firstWhere((s) => s.id == showId);
    final items = show.items.map((item) {
      if (item.itemId == itemId) {
        return item.copyWith(isChecked: !item.isChecked);
      }
      return item;
    }).toList();
    updateShow(show.copyWith(items: items));
  }

  void addItemToShow(String showId, ShowItem item) {
    final show = state.firstWhere((s) => s.id == showId);
    final items = [...show.items, item];
    updateShow(show.copyWith(items: items));
  }

  void removeItemFromShow(String showId, String itemId) {
    final show = state.firstWhere((s) => s.id == showId);
    final items = show.items.where((i) => i.itemId != itemId).toList();
    updateShow(show.copyWith(items: items));
  }

  Future<List<Map<String, dynamic>>> getAISuggestions({
    required String showTitle,
    String? notes,
  }) async {
    final pastItems = state
        .where((s) => s.status == ShowStatus.completed)
        .expand((s) => s.items)
        .map((i) => i.itemName)
        .toSet()
        .toList();

    return AIService().suggestItemsForShow(
      showTitle: showTitle,
      pastItemNames: pastItems,
      notes: notes,
    );
  }
}
