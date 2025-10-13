class Note {
  final String id;
  String title;
  String content;
  final DateTime createdAt;
  DateTime? updatedAt;
  bool isFavorite;

  Note({
    required this.id,
    required this.title,
    required this.content,
    DateTime? createdAt,
    this.updatedAt,
    this.isFavorite = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Note copyWith({
    String? title,
    String? content,
    DateTime? updatedAt,
    bool? isFavorite,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  // Convert Note object to Map (for saving in Hive)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  //  Create Note object from Map (load from Hive)
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : null,
      isFavorite: map['isFavorite'] ?? false,
    );
  }
}
