import 'dart:convert';
import 'dart:io';

import 'package:hive/hive.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:uuid/uuid.dart';
import 'package:crypto/crypto.dart';

// Simple in-memory token map for demo; stored in Hive for persistence
class User {
  final String id;
  final String email;
  final String passwordHash; // sha256

  User({required this.id, required this.email, required this.passwordHash});

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
      };
}

class TaskItem {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final bool completed;
  final int updatedAt; // epoch ms
  final bool deleted;

  TaskItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.completed,
    required this.updatedAt,
    required this.deleted,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'description': description,
        'completed': completed,
        'updatedAt': updatedAt,
        'deleted': deleted,
      };

  TaskItem copyWith({
    String? title,
    String? description,
    bool? completed,
    int? updatedAt,
    bool? deleted,
  }) {
    return TaskItem(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }
}

class HiveStore {
  late Box<Map> usersBox;
  late Box<Map> tasksBox;
  late Box<Map> tokensBox;

  Future<void> init(String dataDir) async {
    final dir = Directory(dataDir);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    Hive.init(dir.path);
    usersBox = await Hive.openBox<Map>('users');
    tasksBox = await Hive.openBox<Map>('tasks');
    tokensBox = await Hive.openBox<Map>('tokens');
  }
}

final hiveStore = HiveStore();
final uuid = const Uuid();

String _hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}

Future<Response> _json(Request req, int status, Object body) async {
  return Response(status,
      body: jsonEncode(body), headers: {'content-type': 'application/json'});
}

Middleware jsonMiddleware() {
  return (inner) {
    return (req) async {
      if (req.method == 'OPTIONS') {
        return Response.ok('', headers: {HttpHeaders.contentTypeHeader: 'text/plain'});
      }
      return inner(req);
    };
  };
}

Future<User?> _userFromToken(String token) async {
  final map = hiveStore.tokensBox.get(token);
  if (map == null) return null;
  final uMap = hiveStore.usersBox.get(map['userId']);
  if (uMap == null) return null;
  return User(
    id: uMap['id'] as String,
    email: uMap['email'] as String,
    passwordHash: uMap['passwordHash'] as String,
  );
}

Router buildRouter() {
  final router = Router();

  // Health
  router.get('/health', (Request req) async => _json(req, 200, {'ok': true}));

  // Auth: register
  router.post('/auth/register', (Request req) async {
    final payload = await req.readAsString();
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final email = (data['email'] as String).trim().toLowerCase();
    final password = data['password'] as String;

    // Check existing
    for (final entry in hiveStore.usersBox.values) {
      if ((entry['email'] as String).toLowerCase() == email) {
        return _json(req, 409, {'error': 'Email already registered'});
      }
    }

    final userId = uuid.v4();
    final user = User(id: userId, email: email, passwordHash: _hashPassword(password));
    await hiveStore.usersBox.put(userId, {
      'id': user.id,
      'email': user.email,
      'passwordHash': user.passwordHash,
    });

    return _json(req, 201, {'user': user.toJson()});
  });

  // Auth: login
  router.post('/auth/login', (Request req) async {
    final payload = await req.readAsString();
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final email = (data['email'] as String).trim().toLowerCase();
    final password = data['password'] as String;
    final passHash = _hashPassword(password);

    Map? found;
    for (final entry in hiveStore.usersBox.values) {
      if ((entry['email'] as String).toLowerCase() == email && entry['passwordHash'] == passHash) {
        found = entry;
        break;
      }
    }

    if (found == null) {
      return _json(req, 401, {'error': 'Invalid credentials'});
    }

    final token = uuid.v4();
    await hiveStore.tokensBox.put(token, {'userId': found['id'], 'createdAt': DateTime.now().millisecondsSinceEpoch});
    return _json(req, 200, {'token': token, 'user': {'id': found['id'], 'email': found['email']}});
  });

  // Middleware to require auth
  Future<User?> requireAuth(Request req) async {
    final auth = req.headers[HttpHeaders.authorizationHeader];
    if (auth == null || !auth.startsWith('Bearer ')) return null;
    final token = auth.substring('Bearer '.length);
    return _userFromToken(token);
  }

  // Tasks list
  router.get('/tasks', (Request req) async {
    final user = await requireAuth(req);
    if (user == null) return _json(req, 401, {'error': 'Unauthorized'});

    final results = <Map<String, dynamic>>[];
    for (final entry in hiveStore.tasksBox.values) {
      if (entry['userId'] == user.id && (entry['deleted'] as bool) == false) {
        results.add(Map<String, dynamic>.from(entry));
      }
    }
    return _json(req, 200, {'tasks': results});
  });

  // Create task
  router.post('/tasks', (Request req) async {
    final user = await requireAuth(req);
    if (user == null) return _json(req, 401, {'error': 'Unauthorized'});
    final payload = await req.readAsString();
    final data = jsonDecode(payload) as Map<String, dynamic>;

    final task = TaskItem(
      id: uuid.v4(),
      userId: user.id,
      title: (data['title'] as String).trim(),
      description: (data['description'] as String?),
      completed: (data['completed'] as bool?) ?? false,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      deleted: false,
    );

    await hiveStore.tasksBox.put(task.id, task.toJson());
    return _json(req, 201, {'task': task.toJson()});
  });

  // Update task
  router.put('/tasks/<id>', (Request req, String id) async {
    final user = await requireAuth(req);
    if (user == null) return _json(req, 401, {'error': 'Unauthorized'});
    final existing = hiveStore.tasksBox.get(id);
    if (existing == null || existing['userId'] != user.id) {
      return _json(req, 404, {'error': 'Task not found'});
    }

    final payload = await req.readAsString();
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final updated = Map<String, dynamic>.from(existing);
    if (data.containsKey('title')) updated['title'] = (data['title'] as String).trim();
    if (data.containsKey('description')) updated['description'] = data['description'];
    if (data.containsKey('completed')) updated['completed'] = data['completed'] as bool;
    updated['updatedAt'] = DateTime.now().millisecondsSinceEpoch;

    await hiveStore.tasksBox.put(id, updated);
    return _json(req, 200, {'task': updated});
  });

  // Soft delete
  router.delete('/tasks/<id>', (Request req, String id) async {
    final user = await requireAuth(req);
    if (user == null) return _json(req, 401, {'error': 'Unauthorized'});
    final existing = hiveStore.tasksBox.get(id);
    if (existing == null || existing['userId'] != user.id) {
      return _json(req, 404, {'error': 'Task not found'});
    }
    final updated = Map<String, dynamic>.from(existing);
    updated['deleted'] = true;
    updated['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
    await hiveStore.tasksBox.put(id, updated);
    return _json(req, 200, {'ok': true});
  });

  // Sync endpoint (client sends local changes; receives server changes since cursor)
  router.post('/sync', (Request req) async {
    final user = await requireAuth(req);
    if (user == null) return _json(req, 401, {'error': 'Unauthorized'});
    final payload = await req.readAsString();
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final since = (data['since'] as int?) ?? 0;
    final changes = (data['changes'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    // Apply incoming changes (upsert by id, last-writer-wins by updatedAt)
    for (final change in changes) {
      if (change['userId'] != user.id) continue; // ignore foreign
      final id = change['id'] as String? ?? uuid.v4();
      final existing = hiveStore.tasksBox.get(id);
      if (existing == null || (existing['updatedAt'] as int) <= (change['updatedAt'] as int)) {
        final up = Map<String, dynamic>.from(change);
        up['id'] = id;
        up['userId'] = user.id;
        await hiveStore.tasksBox.put(id, up);
      }
    }

    // Return server-side changes since timestamp
    final outgoing = <Map<String, dynamic>>[];
    for (final entry in hiveStore.tasksBox.values) {
      if (entry['userId'] == user.id && (entry['updatedAt'] as int) > since) {
        outgoing.add(Map<String, dynamic>.from(entry));
      }
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    return _json(req, 200, {'since': now, 'changes': outgoing});
  });

  return router;
}

Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final dataDir = Platform.environment['DATA_DIR'] ?? p.join(Directory.current.path, 'data');
  await hiveStore.init(dataDir);

  final router = buildRouter();

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsHeaders())
      .addMiddleware(jsonMiddleware())
      .addHandler(router);

  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  print('Server listening on port ${server.port}. Data at $dataDir');
}
