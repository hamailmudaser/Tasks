class TaskModel {
  final String id;
  final String title;
  final String? description;
  final bool completed;
  final int updatedAt; // epoch ms
  final bool deleted;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.completed,
    required this.updatedAt,
    required this.deleted,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? completed,
    int? updatedAt,
    bool? deleted,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'completed': completed,
        'updatedAt': updatedAt,
        'deleted': deleted,
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      completed: json['completed'] as bool? ?? false,
      updatedAt: json['updatedAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      deleted: json['deleted'] as bool? ?? false,
    );
  }
}
