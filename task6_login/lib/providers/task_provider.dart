import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/local_store.dart';
import '../services/api_service.dart';

class TaskProvider extends ChangeNotifier {
  final LocalStore local = LocalStore();
  ApiService? _api; // late set from AuthProvider
  List<TaskModel> _tasks = [];
  bool _loading = false;

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _loading;

  void bindApi(ApiService api) {
    _api = api;
  }

  Future<void> init() async {
    await local.init();
    _tasks = local.getAllTasks();
    notifyListeners();
  }

  Future<void> refreshFromServer() async {
    if (_api == null) return;
    try {
      _loading = true;
      notifyListeners();
      final list = await _api!.listTasks();
      for (final item in list) {
        final model = TaskModel.fromJson(item);
        await local.upsertTask(model);
      }
      _tasks = local.getAllTasks();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(String title, String? description) async {
    final localTask = await local.createLocalTask(title: title, description: description);
    _tasks = local.getAllTasks();
    notifyListeners();

    // try server create
    if (_api != null) {
      try {
        final created = await _api!.createTask({
          'title': localTask.title,
          'description': localTask.description,
          'completed': localTask.completed,
        });
        final serverTask = TaskModel.fromJson(created);
        await local.upsertTask(serverTask);
        _tasks = local.getAllTasks();
        notifyListeners();
      } catch (_) {
        // keep local-only until sync
      }
    }
  }

  Future<void> toggleCompleted(TaskModel t) async {
    final updated = t.copyWith(completed: !t.completed, updatedAt: DateTime.now().millisecondsSinceEpoch);
    await local.upsertTask(updated);
    _tasks = local.getAllTasks();
    notifyListeners();

    if (_api != null) {
      try {
        await _api!.updateTask(updated.id, {
          'completed': updated.completed,
        });
      } catch (_) {}
    }
  }

  Future<void> updateTask(TaskModel t, {required String title, String? description}) async {
    final updated = t.copyWith(
      title: title.trim(),
      description: description?.trim(),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await local.upsertTask(updated);
    _tasks = local.getAllTasks();
    notifyListeners();

    if (_api != null) {
      try {
        await _api!.updateTask(updated.id, {
          'title': updated.title,
          'description': updated.description,
        });
      } catch (_) {}
    }
  }

  Future<void> deleteTask(String id) async {
    await local.markDeleted(id);
    _tasks = local.getAllTasks();
    notifyListeners();

    if (_api != null) {
      try {
        await _api!.deleteTask(id);
      } catch (_) {}
    }
  }

  Future<void> sync() async {
    if (_api == null) return;
    final since = local.getSince();
    final localChanges = local.getAllTasks(includeDeleted: true)
        .where((t) => t.updatedAt > since)
        .map((t) => t.toJson())
        .toList();

    try {
      final res = await _api!.sync(since, localChanges);
      final newSince = res['since'] as int? ?? since;
      final changes = (res['changes'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

      for (final ch in changes) {
        final model = TaskModel.fromJson(ch);
        await local.upsertTask(model);
      }
      await local.setSince(newSince);
      _tasks = local.getAllTasks();
      notifyListeners();
    } catch (_) {
      // ignore
    }
  }
}
