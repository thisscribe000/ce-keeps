import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:ce_keeps/models/inventory_item.dart';
import 'package:ce_keeps/models/show_program.dart';
import 'package:ce_keeps/models/show_item.dart';
import 'package:ce_keeps/models/tip_note.dart';
import 'package:ce_keeps/core/constants/app_constants.dart';
import 'package:uuid/uuid.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._();
  factory DatabaseService() => _instance;
  DatabaseService._();

  List<InventoryItem> _items = [];
  List<ShowProgram> _shows = [];
  List<TipNote> _tips = [];

  List<InventoryItem> get items => List.unmodifiable(_items);
  List<ShowProgram> get shows => List.unmodifiable(_shows);
  List<TipNote> get tips => List.unmodifiable(_tips);

  Future<void> load() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/ce_keeps_data.json');
      if (await file.exists()) {
        final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        _items = (data['items'] as List<dynamic>?)
                ?.map((e) => InventoryItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        _shows = (data['shows'] as List<dynamic>?)
                ?.map((e) => ShowProgram.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        _tips = (data['tips'] as List<dynamic>?)
                ?.map((e) => TipNote.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
      } else {
        await _loadSeedData();
      }
    } catch (e) {
      _items = [];
      _shows = [];
      _tips = [];
    }
  }

  Future<void> _loadSeedData() async {
    final uuid = const Uuid();
    _items = [
      InventoryItem(
        id: uuid.v4(),
        name: 'Shure SM58 Wireless Mic',
        category: ItemCategory.audio,
        brand: 'Shure',
        modelNumber: 'SM58-WL',
        serialNumber: 'SHR-001',
        location: 'Main Storage',
        quantity: 4,
        availableQuantity: 3,
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'Sennheiser EW 100 G4',
        category: ItemCategory.audio,
        brand: 'Sennheiser',
        modelNumber: 'EW100-G4',
        serialNumber: 'SEN-001',
        location: 'Main Storage',
        quantity: 2,
        availableQuantity: 2,
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'Yamaha MG16XU Mixer',
        category: ItemCategory.audio,
        brand: 'Yamaha',
        modelNumber: 'MG16XU',
        serialNumber: 'YAM-001',
        location: 'FOH',
        quantity: 1,
        availableQuantity: 1,
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'JBL EON615 Speaker',
        category: ItemCategory.audio,
        brand: 'JBL',
        modelNumber: 'EON615',
        serialNumber: 'JBL-001',
        location: 'Sanctuary',
        quantity: 2,
        availableQuantity: 2,
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'LED Par 64 Can',
        category: ItemCategory.lighting,
        brand: 'Chauvet',
        modelNumber: 'PAR64-LED',
        serialNumber: 'CHV-001',
        location: 'Main Storage',
        quantity: 8,
        availableQuantity: 7,
        notes: 'RGBW color mixing',
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'Moving Head Beam',
        category: ItemCategory.lighting,
        brand: 'Martin',
        modelNumber: 'MAC Aura',
        serialNumber: 'MAR-001',
        location: 'Main Storage',
        quantity: 4,
        availableQuantity: 3,
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'Epson EB-L610U Projector',
        category: ItemCategory.video,
        brand: 'Epson',
        modelNumber: 'EB-L610U',
        serialNumber: 'EPS-001',
        location: 'Media Room',
        quantity: 1,
        availableQuantity: 1,
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'Blackmagic ATEM Mini Pro',
        category: ItemCategory.video,
        brand: 'Blackmagic',
        modelNumber: 'ATEM-MP',
        serialNumber: 'BMD-001',
        location: 'Media Room',
        quantity: 1,
        availableQuantity: 1,
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'XLR Cable 50ft',
        category: ItemCategory.cabling,
        brand: 'ProCo',
        modelNumber: 'XLR-50',
        location: 'Main Storage',
        quantity: 12,
        availableQuantity: 10,
      ),
      InventoryItem(
        id: uuid.v4(),
        name: 'Speaker Stand',
        category: ItemCategory.staging,
        brand: 'Ultimate Support',
        modelNumber: 'TS-90B',
        location: 'Main Storage',
        quantity: 4,
        availableQuantity: 4,
      ),
    ];

    _shows = [
      ShowProgram(
        id: uuid.v4(),
        title: 'Sunday Morning Service',
        eventDate: DateTime.now().add(const Duration(days: 1)),
        venue: 'Main Sanctuary',
        status: ShowStatus.planned,
        notes: 'Regular Sunday service setup',
        items: [
          ShowItem(
            itemId: _items[0].id,
            itemName: 'Shure SM58 Wireless Mic',
            quantity: 4,
            isChecked: false,
          ),
          ShowItem(
            itemId: _items[2].id,
            itemName: 'Yamaha MG16XU Mixer',
            quantity: 1,
            isChecked: false,
          ),
        ],
      ),
      ShowProgram(
        id: uuid.v4(),
        title: 'Youth Conference',
        eventDate: DateTime.now().add(const Duration(days: 30)),
        venue: 'Main Sanctuary',
        status: ShowStatus.planned,
        notes: 'Annual youth conference - full setup needed',
        items: [
          ShowItem(
            itemId: _items[0].id,
            itemName: 'Shure SM58 Wireless Mic',
            quantity: 6,
            isChecked: false,
          ),
          ShowItem(
            itemId: _items[4].id,
            itemName: 'LED Par 64 Can',
            quantity: 8,
            isChecked: false,
          ),
          ShowItem(
            itemId: _items[5].id,
            itemName: 'Moving Head Beam',
            quantity: 4,
            isChecked: false,
          ),
        ],
      ),
    ];

    _tips = [
      TipNote(
        id: uuid.v4(),
        title: 'Mic Battery Check',
        content:
            'Always check wireless mic batteries before service. Spare AA batteries should be kept at FOH. Replace batteries every 2 services.',
        category: 'Audio',
      ),
      TipNote(
        id: uuid.v4(),
        title: 'Cable Coiling',
        content:
            'Use over-under technique for coiling XLR and audio cables. Never wrap cables around your arm. This prevents internal wire damage.',
        category: 'Cabling',
      ),
      TipNote(
        id: uuid.v4(),
        title: 'Lighting Safety',
        content:
            'Always check rigging points before hanging lights. Use safety cables on all overhead fixtures. Max load per truss: 50kg.',
        category: 'Lighting',
      ),
    ];
    await save();
  }

  Future<void> save() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/ce_keeps_data.json');
      await file.writeAsString(jsonEncode({
        'items': _items.map((e) => e.toJson()).toList(),
        'shows': _shows.map((e) => e.toJson()).toList(),
        'tips': _tips.map((e) => e.toJson()).toList(),
      }));
    } catch (_) {}
  }

  void addItem(InventoryItem item) {
    _items.add(item);
    save();
  }

  void updateItem(InventoryItem item) {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      save();
    }
  }

  void deleteItem(String id) {
    _items.removeWhere((i) => i.id == id);
    save();
  }

  void addShow(ShowProgram show) {
    _shows.add(show);
    save();
  }

  void updateShow(ShowProgram show) {
    final index = _shows.indexWhere((s) => s.id == show.id);
    if (index != -1) {
      _shows[index] = show;
      save();
    }
  }

  void deleteShow(String id) {
    _shows.removeWhere((s) => s.id == id);
    save();
  }

  void addTip(TipNote tip) {
    _tips.add(tip);
    save();
  }

  void deleteTip(String id) {
    _tips.removeWhere((t) => t.id == id);
    save();
  }

  List<InventoryItem> searchItems(String query) {
    if (query.isEmpty) return _items;
    final q = query.toLowerCase();
    return _items
        .where((i) =>
            i.name.toLowerCase().contains(q) ||
            (i.brand?.toLowerCase().contains(q) ?? false) ||
            i.location.toLowerCase().contains(q) ||
            i.category.label.toLowerCase().contains(q))
        .toList();
  }

  List<ShowProgram> searchShows(String query) {
    if (query.isEmpty) return _shows;
    final q = query.toLowerCase();
    return _shows
        .where((s) =>
            s.title.toLowerCase().contains(q) ||
            (s.venue?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  List<TipNote> searchTips(String query) {
    if (query.isEmpty) return _tips;
    final q = query.toLowerCase();
    return _tips
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.content.toLowerCase().contains(q) ||
            t.category.toLowerCase().contains(q))
        .toList();
  }

  List<ShowProgram> get upcomingShows =>
      _shows.where((s) => s.eventDate.isAfter(DateTime.now())).toList()
        ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

  int get totalItems => _items.length;
  int get totalInUse => _items.fold(0, (sum, i) => sum + i.inUse);
  int get lowStockItems =>
      _items.where((i) => i.isLowStock).length;
}
