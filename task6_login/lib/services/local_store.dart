import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/task.dart';

class LocalStore {
  static const String tasksBoxName = 'tasksBox';
  static const String metaBoxName = 'metaBox';
  static const String keySince = 'since';
  static const String keyBaseUrl = 'baseUrl';

  final Uuid _uuid = const Uuid();

  Future<void> init() async {
    await Hive.openBox(metaBoxName);
    await Hive.openBox(tasksBoxName);
  }

  Box get _meta => Hive.box(metaBoxName);
  Box get _tasks => Hive.box(tasksBoxName);

  int getSince() => (_meta.get(keySince) as int?) ?? 0;
  Future<void> setSince(int since) async => _meta.put(keySince, since);

  String getBaseUrl() => (_meta.get(keyBaseUrl) as String?) ?? 'http://localhost:8080';
  Future<void> setBaseUrl(String url) async => _meta.put(keyBaseUrl, url);

  List<TaskModel> getAllTasks({bool includeDeleted = false}) {
    final list = <TaskModel>[];
    for (final v in _tasks.values) {
      final map = Map<String, dynamic>.from(v as Map);
      if (!includeDeleted && (map['deleted'] as bool? ?? false)) continue;
      list.add(TaskModel.fromJson(map));
    }
    // Sort by updatedAt desc for UI
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Future<void> upsertTask(TaskModel t) async {
    await _tasks.put(t.id, t.toJson());
  }

  Future<TaskModel> createLocalTask({required String title, String? description}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = _uuid.v4();
    final task = TaskModel(
      id: id,
      title: title.trim(),
      description: description?.trim(),
      completed: false,
      updatedAt: now,
      deleted: false,
    );
    await upsertTask(task);
    return task;
  }

  Future<void> markDeleted(String id) async {
    final raw = _tasks.get(id) as Map?;
    if (raw == null) return;
    final map = Map<String, dynamic>.from(raw);
    map['deleted'] = true;
    map['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
    await _tasks.put(id, map);
  }
}
