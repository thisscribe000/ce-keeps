class TipNote {
  final String id;
  final String title;
  final String content;
  final String category;
  final DateTime createdAt;

  TipNote({
    required this.id,
    required this.title,
    required this.content,
    this.category = 'General',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TipNote.fromJson(Map<String, dynamic> json) => TipNote(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        category: json['category'] as String? ?? 'General',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
