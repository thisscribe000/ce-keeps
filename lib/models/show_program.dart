import 'package:ce_keeps/core/constants/app_constants.dart';
import 'show_item.dart';

class ShowProgram {
  final String id;
  final String title;
  final DateTime eventDate;
  final String? venue;
  final String? notes;
  final ShowStatus status;
  final List<ShowItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  ShowProgram({
    required this.id,
    required this.title,
    required this.eventDate,
    this.venue,
    this.notes,
    this.status = ShowStatus.planned,
    List<ShowItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : items = items ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int get totalItems => items.length;
  int get checkedItems => items.where((i) => i.isChecked).length;
  double get completionPercentage =>
      items.isEmpty ? 0 : (checkedItems / totalItems) * 100;

  ShowProgram copyWith({
    String? id,
    String? title,
    DateTime? eventDate,
    String? venue,
    String? notes,
    ShowStatus? status,
    List<ShowItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShowProgram(
      id: id ?? this.id,
      title: title ?? this.title,
      eventDate: eventDate ?? this.eventDate,
      venue: venue ?? this.venue,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'eventDate': eventDate.toIso8601String(),
        'venue': venue,
        'notes': notes,
        'status': status.name,
        'items': items.map((i) => i.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ShowProgram.fromJson(Map<String, dynamic> json) => ShowProgram(
        id: json['id'] as String,
        title: json['title'] as String,
        eventDate: DateTime.parse(json['eventDate'] as String),
        venue: json['venue'] as String?,
        notes: json['notes'] as String?,
        status: ShowStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => ShowStatus.planned,
        ),
        items: (json['items'] as List<dynamic>?)
                ?.map((i) => ShowItem.fromJson(i as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
