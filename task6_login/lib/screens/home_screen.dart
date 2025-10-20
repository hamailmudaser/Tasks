import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task6_login/models/task.dart';
import 'package:task6_login/providers/auth_provider.dart';
import 'package:task6_login/providers/task_provider.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final auth = context.read<AuthProvider>();
      await auth.init();
      final tasks = context.read<TaskProvider>();
      await tasks.init();
      tasks.bindApi(auth.api);
      await tasks.refreshFromServer();
    });
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _showAddDialog(TaskProvider provider) {
    _titleController.clear();
    _descController.clear();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Add Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = _titleController.text.trim();
                if (title.isEmpty) return;
                await provider.addTask(title, _descController.text.trim().isEmpty ? null : _descController.text.trim());
                if (!mounted) return;
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(TaskProvider provider, TaskModel task) {
    _titleController.text = task.title;
    _descController.text = task.description ?? '';
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = _titleController.text.trim();
                if (title.isEmpty) return;
                await provider.updateTask(
                  task,
                  title: title,
                  description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
                );
                if (!mounted) return;
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            onPressed: () => context.read<TaskProvider>().sync(),
            icon: const Icon(Icons.sync),
            tooltip: 'Sync',
          ),
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      floatingActionButton: Consumer<TaskProvider>(
        builder: (_, provider, __) => FloatingActionButton(
          onPressed: () => _showAddDialog(provider),
          child: const Icon(Icons.add),
        ),
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.tasks.isEmpty) {
            return const Center(child: Text('No tasks yet'));
          }
          return ListView.separated(
            itemCount: provider.tasks.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (ctx, i) {
              final t = provider.tasks[i];
              return ListTile(
                title: Text(
                  t.title,
                  style: TextStyle(
                    decoration: t.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: t.description == null || t.description!.isEmpty
                    ? null
                    : Text(t.description!),
                leading: Checkbox(
                  value: t.completed,
                  onChanged: (_) => provider.toggleCompleted(t),
                ),
                onTap: () => _showEditDialog(provider, t),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => provider.deleteTask(t.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
